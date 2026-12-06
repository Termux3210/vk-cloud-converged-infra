# 02-ansible — конфигурация и деплой

## Структура

```
site.yml                 # точка входа: БД -> app -> LB -> харденинг
inventory/demo.yml       # demo-режим (валидация ролей перед облачным деплоем)
inventory/production.yml # генерируется из Terraform outputs (scripts/gen_inventory.py)
group_vars/all/main.yml  # не-секретные параметры
group_vars/all/vault.yml # секреты, зашифрованы Ansible Vault
roles/hardening          # ufw (только 22/80/443), SSH только по ключам, fail2ban
roles/db_mysql8          # demo: MySQL 8.0 в docker (в production роль не выполняется)
roles/flask_backend      # клонирование upstream + overlay, venv, systemd-инстансы
roles/haproxy            # round-robin, health check, TLS (Let's Encrypt / self-signed)
```

## Запуск

```bash
ansible-playbook -i inventory/production.yml site.yml --ask-vault-pass
# demo-режим:
ansible-playbook -i inventory/demo.yml site.yml --ask-vault-pass --ask-become-pass
```

## Секреты (Ansible Vault)

Пароль vault для проверки задания: `cloudsec2026`.
В production пароль хранится в менеджере секретов и в репозиторий не попадает.

```bash
ansible-vault view group_vars/all/vault.yml --ask-vault-pass
ansible-vault edit group_vars/all/vault.yml --ask-vault-pass   # изменить
```

## Как прод-инвентори связан с Terraform

Группы: `lbs` <- `lb-1` (публичный IP), `appservers` <- `app-1`/`app-2`
(приватные IP), `dbservers` пустая — managed MySQL создаётся Terraform'ом,
Ansible в БД ничего не ставит. Роль `db_mysql8` выполняется только в
demo-режиме (см. `docs/demo-stand.md`).
