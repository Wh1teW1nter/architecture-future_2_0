# C4: целевая архитектура «Будущее 2.0» (горизонт 3 года)

Уровень **Container** — как изменятся ключевые системы при масштабировании продуктов, географии и данных. Медицинские карты, истории болезней и результаты исследований **не входят** в аналитическую витрину; они остаются в клиническом контуре с отдельным контролем доступа.

```mermaid
C4Container
title Контейнерная диаграмма — целевой ландшафт «Будущее 2.0»

Person(clinician, "Врач / оператор клиники", "Работа с приёмом, назначениями, ИИ-подсказками")
Person(analyst, "Бизнес-пользователь / аналитик", "Self-service отчёты в рамках роли")
Person(finuser, "Сотрудник финтеха", "Кредиты, счета, платежи")
Person(partner, "Партнёр (фарма / медтехника)", "События и контракты интеграции")

System_Boundary(clinic, "Домен Clinic / Patient Ops") {
    Container(ehr, "Clinical Core", "Go / Java, PostgreSQL", "Карты, исследования, инвентарь клиники. Не отдаёт PHI в витрину")
    Container(clinic_ui, "Клинический UI", "Web (замена PowerBuilder)", "Рабочее место врача")
    Container(acl_clinic, "Anti-Corruption Layer", "Go", "Перевод легаси DWH/Camel → доменные события")
}

System_Boundary(ai, "Домен AI Diagnostics") {
    Container(ai_api, "AI Inference API", "Python", "Диагностика по снимкам и исследованиям")
    Container(ai_jobs, "Model Pipeline", "Python, object storage", "Обучение, версии моделей, аудит инференса")
}

System_Boundary(fintech, "Домен Fintech / Bank") {
    Container(core_bank, "Banking Core", "Java / Go", "Счета, кредиты, платежи, лицензионный контур")
    Container(fin_api, "Fintech API", "Go", "Продуктовые сервисы для клиник и клиентов")
}

System_Boundary(platform, "Платформа данных и событий") {
    Container(bus, "Event Platform", "Kafka / Yandex Managed Kafka", "Доменные события, DLQ, схемы")
    Container(schema, "Schema Registry", "Apicurio / Confluent", "Контракты событий, совместимость")
    Container(mesh, "Data Product layer", "Lakehouse + catalog", "Продукты данных по доменам, без PHI")
    Container(portal, "Self-service Portal", "Web + semantic layer", "Витрина: срезы, конструктор отчётов, RBAC")
    Container(bi, "BI / Semantic", "Power BI / Cube", "Единые KPI, без кастомизаций поверх DWH")
}

System_Boundary(hq, "Домен HQ / Shared") {
    Container(idm, "IAM / ABAC", "Keycloak + policy", "Роли, атрибуты, аудит доступа")
    Container(obs, "Observability", "Logs/Metrics/Traces", "SLO платформы и доменов")
}

System_Ext(legacy_dwh, "Legacy DWH SQL Server 2008", "Мост совместимости на миграции")
System_Ext(legacy_camel, "Legacy ESB Camel", "Мост точечных интеграций")
System_Ext(legacy_pb, "PowerBuilder UI", "Поэтапный вывод")

Rel(clinician, clinic_ui, "UI")
Rel(clinic_ui, ehr, "API")
Rel(ehr, ai_api, "Исследования / снимки (синхронно + события)")
Rel(ai_api, bus, "AIStudyCompleted")
Rel(ehr, bus, "PatientRegistered, EncounterClosed")
Rel(fin_api, bus, "LoanContractCreated, PaymentPosted")
Rel(core_bank, fin_api, "внутри контура")
Rel(partner, bus, "события поставок / контрактов")
Rel(bus, mesh, "стриминг в data products")
Rel(mesh, portal, "одобренные витрины")
Rel(portal, analyst, "отчёты")
Rel(portal, bi, "семантика KPI")
Rel(idm, portal, "авторизация")
Rel(idm, ehr, "авторизация")
Rel(legacy_dwh, acl_clinic, "чтение/запись на переходный период")
Rel(legacy_camel, acl_clinic, "адаптер")
Rel(acl_clinic, bus, "нормализованные события")
```

## Как меняются ключевые системы

| Сейчас | Через 3 года |
|--------|----------------|
| PowerBuilder ↔ DWH (карты, снимки) | Клинический UI ↔ Clinical Core. DWH — только мост |
| Power BI с кастомизациями поверх DWH | Self-service portal + семантический слой на data products |
| Вся логика и сотни ТБ трансформаций в SQL Server 2008 | Доменная логика в сервисах; аналитика — потоковые витрины |
| ESB Camel — хаб всех интеграций | Event platform; Camel — ACL/мост |
| ИИ и финтех ходят в шину и в DWH | Публикуют/потребляют события; PHI не попадает в витрину |
| Один монолитный DWH на все направления | Отдельные облачные среды доменов + общие KPI в mesh |

## Масштабирование

- **Продукты:** новый домен (фарма, медтехника) подключается контрактом событий и data product, без новой бизнес-логики в DWH.
- **География:** регион = отдельный deployment Clinical/Fintech + репликация событий; политики хранения — локально.
- **Данные:** CDC/стриминг → near-real-time витрины; batch остаётся для тяжёлой отчётности и сверки.

Легаси допускается в отдельных доменах на этапе «год 1», но не на критическом пути к году 3.
