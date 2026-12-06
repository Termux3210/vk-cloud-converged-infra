data "vkcs_networking_network" "extnet" {
  name = "extnet"
}

data "vkcs_images_image" "os_image" {
  name = var.image_name
}

resource "vkcs_networking_network" "app_net" {
  name           = "app-net"
  admin_state_up = true
}

resource "vkcs_networking_subnet" "app_subnet" {
  name            = "app-subnet"
  network_id      = vkcs_networking_network.app_net.id
  cidr            = var.app_net_cidr
  dns_nameservers = ["8.8.8.8", "8.8.4.4"]
}

resource "vkcs_networking_router" "router" {
  name                = "app-router"
  admin_state_up      = true
  external_network_id = data.vkcs_networking_network.extnet.id
}

resource "vkcs_networking_router_interface" "router_if" {
  router_id = vkcs_networking_router.router.id
  subnet_id = vkcs_networking_subnet.app_subnet.id
}

resource "vkcs_compute_keypair" "ssh_key" {
  name       = "infra-key"
  public_key = var.ssh_public_key
}
