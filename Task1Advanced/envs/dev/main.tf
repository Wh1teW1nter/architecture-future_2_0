terraform {
  required_version = ">= 1.5.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.100.0"
    }
  }
}

# Креды не хардкодятся: YC_TOKEN / YC_CLOUD_ID / YC_FOLDER_ID из окружения.
provider "yandex" {
  zone = var.zone
}

module "vm" {
  source = "../../modules/vm"

  name               = var.vm_name
  zone               = var.zone
  cores              = var.cores
  memory             = var.memory
  core_fraction      = var.core_fraction
  platform_id        = var.platform_id
  disk_name          = var.disk_name
  disk_size          = var.disk_size
  disk_type          = var.disk_type
  image_id           = var.image_id
  subnet_id          = var.subnet_id
  enable_nat         = var.enable_nat
  security_group_ids = var.security_group_ids
  ssh_user           = var.ssh_user
  ssh_public_key     = var.ssh_public_key
  preemptible        = var.preemptible
  labels             = var.labels
  description        = var.description
}
