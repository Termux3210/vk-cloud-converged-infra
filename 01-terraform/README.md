# 01-terraform — VK Cloud IaaS + PaaS

Описание production-инфраструктуры проекта:

| Ресурс | Кол-во | Зона | Комментарий |
|---|---|---|---|
| `lb-1` (HAProxy) | 1 | MS1 | единственная ВМ с плавающим IP |
| `app-1`, `app-2` | 2 | ME1 и PA2 | приватная сеть, доступны только балансировщику |
| `app-db` (managed MySQL) | 1 | ME1 | PaaS-инстанс MySQL 8.0, 3306 только от app-серверов |

## Применение

```bash
cp terraform.tfvars.example terraform.tfvars   # заполнить своими значениями
terraform init
terraform plan
terraform apply
```

Проверка конфигурации без применения: `../scripts/validate_terraform.sh`
(`terraform fmt` + `terraform init -backend=false` + `terraform validate`).

После применения сгенерировать Ansible-inventory из outputs:

```bash
terraform output -json > /tmp/tf_out.json
python3 ../scripts/gen_inventory.py /tmp/tf_out.json ../02-ansible/inventory/production.yml
```

## Настройка доступа

Аутентификация — логин и пароль пользователя облака (`username` / `password` в
`terraform.tfvars`; не коммитится). `admin_cidr` задайте как свой адрес `/32` —
SSH к ВМ разрешён только с него. Пароль пользователя БД должен совпадать со
значением в `02-ansible/group_vars/all/vault.yml`, иначе приложение не
подключится к базе.
