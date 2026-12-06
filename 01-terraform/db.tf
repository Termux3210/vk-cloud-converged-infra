# Managed MySQL 8.0 (PaaS) — создаётся вместе с БД и пользователем приложения
resource "vkcs_db_instance" "db" {
  name              = "app-db"
  flavor_id         = var.db_flavor_id
  size              = var.db_disk_size_gb
  volume_type       = var.db_volume_type
  availability_zone = var.db_availability_zone != "" ? var.db_availability_zone : var.az_app1

  datastore {
    type    = "mysql"
    version = var.db_datastore_version
  }

  network {
    uuid            = vkcs_networking_network.app_net.id
    security_groups = [vkcs_networking_secgroup.sg_db.name]
  }

  depends_on = [vkcs_networking_router_interface.router_if]
}

resource "vkcs_db_database" "appdb" {
  dbms_id = vkcs_db_instance.db.id
  name    = var.db_name
  charset = "utf8mb4"
  collate = "utf8mb4_general_ci"
}

resource "vkcs_db_user" "appuser" {
  dbms_id   = vkcs_db_instance.db.id
  name      = var.db_user
  password  = var.db_user_password
  databases = [var.db_name]
}
