#!/usr/bin/env bash
# RemnaNode Cleanup
# eGames: Add node to panel -> Automatically over SSH
# Запускать от root на VPS удаляемой ноды.

set -Eeuo pipefail

VERSION='1.0.0'
COMPOSE_DIR='/opt/remnanode'
LOG_DIR='/var/log/remnanode'
LOGROTATE_FILE='/etc/logrotate.d/remnanode'

if [[ -t 1 ]]; then
  R=$'\033[31m'
  G=$'\033[32m'
  Y=$'\033[33m'
  B=$'\033[34m'
  C=$'\033[36m'
  W=$'\033[1m'
  Z=$'\033[0m'
else
  R='' G='' Y='' B='' C='' W='' Z=''
fi

ok=()
skipped=()
warnings=()
failed=()

log() {
  printf '%b\n' "$*"
}

section() {
  log "\n${W}${C}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${Z}"
  log "${W}${C}  $*${Z}"
  log "${W}${C}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${Z}"
}

success() {
  log "${G}✔${Z} $*"
  ok+=("$*")
}

skip() {
  log "${Y}↷${Z} $*"
  skipped+=("$*")
}

warn() {
  log "${Y}⚠${Z} $*"
  warnings+=("$*")
}

error() {
  log "${R}✖${Z} $*"
  failed+=("$*")
}

die() {
  log "${R}ОШИБКА:${Z} $*"
  exit 1
}

ask_yes() {
  local ans
  read -r -p "$1 [y/N]: " ans
  [[ "$ans" == [yY] || "$ans" == [yY][eE][sS] ]]
}

trap '
  rc=$?
  if (( rc != 0 )); then
    error "Скрипт завершился с кодом $rc"
  fi
' EXIT

# ============================================================
# START
# ============================================================

section "RemnaNode Cleanup v${VERSION}"

log "Очистка ноды, установленной через eGames:"
log "Add node to panel → Automatically over SSH"
log ""
log "${W}${R}ВАЖНО: запускать на VPS НОДЫ, а НЕ на сервере панели.${Z}"
log "Docker, системный Nginx/Caddy, UFW и общие сертификаты"
log "скрипт не удаляет."

[[ $EUID -eq 0 ]] || die "Запусти скрипт от root."
[[ -r /etc/os-release ]] || die "Не удалось определить ОС."
[[ -d /proc ]] || die "Не обнаружена Linux-система."

# ============================================================
# PANEL INSTRUCTIONS
# ============================================================

section "Действия на сервере панели"

log "${W}1. Удаление ноды из Remnawave${Z}"
log "   Remnawave → Nodes → Management"
log "   Отключи нужную ноду и удали её запись."
log ""
log "${W}2. Отзыв SSH-доступа eGames${Z}"
log "   На сервере панели выполни: rr"
log "   4. Расширения ноды"
log "   → SSH-доступ к удалённому серверу"
log "   → выбери нужный VPS"
log "   → 5. Отозвать доступ"
log ""
log "${W}ВАЖНО:${Z} сначала проверь, что SSH-доступ"
log "не используется серверным роутингом или другими задачами."
log ""
log "${W}3. DNS${Z}"
log "   Удали A/AAAA-запись домена ноды,"
log "   если домен больше не используется."
log "   Не удаляй общую DNS-зону или wildcard-запись."
log ""
log "${W}4. Сертификаты${Z}"
log "   Не удаляй общий wildcard-сертификат панели."
log "   Отдельный сертификат ноды удаляй только после"
log "   проверки, что он не содержит другие домены."
log ""
log "Документация:"
log "https://wiki.egam.es/installation/add-node/"
log "https://wiki.egam.es/ru/configuration/ssh-remote-access/"
log "https://docs.rw/install/remnawave-node/"

if ! ask_yes \
  "Запись ноды удалена из панели, SSH-доступ отозван (или не настраивался)?"
then
  die "Остановлено без изменений."
fi

# ============================================================
# NODE INFORMATION
# ============================================================

section "Идентификация сервера"

hostname -f 2>/dev/null || hostname

read -r -p "Домен удаляемой ноды (Enter — пропустить): " NODE_DOMAIN
read -r -p "IP сервера панели (Enter — пропустить): " PANEL_IP
read -r -p "NODE_PORT из карточки ноды (Enter = 2222): " NODE_PORT

NODE_PORT=${NODE_PORT:-2222}

[[ "$NODE_PORT" =~ ^[0-9]{1,5}$ ]] &&
  (( NODE_PORT >= 1 && NODE_PORT <= 65535 )) ||
  die "Некорректный NODE_PORT."

# ============================================================
# DOCKER CHECK
# ============================================================

section "Проверка Docker"

command -v docker >/dev/null 2>&1 ||
  die "Docker не найден."

docker info >/dev/null 2>&1 ||
  die "Docker daemon недоступен."

docker compose version >/dev/null 2>&1 ||
  die "Docker Compose plugin не найден."

success "Docker и Docker Compose доступны."

# ============================================================
# COMPOSE DETECTION
# ============================================================

section "Проверка установки RemnaNode"

COMPOSE_FILE=''

for f in \
  "$COMPOSE_DIR/compose.yml" \
  "$COMPOSE_DIR/compose.yaml" \
  "$COMPOSE_DIR/docker-compose.yml" \
  "$COMPOSE_DIR/docker-compose.yaml"
do
  if [[ -f "$f" ]]; then
    COMPOSE_FILE="$f"
    break
  fi
done

HAS_NODE_CONTAINER=0

if docker container inspect remnanode >/dev/null 2>&1; then
  HAS_NODE_CONTAINER=1
fi

if [[ -n "$COMPOSE_FILE" ]]; then

  log "Compose: $COMPOSE_FILE"

  SERVICES=$(
    docker compose \
      -f "$COMPOSE_FILE" \
      --project-directory "$COMPOSE_DIR" \
      config --services 2>/dev/null
  ) || die "Не удалось прочитать Compose-конфигурацию."

  printf '%s\n' "$SERVICES" | sed 's/^/  • /'

  if ! grep -Fxq 'remnanode' <<<"$SERVICES" &&
     (( HAS_NODE_CONTAINER == 0 )); then
    die "Не найден подтверждённый сервис remnanode."
  fi

  PROJECT=$(
    docker inspect remnanode \
      --format '{{ index .Config.Labels "com.docker.compose.project" }}' \
      2>/dev/null || true
  )

  if [[ -z "$PROJECT" || "$PROJECT" == '<no value>' ]]; then
    PROJECT=$(basename "$COMPOSE_DIR")
  fi

  success "Найден Compose-проект: $PROJECT"

else

  if (( HAS_NODE_CONTAINER == 1 )); then
    die "Контейнер найден, но Compose-файл отсутствует. Автоматическая очистка отменена."
  fi

  if [[ -d "$COMPOSE_DIR" ]]; then
    die "Каталог существует, но Compose-файл не найден."
  fi

  PROJECT=''
  skip "Compose-проект RemnaNode не обнаружен."

fi

# ============================================================
# SHOW PROJECT CONTAINERS
# ============================================================

section "Контейнеры проекта"

if [[ -n "$PROJECT" ]]; then

  docker ps -a \
    --filter "label=com.docker.compose.project=$PROJECT" \
    --format '  • {{.Names}} [{{.Status}}] {{.Image}}' ||
    true

fi

log ""
log "${Y}Будут остановлены все контейнеры этого Compose-проекта.${Z}"
log "Другие Compose-проекты не затрагиваются."

if ! ask_yes "Продолжить удаление этого проекта?"; then
  die "Удаление отменено."
fi


# ============================================================
# STOP AND REMOVE COMPOSE PROJECT
# ============================================================

section "Удаление Docker Compose"

if [[ -n "$COMPOSE_FILE" ]]; then

  if docker compose \
    -f "$COMPOSE_FILE" \
    --project-directory "$COMPOSE_DIR" \
    down --remove-orphans
  then
    success "Compose-стек остановлен."
  else
    error "Не удалось остановить Compose-проект."
    die "Очистка отменена."
  fi

  mapfile -t PROJECT_VOLUMES < <(
    docker volume ls -q \
      --filter "label=com.docker.compose.project=$PROJECT"
  )

  if ((${#PROJECT_VOLUMES[@]})); then

    SAFE_VOLUMES=()

    log "Найдены volumes проекта:"

    for vol in "${PROJECT_VOLUMES[@]}"; do
      printf '  • %s\n' "$vol"

      USERS=$(docker ps -aq --filter "volume=$vol")

      if [[ -z "$USERS" ]]; then
        SAFE_VOLUMES+=("$vol")
      else
        warn "Volume $vol используется другими контейнерами."
      fi
    done

    if ((${#SAFE_VOLUMES[@]})); then

      if ask_yes "Удалить проверенные неиспользуемые volumes?"; then

        if docker volume rm "${SAFE_VOLUMES[@]}" >/dev/null; then
          success "Неиспользуемые volumes удалены."
        else
          error "Не удалось удалить некоторые volumes."
        fi

      else

        skip "Volumes сохранены."

      fi

    else

      skip "Нет безопасных для удаления volumes."

    fi

  else

    skip "Volumes проекта не найдены."

  fi

fi

# ============================================================
# REMOVE PROJECT DIRECTORY
# ============================================================

section "Очистка каталога"

if [[ -d "$COMPOSE_DIR" ]]; then

  if [[ -f "$COMPOSE_FILE" &&
        "$COMPOSE_FILE" == "$COMPOSE_DIR/"* ]]; then

    rm -rf --one-file-system "$COMPOSE_DIR"

    success "Удалён $COMPOSE_DIR"

  else

    warn "Каталог оставлен: путь не удалось подтвердить."

  fi

else

  skip "Каталог уже отсутствует."

fi

# ============================================================
# LOGS AND LOGROTATE
# ============================================================

section "Удаление логов"

if [[ -f "$LOGROTATE_FILE" ]] &&
   grep -qF "$LOG_DIR" "$LOGROTATE_FILE"; then

  rm -f "$LOGROTATE_FILE"

  success "Удалена конфигурация logrotate."

else

  skip "Специальная конфигурация logrotate не найдена."

fi

if [[ -d "$LOG_DIR" ]]; then

  if ask_yes "Удалить каталог логов $LOG_DIR?"; then

    rm -rf --one-file-system "$LOG_DIR"

    success "Каталог логов удалён."

  else

    skip "Логи сохранены."

  fi

else

  skip "Каталог логов отсутствует."

fi

# ============================================================
# FINAL CHECKS
# ============================================================

section "Проверка остаточных компонентов"

if docker container inspect remnanode >/dev/null 2>&1; then

  error "Контейнер remnanode всё ещё существует."

else

  success "Контейнер remnanode отсутствует."

fi

if [[ -d "$COMPOSE_DIR" ]]; then

  warn "Каталог $COMPOSE_DIR остался."

else

  success "Каталог проекта отсутствует."

fi

# ============================================================
# FIREWALL CHECK
# ============================================================

section "Проверка Firewall"

if command -v ufw >/dev/null 2>&1; then

  UFW_STATUS=$(ufw status 2>/dev/null || true)

  if grep -qiE "${NODE_PORT}(/tcp)?" <<<"$UFW_STATUS"; then

    warn "В UFW обнаружено правило для порта $NODE_PORT."
    log "Проверь: ufw status numbered"

    if [[ -n "$PANEL_IP" ]]; then

      log ""
      log "Если правило точно относится только к этой ноде:"
      log "ufw delete allow from $PANEL_IP to any port $NODE_PORT proto tcp"

    else

      log "Удали только точное правило доступа к Node API."

    fi

  else

    success "Явное правило для NODE_PORT не обнаружено."

  fi

else

  skip "UFW не установлен."

fi

# ============================================================
# CERTIFICATES
# ============================================================

section "Проверка сертификатов"

if command -v certbot >/dev/null 2>&1; then

  warn "Certbot обнаружен. Сертификаты оставлены без изменений."
  log "Проверь список командой: certbot certificates"

  if [[ -n "$NODE_DOMAIN" ]]; then
    log "Ищи сертификат для: $NODE_DOMAIN"
  fi

else

  skip "Certbot не установлен. Возможно, сертификат обслуживает Caddy или панель."

fi

# ============================================================
# REPORT
# ============================================================

section "ИТОГОВЫЙ ОТЧЁТ"

log "Сервер: $(hostname -f 2>/dev/null || hostname)"
log "Домен: ${NODE_DOMAIN:-не указан}"
log "Node API port: $NODE_PORT"

log ""
log "${G}Выполнено (${#ok[@]}):${Z}"

if ((${#ok[@]})); then
  printf '  ✔ %s\n' "${ok[@]}"
else
  log "  — нет"
fi

log ""
log "${Y}Пропущено (${#skipped[@]}):${Z}"

if ((${#skipped[@]})); then
  printf '  • %s\n' "${skipped[@]}"
else
  log "  — нет"
fi

log ""
log "${Y}Требует внимания (${#warnings[@]}):${Z}"

if ((${#warnings[@]})); then
  printf '  ⚠ %s\n' "${warnings[@]}"
else
  log "  — нет"
fi

log ""
log "${R}Ошибки (${#failed[@]}):${Z}"

if ((${#failed[@]})); then
  printf '  ✖ %s\n' "${failed[@]}"
else
  log "  — нет"
fi

# ============================================================
# FINAL INSTRUCTIONS
# ============================================================

section "Завершающие действия"

log "Проверь следующие пункты:"
log ""
log "1. Remnawave: запись ноды удалена."
log "2. eGames: SSH-доступ к VPS отозван."
log "3. DNS: A/AAAA-запись удалена, если больше не нужна."
log "4. Сертификаты: общие wildcard-сертификаты сохранены."
log "5. Firewall: удалено только ненужное правило Node API."
log "6. NetBird: устройство удалено, если больше не используется."
log ""
log "Не удаляй системные Nginx/Caddy, Docker или UFW целиком."

if ((${#failed[@]})); then

  log "${R}${W}ЗАВЕРШЕНО С ОШИБКАМИ. Нужна проверка.${Z}"
  exit 2

elif ((${#warnings[@]})); then

  log "${Y}${W}ОСНОВНАЯ ОЧИСТКА ЗАВЕРШЕНА.${Z}"
  log "${Y}Остались пункты для проверки.${Z}"

else

  log "${G}${W}ОЧИСТКА ЗАВЕРШЕНА УСПЕШНО.${Z}"

fi
