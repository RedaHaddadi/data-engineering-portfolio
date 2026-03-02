use role customer_platform_${env}_admin;
use database customer_platform_${env};

-- Post-load stored procedure (JavaScript, runs as caller):
-- 1. Count rows in the latest snapshot of the target RSV table
-- 2. Update the ETL control table with status='success' and row count
-- 3. Delete old snapshot rows, keeping only the latest batch (by insert_ts)
--
-- Usage:
--   call tech.post_rsv_load('email_open_usa', 'email_open_usa');
--   call tech.post_rsv_load('email_sent_deu', 'rsv_engagement.email_sent_deu');

create or replace procedure tech.post_rsv_load(P_CONFIG_ID varchar, P_TABLE varchar)
returns string
language javascript
execute as caller
as
$$
  var TGT_TBL = (P_TABLE.indexOf('.') > -1) ? P_TABLE : ('rsv_engagement.' + P_TABLE);

  // Count rows in latest snapshot
  var cntRs = snowflake.execute({
    sqlText: `select count(*)
              from ${TGT_TBL}
              where insert_ts = (select max(insert_ts) from ${TGT_TBL})`
  });
  cntRs.next();
  var ROW_CNT = cntRs.getColumnValue(1);

  // Mark success in control table
  snowflake.execute({
    sqlText: `update tech.etl_control
              set status = 'success',
                  last_execution_end = current_timestamp(),
                  updated_at = current_timestamp(),
                  rows_successful = ?,
                  target_system = 'SFMC'
              where config_id = ?`,
    binds: [ROW_CNT, P_CONFIG_ID]
  });

  // Keep only latest snapshot — older rows are no longer needed
  snowflake.execute({
    sqlText: `delete from ${TGT_TBL}
              where insert_ts < (select max(insert_ts) from ${TGT_TBL})`
  });

  return 'OK';
$$
;
