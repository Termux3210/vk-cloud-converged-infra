# Группа безопасности балансировщика: наружу только 80/443, SSH — только админу
resource "vkcs_networking_secgroup" "sg_lb" {
  name        = "sg-lb"
  description = "HAProxy: 80/443 public, 22 admin only"
}

resource "vkcs_networking_secgroup_rule" "lb_http" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = vkcs_networking_secgroup.sg_lb.id
}

resource "vkcs_networking_secgroup_rule" "lb_https" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 443
  port_range_max    = 443
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = vkcs_networking_secgroup.sg_lb.id
}

resource "vkcs_networking_secgroup_rule" "lb_ssh" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.admin_cidr
  security_group_id = vkcs_networking_secgroup.sg_lb.id
}

# Группа app-серверов: трафик к приложению — только от балансировщика
resource "vkcs_networking_secgroup" "sg_app" {
  name        = "sg-app"
  description = "App servers: 5000 only from LB, 22 admin only"
}

resource "vkcs_networking_secgroup_rule" "app_from_lb" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 5000
  port_range_max    = 5000
  remote_group_id   = vkcs_networking_secgroup.sg_lb.id
  security_group_id = vkcs_networking_secgroup.sg_app.id
}

resource "vkcs_networking_secgroup_rule" "app_ssh" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.admin_cidr
  security_group_id = vkcs_networking_secgroup.sg_app.id
}

# Группа СУБД: 3306 разрешён только app-серверам (sg-app)
resource "vkcs_networking_secgroup" "sg_db" {
  name        = "sg-db"
  description = "MySQL: 3306 only from app servers"
}

resource "vkcs_networking_secgroup_rule" "db_from_app" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 3306
  port_range_max    = 3306
  remote_group_id   = vkcs_networking_secgroup.sg_app.id
  security_group_id = vkcs_networking_secgroup.sg_db.id
}
