variable "name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "zone" {
  description = "Зона доступности, в которой создаются ВМ и диск"
  type        = string
}

variable "cores" {
  description = "Количество vCPU"
  type        = number

  validation {
    condition     = var.cores >= 2
    error_message = "Количество ядер должно быть не меньше 2."
  }
}

variable "memory" {
  description = "Объём RAM в ГБ"
  type        = number

  validation {
    condition     = var.memory >= 1
    error_message = "Объём RAM должен быть не меньше 1 ГБ."
  }
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU, %"
  type        = number
  default     = 100
}

variable "platform_id" {
  description = "Платформа ВМ (например, standard-v3)"
  type        = string
  default     = "standard-v3"
}

variable "disk_name" {
  description = "Имя подключаемого загрузочного диска"
  type        = string
}

variable "disk_size" {
  description = "Размер подключаемого диска в ГБ"
  type        = number

  validation {
    condition     = var.disk_size >= 10
    error_message = "Размер диска должен быть не меньше 10 ГБ."
  }
}

variable "disk_type" {
  description = "Тип диска (network-hdd, network-ssd и т.д.)"
  type        = string
  default     = "network-ssd"
}

variable "image_id" {
  description = "ID образа ОС для загрузочного диска"
  type        = string
}

variable "subnet_id" {
  description = "ID подсети для сетевого интерфейса ВМ"
  type        = string
}

variable "enable_nat" {
  description = "Выдавать ли публичный IP (NAT)"
  type        = bool
  default     = true
}

variable "security_group_ids" {
  description = "Список ID групп безопасности"
  type        = list(string)
  default     = []
}

variable "ssh_user" {
  description = "Имя пользователя для SSH"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ (содержимое *.pub)"
  type        = string
  sensitive   = true
}

variable "preemptible" {
  description = "Создавать прерываемую ВМ"
  type        = bool
  default     = false
}

variable "labels" {
  description = "Метки для ВМ и диска"
  type        = map(string)
  default     = {}
}

variable "description" {
  description = "Описание ВМ"
  type        = string
  default     = ""
}
