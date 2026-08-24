# Модуль не содержит блока provider и не хранит креды.
# Провайдер настраивается только в корневом модуле окружения.

resource "yandex_compute_disk" "boot" {
  name     = var.disk_name
  type     = var.disk_type
  zone     = var.zone
  size     = var.disk_size
  image_id = var.image_id
  labels   = var.labels
}

resource "yandex_compute_instance" "this" {
  name        = var.name
  platform_id = var.platform_id
  zone        = var.zone
  description = var.description
  labels      = var.labels

  resources {
    cores         = var.cores
    memory        = var.memory
    core_fraction = var.core_fraction
  }

  boot_disk {
    disk_id = yandex_compute_disk.boot.id
  }

  network_interface {
    subnet_id          = var.subnet_id
    nat                = var.enable_nat
    security_group_ids = var.security_group_ids
  }

  scheduling_policy {
    preemptible = var.preemptible
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
  }

  allow_stopping_for_update = true
}
