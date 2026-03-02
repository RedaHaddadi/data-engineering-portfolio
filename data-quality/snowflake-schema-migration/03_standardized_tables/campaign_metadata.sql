use role customer_platform_${env}_admin;
use database customer_platform_${env};

create table if not exists standardized_ext.campaign_metadata (
    brand_code varchar(10)
    , campaign_code varchar(100)
    , campaign_name varchar(100)
    , child_offer_code varchar(100)
    , initiative_code varchar(100)
    , initiative_name varchar(100)
    , key_code varchar(100)
    , exposure_code varchar(100)
    , exposure_name varchar(250)
    , program_code varchar(100)
    , program_name varchar(100)
    , wave_code varchar(100)
    , wave_name varchar(250)
    , active_flag number(1, 0)
    , opt_level varchar(50)
    , opt_display_name varchar(100)
    , custom1 varchar(200)
    , data_src varchar(100)  -- TECH FIELD
    , insert_ts timestamp_ntz(9) default sysdate() -- TECH FIELD
)
;
