zone          = "ru-central1-a"
vm_name       = "future20-dev-vm"
cores         = 2
memory        = 2
core_fraction = 50
platform_id   = "standard-v3"

disk_name = "future20-dev-boot"
disk_size = 20
disk_type = "network-hdd"
image_id  = "fd8v76jjfrhmkq9p1t5f"

subnet_id  = "e9b9lkiidtbduuta0ihe"
enable_nat = true

ssh_user       = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPzzJqEFfZ3BXP0qz45gxhjplJqlRBapv5siPrSr3OOY reckless@DESKTOP-8O670K8"

preemptible = true

labels = {
  env     = "dev"
  project = "future-2-0"
  managed = "terraform"
  cicd    = "github-actions"
}

description = "DEV VM (Task2 CI/CD + remote state)"
