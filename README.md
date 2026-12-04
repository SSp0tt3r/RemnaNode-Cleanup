
# 🚀 RemnaNode Cleanup

### 🧹 Безопасное удаление RemnaNode, установленной через eGames

<p align="center">
  <a href="https://github.com/SSp0tt3r/RemnaNode-Cleanup">
    <img src="https://img.shields.io/badge/RemnaNode-Cleanup-00C853?style=for-the-badge&logo=docker&logoColor=white">
  </a>
  <img src="https://img.shields.io/badge/eGames-Compatible-blue?style=for-the-badge">
  <img src="https://img.shields.io/badge/Bash-Script-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white">
</p>

**RemnaNode Cleanup** — инструмент для автоматической очистки VPS от RemnaNode, установленной через eGames в режиме:

`Add node to panel → Automatically over SSH`

Помогает удалить Docker Compose-проект ноды, связанные файлы, логи и ненужные компоненты, не затрагивая панель Remnawave и другие Docker-проекты.

---

## ✨ Возможности

| Функция | Описание |
|---|---|
| 🛡️ Проверка системы | Проверка Root, Docker и Docker Compose |
| 🔍 Поиск RemnaNode | Проверка Compose-проекта и контейнеров |
| 🐳 Docker Cleanup | Остановка и удаление проекта ноды |
| 💾 Защита Volumes | Проверка использования перед удалением |
| 📂 Очистка файлов | Удаление `/opt/remnanode` |
| 📋 Очистка логов | Удаление логов и конфигурации logrotate |
| 🔥 Firewall Check | Поиск правил Node API |
| 🔐 SSL Check | Проверка наличия сертификатов |
| 📊 Отчёт | Итоговый отчёт о выполненных операциях |

---

## ⚡ Быстрый запуск

> ⚠️ Запускать непосредственно на VPS удаляемой ноды, а НЕ на сервере панели Remnawave.

### 📥 Команда установки и запуска

Скопируй команду:

```bash
curl -fL \
  https://raw.githubusercontent.com/SSp0tt3r/RemnaNode-Cleanup/main/remnanode-cleanup.sh \
  -o /root/remnanode-cleanup.sh \
&& bash -n /root/remnanode-cleanup.sh \
&& bash /root/remnanode-cleanup.sh
```

### 🔗 Прямая ссылка на скрипт

https://raw.githubusercontent.com/SSp0tt3r/RemnaNode-Cleanup/main/remnanode-cleanup.sh

### 📦 Клонирование репозитория

```bash
git clone https://github.com/SSp0tt3r/RemnaNode-Cleanup.git
cd RemnaNode-Cleanup
chmod +x remnanode-cleanup.sh
bash remnanode-cleanup.sh
```

---

## 🖥️ Как работает скрипт?

### 1️⃣ Предварительная проверка

- Проверяет права root.
- Проверяет Docker и Docker Compose.
- Определяет наличие RemnaNode.
- Проверяет Compose-конфигурацию.
- Показывает найденные контейнеры.

### 2️⃣ Подтверждение удаления

Перед началом очистки скрипт запрашивает подтверждение.

Без подтверждения удаление не начинается.

### 3️⃣ Удаление Docker-проекта

- Останавливает Compose-проект.
- Удаляет контейнеры проекта.
- Проверяет Docker Volumes.
- Не удаляет volumes, используемые другими контейнерами.
- Запрашивает отдельное подтверждение удаления безопасных volumes.

### 4️⃣ Очистка файлов

- `/opt/remnanode`
- `/var/log/remnanode`
- `/etc/logrotate.d/remnanode`

### 5️⃣ Финальная диагностика

Скрипт проверяет остаточные компоненты и формирует отчёт.

---

## 🛡️ Безопасность

Скрипт НЕ удаляет:

- ❌ Docker Engine.
- ❌ Другие Docker Compose-проекты.
- ❌ Системный Nginx.
- ❌ Системный Caddy.
- ❌ UFW целиком.
- ❌ Общие SSL-сертификаты.
- ❌ DNS-записи автоматически.
- ❌ Панель Remnawave.

Docker Volumes проверяются отдельно перед удалением.

---

## ⚠️ Важно перед запуском

Перед очисткой необходимо:

1. Отключить ноду в панели Remnawave.
2. Удалить запись ноды из панели.
3. На сервере панели запустить `rr`.
4. Перейти в `4. Расширения ноды`.
5. Открыть `SSH-доступ к удалённому серверу`.
6. Найти нужный VPS и выбрать `5. Отозвать доступ`.
7. Убедиться, что домен ноды больше не используется.

Не удаляйте общие wildcard-сертификаты панели и DNS-записи, которые используются другими сервисами.

---

## 📚 Документация

- [Remnawave Documentation](https://docs.rw/)
- [eGames — Remnawave Reverse-Proxy](https://wiki.egam.es/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

---

## 💡 Обратная связь

Нашли ошибку или есть предложение?

Создайте [Issue](https://github.com/SSp0tt3r/RemnaNode-Cleanup/issues) или отправьте Pull Request.

Если проект оказался полезен — ⭐ поставьте звезду репозиторию!

---

## 🔗 Репозиторий

<p align="center">
  <a href="https://github.com/SSp0tt3r/RemnaNode-Cleanup">
    <img src="https://img.shields.io/badge/GitHub-SSp0tt3r%2FRemnaNode--Cleanup-181717?style=for-the-badge&logo=github">
  </a>
</p>

<p align="center">
  <b>🚀 RemnaNode Cleanup</b><br>
  <i>Clean VPS. Safe cleanup. No unnecessary leftovers.</i>
</p>
