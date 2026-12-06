locals {
  app_zones = [var.az_app1, var.az_app2]
}

# Балансировщик — зона MS1
resource "vkcs_compute_instance" "lb" {
  name              = "lb-1"
  flavor_id         = var.lb_flavor_id
  security_groups   = [vkcs_networking_secgroup.sg_lb.name]
  availability_zone = var.az_lb
  key_pair          = vkcs_compute_keypair.ssh_key.name

  network {
    uuid = vkcs_networking_network.app_net.id
  }

  block_device {
    uuid                  = data.vkcs_images_image.os_image.id
    source_type           = "image"
    volume_type           = "cinder"
    volume_size           = 10
    boot_index            = 0
    destination_type      = "volume"
    delete_on_termination = true
  }
}

# App-серверы — зоны ME1 и PA2 (каждая ВМ в своей зоне, по заданию)
resource "vkcs_compute_instance" "app" {
  count = 2

  name              = "app-${count.index + 1}"
  flavor_id         = var.app_flavor_id
  security_groups   = [vkcs_networking_secgroup.sg_app.name]
  availability_zone = local.app_zones[count.index]
  key_pair          = vkcs_compute_keypair.ssh_key.name

  network {
    uuid = vkcs_networking_network.app_net.id
  }

  block_device {
    uuid                  = data.vkcs_images_image.os_image.id
    source_type           = "image"
    volume_type           = "cinder"
    volume_size           = 10
    boot_index            = 0
    destination_type      = "volume"
    delete_on_termination = true
  }
}

# Плавающий IP только у балансировщика — app-серверы в приватной сети
resource "vkcs_networking_floatingip" "lb_fip" {
  pool = data.vkcs_networking_network.extnet.name
}

resource "vkcs_compute_floatingip_associate" "lb_fip_assoc" {
  floating_ip = vkcs_networking_floatingip.lb_fip.address
  instance_id = vkcs_compute_instance.lb.id
}
