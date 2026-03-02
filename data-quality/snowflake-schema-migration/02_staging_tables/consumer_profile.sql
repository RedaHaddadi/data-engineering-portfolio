use role customer_platform_${env}_admin;
use database customer_platform_${env};

create table if not exists staging_ext.consumer_profile (
    address_line_1 varchar(100)
    , address_line_2 varchar(100)
    , address_line_3 varchar(100)
    , area_zip_code varchar(256)
    , city varchar(30)
    , email_valid_flag number(1, 0)
    , customer_type varchar(20)
    , date_of_birth timestamp_ntz(9)
    , email_address varchar(254)
    , first_name varchar(50)
    , name_valid_flag number(1, 0)
    , gender varchar(20)
    , household_id varchar(10)
    , individual_id varchar(20) not null comment '{"PK":"true"}'
    , last_name varchar(50)
    , middle_name varchar(50)
    , mobile varchar(20)
    , mobile_valid_flag number(1, 0)
    , phone_number varchar(20)
    , phone_valid_flag number(1, 0)
    , salutation varchar(50)
    , state varchar(2)
    , suffix varchar(50)
    , zip_code varchar(7)
    , zip_ext varchar(4)
    , custom1 varchar(200)
    , custom2 varchar(200)
    , custom3 varchar(200)
    , active_flag number(1, 0)
    , country_code varchar(3)
    , file_name varchar(255)
    , file_ts timestamp_ntz(9)
    , insert_ts timestamp_ntz(9) default current_timestamp()::timestamp_ntz comment 'TECH FIELD'
)
comment = '{"generate_view": "false"}'
;
