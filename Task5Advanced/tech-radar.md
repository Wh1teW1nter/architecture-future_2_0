# Расширенный технический радар «Будущее 2.0»

Статусы: **Adopt** — внедряем как стандарт; **Trial** — пилот на 1–2 доменах; **Assess** — изучаем; **Hold** — не развиваем / выводим.

## Паттерны и практики

| Элемент | Кольцо | Комментарий |
|---------|--------|-------------|
| Domain-Driven Design / bounded contexts | Adopt | Основа независимости клиник, банка, ИИ |
| Event-Driven Architecture | Adopt | Целевое состояние к году 3 |
| Data Mesh / data products | Adopt | Витрина без логики в DWH |
| Self-service BI + semantic layer | Adopt | Замена кастомного BI «поверх DWH» |
| Anti-Corruption Layer (Camel/DWH) | Adopt | Только на миграции |
| Transactional outbox + идемпотентность | Adopt | Сверки финтеха |
| CQRS для витрин | Trial | Read-модели patient-flow / finance-kpis |
| Data contracts (schema registry) | Adopt | Новые домены и фарма |
| Synchronous REST на критическом пути между доменами | Hold | Снимаем к этапу 3 |
| Enterprise service bus как хаб | Hold | Camel → мост |
| «Вся логика в DWH» | Hold | Прямой запрет новой логики |
| Shared canonical DB для всех юрлиц | Hold | Нарушает лицензии и PHI |

## Платформа данных и аналитика

| Элемент | Кольцо | Комментарий |
|---------|--------|-------------|
| Apache Kafka (Managed) | Adopt | События, DLQ |
| Schema Registry | Adopt | Контракты |
| Lakehouse (Iceberg + object storage) | Adopt | Data products |
| Stream processing (Flink / Spark Structured Streaming) | Trial | Потоковые витрины этапа 2 |
| dbt для batch-сверки | Trial | Согласование с банком |
| OpenMetadata / DataHub | Trial | Каталог, владелец, SLO |
| Power BI как тонкий клиент семантики | Trial | Без кастомизаций в DWH |
| Self-service portal (свой UI) | Trial → Adopt | Цель «через год» |
| SQL Server 2008 как аналитическое ядро | Hold | Мост, затем вывод |
| Кастомные отчёты только в T-SQL DWH | Hold | |

## Приложения и интеграция

| Элемент | Кольцо | Комментарий |
|---------|--------|-------------|
| Clinical UI (web) | Adopt | Замена PowerBuilder |
| PowerBuilder | Hold | Поэтапный вывод |
| Python AI services | Adopt | Домен ИИ |
| Go / Java fintech | Adopt | Банковский контур |
| Apache Camel | Hold | ACL, не новые маршруты «ядра» |
| Debezium CDC с DWH | Trial | Этап 1–2, питание событий из легаси |
| gRPC внутри домена | Assess | Низкая латентность ИИ↔клиника внутри BC |
| GraphQL BFF портала | Assess | Конструктор отчётов |

## Облако, безопасность, поставка

| Элемент | Кольцо | Комментарий |
|---------|--------|-------------|
| Облачные среды по доменам | Adopt | Масштаб и изоляция |
| IaC Terraform-модули | Adopt | Task1/2, repeatable envs |
| Remote state S3/Object Storage | Adopt | Не локальный state |
| CI/CD с manual apply | Adopt | Prod approval |
| KMS, IAM, ABAC | Adopt | Медицина + банк |
| Geo HA / multi-AZ | Trial | Критичные системы |
| Observability (метрики, трейсы, аудит) | Adopt | SLO шины и портала |
| On-prem SQL как единственный DR | Hold | |

```mermaid
quadrantChart
    title Радар — упрощённый вид приоритетов
    x-axis Hold --> Adopt
    y-axis Assess --> Trial
    quadrant-1 Масштабировать
    quadrant-2 Пилотировать
    quadrant-3 Изучать
    quadrant-4 Выводить
    Kafka: [0.85, 0.80]
    Data Mesh: [0.82, 0.75]
    Self-service portal: [0.70, 0.72]
    Flink streams: [0.55, 0.68]
    Camel ESB: [0.15, 0.25]
    SQL Server 2008: [0.10, 0.20]
    PowerBuilder: [0.12, 0.22]
    CDC Debezium: [0.48, 0.65]
```
