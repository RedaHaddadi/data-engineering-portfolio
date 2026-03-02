use role customer_platform_${env}_admin;
use database customer_platform_${env};

create table if not exists staging_ext.response_activity (
    brand_code varchar(50)
    , campaign_code varchar
    , card_number varchar
    , carrier_group_number varchar
    , carrier_code varchar(256)
    , channel_code varchar(64)
    , child_offer_code varchar
    , claim_type varchar(256)
    , custom1 varchar(256)
    , custom2 varchar(256)
    , custom3 varchar(256)
    , custom4 varchar(256)
    , custom5 varchar(256)
    , disposition_code varchar(256)
    , patient_source varchar(50) comment '{"PK":"true"}'
    , email_address varchar
    , event_date timestamp_ntz(9)
    , group_number varchar(256)
    , individual_id varchar(20)
    , initiative_code varchar
    , key_code varchar(100)
    , opt_level varchar comment '{"PK":"true"}'
    , opt_type varchar
    , exposure_code varchar(100)
    , reject_reason varchar(4000)
    , response_id varchar(20) not null
    , source_system_id varchar(30) comment '{"PK":"true"}'
    , total_amount_paid varchar(256)
    , vendor_code varchar(25)
    , vendor_response_id varchar(300)
    , wave_code varchar
    , active_flag number(1, 0)
    , country_code varchar(3)
    , insert_ts timestamp_ntz(9) default current_timestamp()::timestamp_ntz comment 'TECH FIELD'
    , file_name varchar(255)
    , file_ts timestamp_ntz(9)
)
comment = '{"generate_view": "false"}'
;
