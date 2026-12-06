# Расширенный форк simple-webapp-flask

За основу взят [mmumshad/simple-webapp-flask](https://github.com/mmumshad/simple-webapp-flask).
Ansible-роль `02-ansible/roles/flask_backend` клонирует upstream-репозиторий и
накладывает поверх два файла из `app/overlay/` (см. задание: «Клонирование
проекта из репозитория»).

## Отличия от upstream

| Что | Зачем |
|---|---|
| `/` возвращает `Welcome to <INSTANCE>!` | видно, какой бэкенд ответил — round-robin HAProxy виден в curl |
| `/health` | endpoint для health check HAProxy (`option httpchk GET /health`) |
| `/db` | подключение к MySQL: `SELECT VERSION()`, счётчик посещений в таблице `visits`; при недоступности БД — HTTP 500 (это же — индикатор для health-мониторинга) |
| Порт из `APP_PORT` вместо жёсткого 5000 | два инстанса приложения в demo-прогоне (8081/8082); в production — 5000 |
| `requirements.txt`: `Flask`, `mysql-connector-python` | драйвер MySQL для `/db` |

Все параметры подключения (`APP_DB_HOST/PORT/NAME/USER/PASSWORD`) приложение
берёт из окружения; env-файлы формирует Ansible, пароль — из Ansible Vault.

## Файлы

- `overlay/app.py`, `overlay/requirements.txt` — накладываются ролью на
  upstream-клон (единственный сценарий запуска в проекте).
- `overlay/init.sql` — источник схемы таблицы `visits`: роль `db_mysql8`
  копирует его в контейнер MySQL (`docker-entrypoint-initdb.d`); приложение
  дополнительно делает `CREATE TABLE IF NOT EXISTS` при обращении к `/db`.
- `overlay/Dockerfile` — опциональная контейнеризация того же кода
  (Ansible-роль использует venv, не docker): `docker build app/overlay`.
