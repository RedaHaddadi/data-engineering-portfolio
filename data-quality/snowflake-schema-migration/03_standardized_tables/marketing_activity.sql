use role customer_platform_${env}_admin;
use database customer_platform_${env};

create table if not exists standardized_ext.marketing_activity (
    brand_code varchar(20)
    , campaign_code varchar(64)
    , channel_code varchar(5)
    , email_address varchar(255)
    , fulfillment_id varchar(20)
    , individual_id varchar(20)
    , initiative_code varchar(64)
    , key_code varchar(5)
    , exposure_code varchar(64)
    , program_code varchar(64)
    , wave_code varchar(64)
    , active_flag number(1, 0)
    , approved_date timestamp_ntz(9)
    , data_src varchar(100)  -- TECH FIELD
    , insert_ts timestamp_ntz(9) default sysdate() -- TECH FIELD
)
;
