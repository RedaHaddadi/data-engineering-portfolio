use role customer_platform_${env}_admin;
use database customer_platform_${env};

create table if not exists staging_ext.marketing_activity (
    brand_code varchar(20)
    , campaign_code varchar(64)
    , channel_code varchar(5)
    , email_address varchar(255)
    , fulfillment_id varchar comment '{"PK":"true"}'
    , individual_id varchar comment '{"PK":"true"}'
    , initiative_code varchar(64)
    , key_code varchar(5)
    , exposure_code varchar(64)
    , program_code varchar(64)
    , wave_code varchar(64)
    , country_code varchar(3)
    , active_flag number(1, 0)
    , approved_date timestamp_ntz(9)
    , insert_ts timestamp_ntz(9) default current_timestamp()::timestamp_ntz comment 'TECH FIELD'
    , file_name varchar(255)
    , file_ts timestamp_ntz(9)
)
comment = '{"generate_view": "false"}'
;
