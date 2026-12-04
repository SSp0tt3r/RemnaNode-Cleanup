
# RemnaNode Cleanup 🧹

Скрипт для безопасного удаления RemnaNode с VPS без затрагивания панели Remnawave и других проектов.

🚀 **Быстрый запуск**

```bash
curl -fL https://raw.githubusercontent.com/SSp0tt3r/RemnaNode-Cleanup/main/remnanode-cleanup.sh -o remnanode-cleanup.sh && bash remnanode-cleanup.sh
```

## Возможности

- 🐳 Остановка и удаление Docker Compose-проекта RemnaNode.
- 🗑️ Очистка файлов и логов ноды.
- 📦 Проверка Docker volumes перед удалением.
- 🔍 Проверка возможных оставшихся настроек.
- 🛡️ Защита от случайного удаления других проектов.

## Требования

- Linux VPS
- Root-доступ
- Docker и Docker Compose

## Важно

Скрипт запускается **на VPS удаляемой ноды**, а не на сервере панели.

Удаление записи из Remnawave, отзыв SSH-доступа через eGames и очистка DNS выполняются отдельно.

Скрипт не удаляет глобальные настройки Docker, Nginx, Caddy и другие проекты.

## Установка вручную

```bash
git clone https://github.com/SSp0tt3r/RemnaNode-Cleanup.git
cd RemnaNode-Cleanup
bash remnanode-cleanup.sh
```

## Обратная связь

Нашли ошибку или есть предложение? Создайте [Issue](https://github.com/SSp0tt3r/RemnaNode-Cleanup/issues).

---

⭐ Если проект оказался полезен — поставьте звезду репозиторию!
