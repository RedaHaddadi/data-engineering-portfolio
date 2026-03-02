use role customer_platform_${env}_admin;
use database customer_platform_${env};

create table if not exists staging_ext.speaker_event (
    brand_code varchar(50) not null comment '{"PK":"true"}'
    , event_type varchar(50) not null comment '{"PK":"true"}'
    , end_time varchar(50)
    , host_name varchar(600)
    , last_updated timestamp_ntz(9)
    , location_address varchar(100)
    , location_city varchar(50)
    , location_name varchar(200)
    , location_state varchar(50)
    , location_zip varchar(50)
    , max_participants varchar(10)
    , meeting_code varchar(50) not null comment '{"PK":"true"}'
    , meeting_date timestamp_ntz(9)
    , meeting_status varchar(50)
    , meeting_topic varchar(1000)
    , speaker varchar(1000)
    , start_time varchar(50)
    , time_zone varchar(50)
    , event_title varchar(4000)
    , speaker_credential varchar(256)
    , custom3 varchar(200)
    , custom4 varchar(200)
    , custom5 varchar(200)
    , active_flag number(1, 0)
    , country_code varchar(3)
    , insert_ts timestamp_ntz(9) default current_timestamp()::timestamp_ntz comment 'TECH FIELD'
    , file_name varchar(255)
    , file_ts timestamp_ntz(9)
)
comment = '{"generate_view": "false"}'
;
