# Пример значений для окружения STAGE.

zone          = "ru-central1-b"
vm_name       = "future20-stage-vm"
cores         = 2
memory        = 4
core_fraction = 100
platform_id   = "standard-v3"

disk_name = "future20-stage-boot"
disk_size = 40
disk_type = "network-ssd"
image_id  = "fd8v76jjfrhmkq9p1t5f"

subnet_id  = "e9cXXXXXXXXXXXXXXXXX" # замените на ID подсети STAGE
enable_nat = true

ssh_user       = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAA...REPLACE_ME user@stage"

preemptible = false

labels = {
  env     = "stage"
  project = "future-2-0"
  managed = "terraform"
}

description = "STAGE VM for Future 2.0 pre-production checks"
