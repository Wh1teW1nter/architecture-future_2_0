variable "zone" {
  type = string
}

variable "vm_name" {
  type = string
}

variable "cores" {
  type = number
}

variable "memory" {
  type = number
}

variable "core_fraction" {
  type    = number
  default = 100
}

variable "platform_id" {
  type    = string
  default = "standard-v3"
}

variable "disk_name" {
  type = string
}

variable "disk_size" {
  type = number
}

variable "disk_type" {
  type    = string
  default = "network-ssd"
}

variable "image_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "enable_nat" {
  type    = bool
  default = true
}

variable "security_group_ids" {
  type    = list(string)
  default = []
}

variable "ssh_user" {
  type    = string
  default = "ubuntu"
}

variable "ssh_public_key" {
  type      = string
  sensitive = true
}

variable "preemptible" {
  type    = bool
  default = false
}

variable "labels" {
  type    = map(string)
  default = {}
}

variable "description" {
  type    = string
  default = ""
}
