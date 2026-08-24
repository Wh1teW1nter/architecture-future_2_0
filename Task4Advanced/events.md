# Каталог доменных событий

Минимальный контракт — поля, достаточные потребителю **без** PHI. Формат: JSON / Avro, совместимость через Schema Registry. Общие поля всех событий: `event_id`, `event_type`, `occurred_at`, `producer`, `schema_version`, `correlation_id`.

| Событие | Источник | Семантика | Подписчики | Минимальный контракт |
|---------|----------|-----------|------------|----------------------|
| `PatientRegistered` | Clinic Ops | Появился пациент как клиент клиники | patient-flow DP, Identity, (опц.) Fintech KYC | `patient_id`, `clinic_id`, `registered_at` |
| `AppointmentBooked` | Clinic Ops | Запись на слот | patient-flow, расписание UI | `appointment_id`, `clinic_id`, `slot_start`, `specialty` |
| `EncounterOpened` | Clinic Ops | Начат случай обслуживания | AI (готовность заказать study), finance (опц. контекст), DP | `encounter_id`, `patient_id`, `clinic_id`, `opened_at` |
| `StudyOrdered` | Clinical Core | Назначено исследование | AI Diagnostics | `study_id`, `encounter_id`, `modality`; **без** снимка |
| `AIStudyCompleted` | AI Diagnostics | Инференс завершён | Клинический UI, аудит ИИ, DP только мета | `job_id`, `study_id`, `model_version`, `status`, `completed_at` |
| `EncounterClosed` | Clinic Ops | Визит завершён | patient-flow, загрузка клиники, HQ KPI | `encounter_id`, `clinic_id`, `closed_at`, `duration_min` |
| `ClinicLoadUpdated` | Clinic Ops / projection | Пересчитана загрузка | портал, HQ | `clinic_id`, `window`, `encounters_count`, `utilization` |
| `StockLevelChanged` | Clinic Ops | Изменение остатка | hq-ops DP, закупки | `clinic_id`, `sku`, `qty`, `reason` |
| `LoanContractCreated` | Fintech | Создан кредитный договор | finance DP, риск, HQ | `loan_id`, `customer_id`, `amount`, `currency`, `created_at` |
| `PaymentPosted` | Fintech | Проведена оплата | finance DP, сверка, клиника (факт оплаты услуг) | `payment_id`, `account_id`, `amount`, `purpose`, `posted_at` |
| `OrgUnitChanged` | HQ | Изменилась структура клиник/регионов | все DP, IAM | `clinic_id`, `region`, `effective_from` |

## Явно не события витрины

Содержимое `MedicalRecordUpdated`, DICOM, тексты заключений, сырые признаки модели по пациенту — **не** публикуются в топики портала.

## Идемпотентность

Потребители ключ: `event_id` или бизнес-ключ (`loan_id` + `event_type` + `schema_version`). Повторная доставка не должна дублировать KPI.
