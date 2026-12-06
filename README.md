# Конвергентная инфраструктура — VK Cloud (IaaS + PaaS)

Production-проект: Terraform описывает инфраструктуру облака (3 ВМ в разных
зонах доступности + managed MySQL 8.0), Ansible разворачивает и защищает её
(hardening, Flask-бэкенды, HAProxy с TLS). Секреты — Ansible Vault.

## Соответствие заданию

| Пункт задания | Где реализовано |
|---|---|
| Terraform: 3 ВМ, каждая в своей зоне доступности | [`01-terraform/instances.tf`](01-terraform/instances.tf) — `lb-1` (MS1), `app-1` (ME1), `app-2` (PA2) |
| 1 ВМ — HAProxy, 2 ВМ — бэкенды Python-приложения | роль [`02-ansible/roles/haproxy`](02-ansible/roles/haproxy) + [`02-ansible/roles/flask_backend`](02-ansible/roles/flask_backend) |
| Security Groups с продуманными правилами | [`01-terraform/security.tf`](01-terraform/security.tf) — таблица правил ниже |
| Terraform: инстанс MySQL 8.0 | [`01-terraform/db.tf`](01-terraform/db.tf) — версия, класс хоста (flavor), диск 20 ГБ |
| Автоматическое создание БД и пользователя | [`db.tf`](01-terraform/db.tf): `vkcs_db_database` + `vkcs_db_user` |
| СУБД доступна только app-серверам | `sg-db`: 3306 только от `sg-app` (по security group источника) |
| Ansible: ufw — только необходимые порты | [`roles/hardening/tasks/main.yml`](02-ansible/roles/hardening/tasks/main.yml): LB — 22/80/443 (по заданию), app-серверы — 22/5000 (порт приложения для балансировщика), см. `group_vars/lbs.yml`, `group_vars/appservers.yml` |
| SSH только по ключам | та же роль: `PasswordAuthentication no`, `PermitRootLogin prohibit-password` |
| fail2ban от брутфорса SSH | та же роль: jail `sshd`, backend systemd |
| Роль бэкендов: пакеты, клонирование simple-webapp-flask, запуск | [`roles/flask_backend/tasks/main.yml`](02-ansible/roles/flask_backend/tasks/main.yml), overlay приложения — [`app/`](app) |
| Подключение к БД, секреты в Ansible Vault | [`group_vars/all/vault.yml`](02-ansible/group_vars/all/vault.yml) + env-файлы инстансов |
| Роль HAProxy: round-robin, health check, Let's Encrypt | [`roles/haproxy`](02-ansible/roles/haproxy) |

## Архитектура

```mermaid
flowchart TB
    U["Интернет"] -->|"80/443"| LB
    subgraph Z1["зона MS1"]
        LB["ВМ lb-1 (sg-lb)<br/>HAProxy: round-robin,<br/>health check, TLS"]
    end
    LB -->|"5000 — только с sg-lb"| A1
    LB -->|"5000 — только с sg-lb"| A2
    subgraph Z2["зона ME1"]
        A1["ВМ app-1 (sg-app)<br/>Flask :5000"]
        DB["managed MySQL 8.0 (sg-db)<br/>диск 20 ГБ"]
    end
    subgraph Z3["зона PA2"]
        A2["ВМ app-2 (sg-app)<br/>Flask :5000"]
    end
    A1 -->|"3306 — только с sg-app"| DB
    A2 -->|"3306 — только с sg-app"| DB
```

Подробно о правилах безопасности и потоках трафика: [`docs/architecture.md`](docs/architecture.md).

## Security Groups

| Группа | Правило | Источник | Назначение |
|---|---|---|---|
| `sg-lb` | 80, 443/tcp | `0.0.0.0/0` | пользователи приложения |
| `sg-lb` | 22/tcp | CIDR администратора | управление |
| `sg-app` | 5000/tcp | **`sg-lb`** (по группе) | бэкенды доступны только балансировщику |
| `sg-app` | 22/tcp | CIDR администратора | управление |
| `sg-db` | 3306/tcp | **`sg-app`** (по группе) | БД доступна только app-серверам |

Межгрупповые правила (`remote_group_id`) переживают смену IP-адресов и не
пропускают ничего лишнего — доступ определяется членством в security group,
а не адресами.

## Структура репозитория

```
01-terraform/   инфраструктура облака: ВМ, сеть, security groups, managed MySQL
02-ansible/     roles: hardening, flask_backend, haproxy, db_mysql8 (demo)
app/            overlay приложения поверх upstream simple-webapp-flask
docs/           архитектура, demo-прогон, скриншоты живого прогона
scripts/        генерация inventory из Terraform outputs, валидация
```

## Быстрый старт

```bash
# 1. Инфраструктура облака
cd 01-terraform
cp terraform.tfvars.example terraform.tfvars    # заполнить своими значениями
terraform init && terraform apply

# 2. Inventory из outputs
terraform output -json > /tmp/tf_out.json
python3 ../scripts/gen_inventory.py /tmp/tf_out.json ../02-ansible/inventory/production.yml

# 3. Конфигурация и деплой
cd ../02-ansible
ansible-playbook -i inventory/production.yml site.yml --ask-vault-pass
```

Пароль Ansible Vault для проверки задания: `cloudsec2026`
(`ansible-vault view group_vars/all/vault.yml --ask-vault-pass`).
Все значения в vault.yml и сам пароль — учебные, используются только
demo-прогоном; в production пароль хранится в менеджере секретов и в
репозиторий не попадает.

## Живой прогон (demo)

Ansible-роли валидированы живым прогоном в demo-режиме
(`inventory/demo.yml`) до применения Terraform-конфигурации в облаке:
MySQL 8.0, два инстанса приложения, HAProxy с TLS, полный hardening.
Скриншоты прогона и `terraform validate` —
[`docs/demo-stand.md`](docs/demo-stand.md).

> Зоны доступности (переменные `az_lb`, `az_app1`, `az_app2`): в московском
> регионе VK Cloud это `MS1`, `ME1`, `PA2`; зона `GZ1` выводится из
> эксплуатации и не используется. Проверьте актуальный список зон для своего
> проекта в личном кабинете и при необходимости переопределите в tfvars.
