output "lb_public_ip" {
  description = "Публичный IP балансировщика"
  value       = vkcs_networking_floatingip.lb_fip.address
}

output "lb_private_ip" {
  description = "Приватный IP балансировщика"
  value       = vkcs_compute_instance.lb.network.0.fixed_ip_v4
}

output "app_private_ips" {
  description = "Приватные IP app-серверов (бэкенды HAProxy)"
  value       = [for i in vkcs_compute_instance.app : i.network.0.fixed_ip_v4]
}

output "db_host" {
  description = "Адрес managed MySQL в приватной сети"
  value       = vkcs_db_instance.db.ip[0]
}

output "availability_zones" {
  description = "Распределение ВМ по зонам доступности"
  value = {
    lb-1  = vkcs_compute_instance.lb.availability_zone
    app-1 = vkcs_compute_instance.app.0.availability_zone
    app-2 = vkcs_compute_instance.app.1.availability_zone
    db    = vkcs_db_instance.db.availability_zone
  }
}
