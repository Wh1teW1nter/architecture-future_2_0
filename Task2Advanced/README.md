# Task 2 — CI/CD и удалённое состояние Terraform

Задание переиспользует модуль `Task1Advanced/modules/vm`, добавляет **S3-совместимый remote backend**
и автоматизирует `init` → `plan` → `apply` (apply только после явного approval).

## Структура

```text
Task2Advanced/
├── backend/                 # конфиги remote state (без секретов)
│   ├── dev.hcl
│   ├── stage.hcl
│   ├── prod.hcl
│   └── minio.dev.hcl.example
├── envs/
│   ├── dev/
│   ├── stage/
│   └── prod/
├── .github/workflows/terraform.yml   # GitHub Actions
├── .gitlab-ci.yml                    # альтернатива для GitLab
└── README.md
```

Модуль ВМ подключается так:

```hcl
module "vm" {
  source = "../../../Task1Advanced/modules/vm"
  ...
}
```

## Почему state не локальный

В каждом окружении объявлен пустой backend:

```hcl
backend "s3" {}
```

Параметры bucket/key/endpoint передаются через `-backend-config=../../backend/<env>.hcl`.
Ключи доступа к Object Storage задаются **только** переменными окружения / CI secrets:

- `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` (или `TF_STATE_ACCESS_KEY` / `TF_STATE_SECRET_KEY` в CI)
- для Yandex Cloud Compute: `YC_TOKEN`, `YC_CLOUD_ID`, `YC_FOLDER_ID`

Локальные `*.tfstate` в `.gitignore` и не коммитятся.

Изоляция окружений:

| Env   | State key                                      |
|-------|------------------------------------------------|
| dev   | `Task2Advanced/envs/dev/terraform.tfstate`     |
| stage | `Task2Advanced/envs/stage/terraform.tfstate`   |
| prod  | `Task2Advanced/envs/prod/terraform.tfstate`    |

## Локальный запуск

```bash
# 1) креды облака + доступа к bucket
export YC_TOKEN=...
export YC_CLOUD_ID=...
export YC_FOLDER_ID=...
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...

# 2) init с remote backend
cd Task2Advanced/envs/dev
terraform init -reconfigure -backend-config=../../backend/dev.hcl

# 3) plan / apply через var-file
terraform plan  -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

Аналогично для `stage` и `prod` (свои `backend/*.hcl` и `terraform.tfvars`).

### MinIO

Скопируйте `backend/minio.dev.hcl.example` → `backend/dev.hcl` (или отдельный файл)
и укажите endpoint `http://127.0.0.1:9000`. Bucket создайте заранее.

## CI/CD: GitHub Actions

Файл: `Task2Advanced/.github/workflows/terraform.yml`.

Чтобы Actions увидел workflow, скопируйте его в корень репозитория:

```bash
mkdir -p .github/workflows
cp Task2Advanced/.github/workflows/terraform.yml .github/workflows/terraform-task2.yml
```

### Секреты репозитория

| Secret | Назначение |
|--------|------------|
| `YC_TOKEN` | токен Yandex Cloud |
| `YC_CLOUD_ID` | cloud id |
| `YC_FOLDER_ID` | folder id |
| `TF_STATE_ACCESS_KEY` | access key Object Storage / MinIO |
| `TF_STATE_SECRET_KEY` | secret key Object Storage / MinIO |

### Environments (approval)

В GitHub → Settings → Environments создайте `dev`, `stage`, `prod`.
Для `stage`/`prod` включите **Required reviewers** — это и есть «apply по кнопке».

### Поведение pipeline

1. **Pull Request** — `terraform fmt` → `init` (remote) → `validate` → `plan` (по умолчанию `dev`). Apply **не** запускается.
2. **workflow_dispatch** — выбираете `environment` + `action=plan|apply`.
3. **apply** выполняется только если `action=apply` и после approval Environment.

Шаги внутри job:

```text
terraform init -backend-config=../../backend/<env>.hcl
terraform plan  -var-file=terraform.tfvars -out=tfplan
terraform apply -input=false tfplan   # только после approval
```

## CI/CD: GitLab CI (опционально)

Файл: `Task2Advanced/.gitlab-ci.yml`.

Подключение из корня:

```yaml
include:
  - local: Task2Advanced/.gitlab-ci.yml
```

CI Variables (masked): `YC_TOKEN`, `YC_CLOUD_ID`, `YC_FOLDER_ID`,
`TF_STATE_ACCESS_KEY`, `TF_STATE_SECRET_KEY`.

Jobs `apply:*` помечены `when: manual` — apply только вручную.

## Безопасность (что смотрит ревьюер)

- нет токенов/ключей в `.tf` / `.hcl` / workflow;
- state в удалённом bucket, разные key на окружение;
- apply отделён от plan и требует approval;
- чувствительные переменные (`ssh_public_key`) помечены `sensitive = true`;
- модуль VM остаётся без provider/creds (из Task1).

## Чеклист перед демо

1. Bucket `future20-terraform-state` создан.
2. Backend endpoint совпадает с вашим хранилищем (YC / MinIO / AWS).
3. В `terraform.tfvars` подставлены реальные `subnet_id` и SSH-ключ.
4. Workflow скопирован в `.github/workflows/` корня репозитория.
5. Environments с reviewers настроены.
