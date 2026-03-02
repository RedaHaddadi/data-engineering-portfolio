# Snowflake → SFMC Direct Integration via IICS

## Problem

Marketing email event data (opens, sends, clicks) needed to flow from a Snowflake data warehouse to Salesforce Marketing Cloud (SFMC) Data Extensions. The existing path relied on Segment connectors which were being deprecated. A direct integration via Informatica (IICS) was needed.

## Solution

- **Verified stored procedures** and Data Extension schemas in Snowflake to ensure correct source/target mapping before building anything in Informatica.
- **Created IICS Mapping Tasks** for each email event type (`Email_Open`, `Email_Sent`, `Email_Link_Click`) × each country (ISO3 codes), mapping Snowflake RSV tables to SFMC Data Extensions following the naming convention `{ISO3}_{EventType}`.
- **Orchestrated via Taskflows** grouping all mapping tasks with dependency management.
- **Post-processing stored procedure** (`post_rsv_engagement`) handles control table updates and snapshot cleanup after each successful load.

## Architecture

```
Snowflake (RSV tables)
    │
    ├── rsv_engagement.email_open
    ├── rsv_engagement.email_sent
    └── rsv_engagement.email_link_click
    │
    ▼
IICS Mapping Tasks (per country × event type)
    │
    ▼
SFMC Data Extensions
    │
    ├── USA_Email_Open
    ├── USA_Email_Sent
    ├── DEU_Email_Link_Click
    └── ...
    │
    ▼
Snowflake post-processing (SP)
    │
    ├── Update tech.etl_control → status='success'
    └── Delete old snapshots (keep only latest insert_ts)
```

## Key Files

| File | Description |
|------|-------------|
| `procedures/post_rsv_load.sql` | Post-load SP: control table update + snapshot cleanup |
| `validation/check_naming_conventions.py` | Validates mapping task ↔ Data Extension naming alignment |
| `docs/taskflow_structure.yaml` | Taskflow orchestration definition |

## Tech Stack

Snowflake (stored procedures, JavaScript UDFs), Informatica IICS (Mapping Tasks, Taskflows), Salesforce Marketing Cloud
