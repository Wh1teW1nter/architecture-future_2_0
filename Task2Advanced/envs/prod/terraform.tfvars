zone          = "ru-central1-c"
vm_name       = "future20-prod-vm"
cores         = 4
memory        = 8
core_fraction = 100
platform_id   = "standard-v3"

disk_name = "future20-prod-boot"
disk_size = 100
disk_type = "network-ssd"
image_id  = "fd8v76jjfrhmkq9p1t5f"

subnet_id  = "e9dXXXXXXXXXXXXXXXXX"
enable_nat = false

ssh_user       = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAA...REPLACE_ME user@prod"

preemptible = false

labels = {
  env     = "prod"
  project = "future-2-0"
  managed = "terraform"
  cicd    = "github-actions"
}

description = "PROD VM (Task2 CI/CD + remote state)"
