use role customer_platform_${env}_admin;
use database customer_platform_${env};

-- Hybrid Table: row-level locking for high-concurrency ETL workloads.
-- Many parallel workers can update job status concurrently without
-- hitting the standard table limit of 20 waiters per lock.
-- Using IF NOT EXISTS to preserve data across re-runs.
create hybrid table if not exists tech.etl_control_ext (
    id varchar default uuid_string()
    , config_id varchar not null primary key
    , status varchar not null -- running|succeed|failed|skipped
    , last_execution_start timestamp_ntz(9) not null
    , last_execution_end timestamp_ntz(9)
    , target_system varchar
    , rows_successful int
    , error_code int
    , error_message varchar
    , metadata varchar
    , created_at timestamp_ntz(9)
    , updated_at timestamp_ntz(9)
    , index idx_status (status)
    , index idx_last_execution_start (last_execution_start)
)
;
