#!/usr/bin/env python3
"""Генерирует Ansible inventory из `terraform output -json` (01-terraform).

Использование:
    terraform output -json > /tmp/tf_out.json
    python3 gen_inventory.py /tmp/tf_out.json ../02-ansible/inventory/production.yml
"""
import json
import sys

tf = json.load(open(sys.argv[1], encoding="utf-8"))

lb_ip = tf["lb_public_ip"]["value"]
app_ips = tf["app_private_ips"]["value"]
db_ip = tf["db_host"]["value"]

lines = [
    "# Автогенерация: scripts/gen_inventory.py — не править руками",
    "all:",
    "  children:",
    "    lbs:",
    "      hosts:",
    "        lb-1:",
    f"          ansible_host: {lb_ip}",
    "          ansible_user: ubuntu",
    "          ansible_ssh_private_key_file: ~/.ssh/infra-key",
    "    appservers:",
    "      vars:",
    f"        db_host: {db_ip}",
    "      hosts:",
]
for i, ip in enumerate(app_ips, start=1):
    lines += [
    f"        app-{i}:",
    f"          ansible_host: {ip}",
    "          ansible_user: ubuntu",
    "          ansible_ssh_private_key_file: ~/.ssh/infra-key",
    "          webapp_instances:",
    f"            - {{ name: app-{i}, port: 5000 }}",
    ]
lines += [
    "    dbservers: {}   # managed MySQL — управляется Terraform",
    "",
]

with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as fh:
    fh.write("\n".join(lines))
print(f"OK -> {sys.argv[2]}")
