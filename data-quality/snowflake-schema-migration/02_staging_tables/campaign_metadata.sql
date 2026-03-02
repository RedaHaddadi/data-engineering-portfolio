use role customer_platform_${env}_admin;
use database customer_platform_${env};

create table if not exists staging_ext.campaign_metadata (
    brand_code varchar(10)
    , campaign_code varchar(100)
    , campaign_name varchar(100)
    , child_offer_code varchar(100) not null comment '{"PK":"true"}'
    , initiative_code varchar(100)
    , initiative_name varchar(100)
    , key_code varchar(100) not null comment '{"PK":"true"}'
    , exposure_code varchar(100)
    , exposure_name varchar(250)
    , program_code varchar(100)
    , program_name varchar(100)
    , wave_code varchar(100)
    , wave_name varchar(250)
    , custom1 varchar(200)
    , custom2 varchar(200)
    , custom3 varchar(200)
    , custom4 varchar(200)
    , custom5 varchar(200)
    , active_flag number(1, 0)
    , country_code varchar(3)
    , opt_level varchar(50)
    , opt_display_name varchar(100)
    , insert_ts timestamp_ntz(9) default current_timestamp()::timestamp_ntz comment 'TECH FIELD'
    , file_name varchar(255)
    , file_ts timestamp_ntz(9)
)
comment = '{"generate_view": "false"}'
;
