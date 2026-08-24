# Task 1 — модульный Terraform для нескольких окружений

Универсальный модуль `modules/vm` создаёт ВМ с отдельным загрузочным диском и сетевым интерфейсом.
Модуль **не содержит** блока `provider` и **не хранит** токены/ключи — их задаёт только корневой модуль окружения через переменные окружения.

## Структура

```text
Task1Advanced/
├── modules/vm/
│   ├── main.tf        # диск + ВМ + сеть
│   ├── variables.tf   # входной интерфейс
│   ├── outputs.tf
│   └── versions.tf    # required_providers без конфигурации
└── envs/
    ├── dev/
    ├── stage/
    └── prod/
```

## Параметры модуля

| Переменная | Описание |
|---|---|
| `name` | Имя ВМ |
| `zone` | Зона доступности |
| `cores` | Число vCPU |
| `memory` | RAM, ГБ |
| `disk_name` / `disk_size` / `disk_type` | Подключаемый диск |
| `image_id` | Образ ОС |
| `subnet_id` | ID подсети |
| `ssh_user` / `ssh_public_key` | SSH-доступ |
| `enable_nat`, `security_group_ids`, `preemptible`, `labels`, … | Опционально |

## Outputs

- `instance_id`, `instance_name`, `fqdn`
- `internal_ip`, `external_ip`
- `disk_id`, `zone`, `subnet_id`

## Подготовка

1. Установите [Terraform](https://www.terraform.io/downloads) >= 1.5.
2. Экспортируйте креды облака (пример для Yandex Cloud):

```bash
export YC_TOKEN="<oauth-or-iam-token>"
export YC_CLOUD_ID="<cloud-id>"
export YC_FOLDER_ID="<folder-id>"
```

3. В `envs/<env>/terraform.tfvars` подставьте реальные `subnet_id`, `image_id` и `ssh_public_key`.

## Запуск по окружениям

Параметры окружения задаются через `-var-file` (или одноимённый `terraform.tfvars` в каталоге).

### DEV

```bash
cd Task1Advanced/envs/dev
terraform init
terraform plan  -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### STAGE

```bash
cd Task1Advanced/envs/stage
terraform init
terraform plan  -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### PROD

```bash
cd Task1Advanced/envs/prod
terraform init
terraform plan  -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

## Отличия конфигураций

| Параметр | DEV | STAGE | PROD |
|---|---|---|---|
| cores | 2 | 2 | 4 |
| memory, ГБ | 2 | 4 | 8 |
| disk, ГБ | 20 (HDD) | 40 (SSD) | 100 (SSD) |
| preemptible | true | false | false |
| NAT | true | true | false |

Один и тот же модуль переиспользуется во всех окружениях — меняются только значения переменных.
