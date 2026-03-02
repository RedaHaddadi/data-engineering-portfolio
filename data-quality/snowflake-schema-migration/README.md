# Snowflake Schema Migration — New Data Source Onboarding

## Problem

A new external data source needed to be integrated into an existing Snowflake Customer Data Platform. This required creating the full schema infrastructure: staging tables (PSA), standardized tables (RSV), an ETL control table, and role-based access grants — all parameterized by environment.

## Solution

- Created **2 new schemas** (`staging_ext` and `standardized_ext`) via an existing stored procedure.
- Built a **hybrid control table** for high-concurrency ETL job tracking (row-level locking instead of Snowflake's default table-level locking).
- Defined **14 staging tables** (raw ingestion layer) and **12 standardized tables** (cleansed/transformed layer) with consistent conventions: tech fields, PK annotations, and `IF NOT EXISTS` for idempotency.
- Configured **RBAC grants**: full access for ETL roles, read-only for the external team and lower environments.

## Tech Stack

Snowflake (SQL, Hybrid Tables), RBAC role hierarchy
