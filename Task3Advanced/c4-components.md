# C4: уровень компонентов (платформа данных и портал)

Фокус — витрина самообслуживания и отказ от «всей логики в DWH».

```mermaid
C4Component
title Компоненты — Data Platform & Self-service Portal

Container_Boundary(portal, "Self-service Portal") {
    Component(ui, "Report Builder UI", "SPA", "Конструктор отчётов, каталог витрин")
    Component(api, "Portal API", "BFF", "Срезы, шаринг, избранное")
    Component(authz, "Policy PEP", "OPA/Cedar", "RBAC/ABAC, маскирование")
    Component(sem, "Semantic layer", "metrics store", "Единые KPI HQ / клиники / финтех")
}

Container_Boundary(mesh, "Data products") {
    Component(dp_clinic, "dp-patient-flow", "Iceberg/Delta", "Поток пациентов, загрузка клиник — без карт и исследований")
    Component(dp_fin, "dp-finance-kpis", "Iceberg/Delta", "Счета, кредиты, P&L агрегаты")
    Component(dp_ops, "dp-hq-ops", "Iceberg/Delta", "Персонал (агрегаты), инвентарь, управленка")
    Component(cat, "Data Catalog", "OpenMetadata/DataHub", "Владелец, SLO, схема, классификация")
}

Container_Boundary(ingest, "Ingest & contracts") {
    Component(kafka, "Event bus", "Kafka", "топики по bounded context")
    Component(reg, "Schema Registry", "Avro/JSON Schema", "совместимость, версионирование")
    Component(dlq, "DLQ + replay", "Kafka + ops UI", "ядовитые сообщения, повтор")
    Component(cdc, "CDC adapters", "Debezium", "легаси DWH → события на переходный период")
    Component(acl, "ACL Camel/DWH", "адаптеры", "антикоррупционный слой")
}

Container_Boundary(gov, "Governance & security") {
    Component(classif, "Classifier", "tags PII/FIN/PHI", "PHI запрещён в mesh/portal")
    Component(lineage, "Lineage", "OpenLineage", "от события до отчёта")
    Component(audit, "Audit log", "WORM store", "доступ к витрине и финтеху")
}

Rel(ui, api, "HTTPS")
Rel(api, authz, "проверка политики")
Rel(api, sem, "метрики")
Rel(sem, dp_clinic, "чтение")
Rel(sem, dp_fin, "чтение")
Rel(sem, dp_ops, "чтение")
Rel(kafka, dp_clinic, "stream jobs")
Rel(kafka, dp_fin, "stream jobs")
Rel(cdc, kafka, "legacy events")
Rel(acl, kafka, "normalized events")
Rel(reg, kafka, "контракт")
Rel(classif, cat, "метки")
Rel(lineage, cat, "граф")
```

## Границы данных для витрины

**В витрине:** клиентские агрегаты без диагнозов, поток пациентов (визит/отделение/статус), загрузка клиник, персонал в агрегированном виде, инвентарь, счета, кредиты, управленческая отчётность, KPI HQ.

**Вне витрины (Clinical Core):** медицинские карты, истории болезни, сырые и интерпретированные результаты исследований, снимки.

## Принцип независимости доменов

Домен владеет своими сервисами, хранилищем операционных данных и **data product**. Платформа даёт шину, схемы, каталог, IAM и портал. Новые направления (фарма, электроника) появляются как новые bounded contexts, а не как новые пакеты ETL в SQL Server.
