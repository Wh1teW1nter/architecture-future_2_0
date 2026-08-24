# Bounded contexts «Будущее 2.0»

```mermaid
flowchart TB
  subgraph clinic["Clinic Ops"]
    C1[Patient / Encounter]
    C2[Scheduling]
    C3[Inventory]
  end

  subgraph clinical["Clinical Core — NOT in analytics mart"]
    M1[Medical Record]
    M2[Study / Image]
  end

  subgraph ai["AI Diagnostics"]
    A1[Inference Job]
    A2[Model Version]
  end

  subgraph fin["Fintech / Bank"]
    F1[Customer Account]
    F2[Loan]
    F3[Payment]
  end

  subgraph hq["HQ / Shared"]
    H1[Employee aggregate]
    H2[Management reporting]
    H3[Identity / Access]
  end

  subgraph partners["Future: Pharma / MedDevice"]
    P1[Supply / Contract]
  end

  subgraph platform["Platform — not a business BC"]
    E[Event bus + Schema + DLQ]
    D[Data products + Portal]
  end

  C1 -->|"PatientRegistered, EncounterClosed"| E
  C2 -->|"AppointmentBooked"| E
  C3 -->|"StockLevelChanged"| E
  M2 -->|"StudyOrdered"| A1
  A1 -->|"AIStudyCompleted"| E
  A1 -->|"подсказка врачу"| C1
  F2 -->|"LoanContractCreated"| E
  F3 -->|"PaymentPosted"| E
  H2 -->|"читает certified KPI"| D
  E --> D
  P1 -.->|"позже"| E

  clinical -.->|"PHI не публикуется в D/Portal"| D
```

## Контексты и ответственность

| Bounded context | Команда / подразделение | Что внутри | Отношение к витрине |
|-----------------|-------------------------|------------|---------------------|
| Clinic Ops | Клиники | Пациент как клиент клиники, визиты, расписание, поток | Да: агрегаты потока, без диагнозов |
| Clinical Core | Клиники | Карта, история, исследования, снимки | Нет |
| AI Diagnostics | ИИ-компания | Инференс, версии моделей, аудит | В витрину — только мета (модель, статус, latency), не заключение по пациенту |
| Fintech / Bank | Банк | Счета, кредиты, платежи | Да: финансовые срезы |
| HQ / Shared | Головной офис | Кадры (агрегаты), управленка, IAM | Да: KPI, инвентарь, персонал без лишнего PII |
| Partner (будущее) | Фарма / медтехника | Поставки, контракты, телеметрия оборудования | Да, когда появятся |
| Platform | Платформенная команда | Шина, схемы, mesh, портал | Инфраструктура, не домен |

## Связи между доменами

- **Published language:** события в Schema Registry, а не таблицы DWH и не канонические SOAP Camel.
- **ACL:** Camel и SQL Server 2008 — переводчики легаси, не ядро.
- **Shared Kernel минимум:** идентификаторы `patient_id` / `customer_id` / `clinic_id` в IAM; маппинг clinic patient ↔ bank customer — отдельный сервис идентичности, не «join в DWH».
