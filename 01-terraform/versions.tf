terraform {
  required_version = ">= 1.6.0"

  required_providers {
    vkcs = {
      source  = "vk-cs/vkcs"
      version = "~> 0.10"
    }
  }
}

provider "vkcs" {
  project_id = var.project_id

  username = var.cloud_username
  password = var.cloud_password
}
