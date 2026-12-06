# Demo-прогон: проверка ролей

Проект описывает production-размещение в VK Cloud: Terraform поднимает
инфраструктуру ([01-terraform](../01-terraform), конфигурация проверена
`terraform validate` — скриншот ниже), Ansible настраивает ВМ и приложение.
Перед облачным деплоем Ansible-роли валидированы живым прогоном в
demo-режиме — тем же `site.yml`, что и для production.

Demo-режим включается инвентори `02-ansible/inventory/demo.yml`: группы
`lbs`, `appservers`, `dbservers` собираются на тестовом сервере. В
production-инвентори роль `db_mysql8` не выполняется никогда (группа
`dbservers` пустая) — managed MySQL управляется Terraform.

## Воспроизведение

```bash
ansible-playbook -i inventory/demo.yml site.yml --ask-vault-pass --ask-become-pass
```

## Результаты прогона

| Что | Скриншот |
|---|---|
| Репозиторий на тестовом сервере | `screenshots/00_repo_tree.png` |
| Полный прогон `site.yml` (PLAY RECAP) | `screenshots/01_ansible_playbook.png` |
| Секреты зашифрованы Vault (view с паролем) | `screenshots/02_vault_view.png` |
| ufw: policy deny, разрешены только необходимые порты | `screenshots/03_ufw_status.png` |
| fail2ban jail sshd | `screenshots/04_fail2ban.png` |
| SSH: пароли отключены | `screenshots/05_sshd_no_passwords.png` |
| MySQL 8.0, БД и пользователь | `screenshots/06_mysql_docker.png` |
| Два инстанса приложения | `screenshots/07_webapp_instances.png` |
| Round-robin через HAProxy | `screenshots/08_haproxy_rr.png` |
| `/db` — подключение к MySQL через балансировщик | `screenshots/09_haproxy_db_json.png` |
| HAProxy stats | `screenshots/10_haproxy_stats.png` |
| Доступ извне (публичный IP) | `screenshots/11_external_access.png` |
| `terraform validate` | `screenshots/12_terraform_validate.png` |
| TLS-сертификат (self-signed, ветка без домена) | `screenshots/13_tls_cert.png` |

## Примечания

- Let's Encrypt требует доменного имени: в demo-прогоне HAProxy работает на
  self-signed сертификате (ветка роли `haproxy_domain == ""`), в production
  та же роль выпускает сертификат через certbot.
- MySQL слушает `127.0.0.1` — сетевой аналог правила `sg-db` «только от
  app-серверов»: БД недоступна снаружи на сетевом уровне.
