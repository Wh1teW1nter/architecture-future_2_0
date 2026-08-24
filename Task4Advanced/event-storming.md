# Event Storming — ключевой поток (пилот + критичные домены)

Оранжевый — доменное событие, синий — команда, жёлтый — агрегат, розовый — политика, зелёный — read-model / витрина.

```mermaid
flowchart LR
  subgraph commands["Команды"]
    cmd1["RegisterPatient"]
    cmd2["OpenEncounter"]
    cmd3["OrderStudy"]
    cmd4["RunInference"]
    cmd5["CreateLoan"]
    cmd6["PostPayment"]
    cmd7["CloseEncounter"]
  end

  subgraph events["События"]
    e1["PatientRegistered"]
    e2["EncounterOpened"]
    e3["StudyOrdered"]
    e4["AIStudyCompleted"]
    e5["LoanContractCreated"]
    e6["PaymentPosted"]
    e7["EncounterClosed"]
    e8["ClinicLoadUpdated"]
  end

  cmd1 --> e1 --> cmd2 --> e2
  e2 --> cmd3 --> e3 --> cmd4 --> e4
  e4 --> cmd7
  e2 --> cmd5 --> e5
  e5 --> cmd6 --> e6
  cmd7 --> e7 --> e8
```

```mermaid
flowchart TB
  subgraph sources["Источники"]
    ClinicOps
    ClinicalCore
    AI
    Fintech
    HQ
  end

  subgraph bus["Event platform"]
    topics["топики clinic.*, ai.*, fintech.*, hq.*"]
    dlq["DLQ + replay"]
    schema["Schema Registry"]
  end

  subgraph subs["Подписчики"]
    Portal["Self-service / semantic"]
    DP["Data products: patient-flow, finance-kpis, hq-ops"]
    Notify["Клинический UI — статус ИИ"]
    Risk["Финтех риск / скоринг без PHI"]
    CamelACL["Camel/DWH ACL — только миграция"]
  end

  ClinicOps -->|"PatientRegistered, Encounter*, ClinicLoadUpdated"| topics
  ClinicalCore -->|"StudyOrdered (не тело снимка в витрину)"| topics
  AI -->|"AIStudyCompleted"| topics
  Fintech -->|"LoanContractCreated, PaymentPosted"| topics
  HQ -->|"OrgUnitChanged"| topics
  topics --> schema
  topics --> dlq
  topics --> DP --> Portal
  topics --> Notify
  topics --> Risk
  topics --> CamelACL
```

## Политики (примеры)

| После события | Политика |
|---------------|----------|
| `EncounterOpened` | Можно заказать исследование; ИИ не стартует без `StudyOrdered` |
| `AIStudyCompleted` | Врач видит статус; **заключение не пишется** в data product |
| `EncounterClosed` | Пересчёт загрузки клиники; витрина `patient-flow` near-real-time |
| `LoanContractCreated` | Скоринг/резервы в банке; KPI в `dp-finance-kpis` |
| Poison message | В DLQ; реплей после фикса контракта; алерт владельцу топика |

Пилот этапа 1: **пациентский поток** (`PatientRegistered` → `Encounter*` → `ClinicLoadUpdated`) и/или **финрасчёты** (`Loan*` / `PaymentPosted`).
