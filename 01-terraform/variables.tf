variable "project_id" {
  description = "VK Cloud project ID"
  type        = string
}

variable "cloud_username" {
  description = "Имя пользователя VK Cloud"
  type        = string
  sensitive   = true
}

variable "cloud_password" {
  description = "Пароль пользователя VK Cloud"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "Регион VK Cloud"
  type        = string
  default     = "region-1"
}

variable "az_lb" {
  description = "Зона доступности балансировщика (Москва: MS1, ME1, PA2; GZ1 выводится из эксплуатации)"
  type        = string
  default     = "MS1"
}

variable "az_app1" {
  description = "Зона доступности app-1"
  type        = string
  default     = "ME1"
}

variable "az_app2" {
  description = "Зона доступности app-2"
  type        = string
  default     = "PA2"
}

variable "admin_cidr" {
  description = "CIDR администратора — только с него разрешён SSH 22 к ВМ (задайте свой /32)"
  type        = string
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}

variable "lb_flavor_id" {
  description = "Флейвор ВМ балансировщика (HAProxy)"
  type        = string
  default     = "Standard-1-2-20"
}

variable "app_flavor_id" {
  description = "Флейвор app-серверов"
  type        = string
  default     = "Standard-1-2-20"
}

variable "image_name" {
  description = "Образ ОС для всех ВМ"
  type        = string
  default     = "Ubuntu 22.04 LTS 64-bit"
}

variable "app_net_cidr" {
  description = "Подсеть для app-серверов и БД"
  type        = string
  default     = "10.10.0.0/24"
}

variable "db_datastore_version" {
  description = "Версия managed MySQL"
  type        = string
  default     = "8.0"
}

variable "db_flavor_id" {
  description = "Класс хоста инстанса MySQL"
  type        = string
  default     = "Standard-1-2-20"
}

variable "db_volume_type" {
  description = "Тип тома инстанса MySQL"
  type        = string
  default     = "cinder"
}

variable "db_disk_size_gb" {
  description = "Размер диска инстанса MySQL, ГБ"
  type        = number
  default     = 20
}

variable "db_availability_zone" {
  description = "Зона доступности инстанса MySQL (пусто — как у app-1)"
  type        = string
  default     = ""
}

variable "db_name" {
  description = "Имя базы данных приложения"
  type        = string
  default     = "appdb"
}

variable "db_user" {
  description = "Имя пользователя БД"
  type        = string
  default     = "appuser"
}

variable "db_user_password" {
  description = "Пароль пользователя БД (должен совпадать со значением в Ansible Vault)"
  type        = string
  sensitive   = true
}
