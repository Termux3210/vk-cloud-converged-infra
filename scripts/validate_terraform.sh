#!/usr/bin/env bash
# Форматирование и валидация Terraform-конфигурации
set -euo pipefail
cd "$(dirname "$0")/../01-terraform"

terraform fmt -recursive
terraform init -backend=false
terraform validate
