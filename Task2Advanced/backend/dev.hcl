# Yandex Object Storage (S3-совместимый). Секреты только в env.
bucket = "future20-tf-state-fk"
key    = "Task2Advanced/envs/dev/terraform.tfstate"
region = "ru-central1"

endpoints = {
  s3 = "https://storage.yandexcloud.net"
}

skip_region_validation      = true
skip_credentials_validation = true
skip_metadata_api_check     = true
skip_requesting_account_id  = true
skip_s3_checksum            = true
use_path_style              = true
