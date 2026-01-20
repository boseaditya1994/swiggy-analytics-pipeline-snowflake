-- use sysadmin role
use role accountadmin;

-- create development sandbox databse/schema if does not exist
create database if not exists sandbox;
use database sandbox;
create schema if not exists stage_sch;
create schema if not exists clean_sch;
create schema if not exists consumption_ach;
create schema if not exists common;

use schema stage_sch;

CREATE OR REPLACE FILE FORMAT stage_sch.csv_file_format
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    RECORD_DELIMITER = '\r\n'  -- Forces Windows-style line breaks
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '\042'
    ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE
    NULL_IF = ('NULL', ''); -- Helps if the header and data rows differ
    
create stage csv_stg
    directory = (enable = true)
    comment = 'This is the snowflake internal stage';

create or replace tag
    common.pii_policy_tag
    allowed_values 'PII', 'PRICE', 'SENSITIVE', 'EMAIL'
    comment = 'This is PII policy tag object';

create or replace masking policy
    common.pii_masking_policy as (pii_text string)
    returns string ->
    to_varchar('** PII **');

create or replace masking policy
    common.email_masking_policy as (email_text string)
    returns string ->
    to_varchar('** EMAIL **');

create or replace masking policy
    common.phone_masking_policy as (phone string)
    returns string ->
    to_varchar('** Phone **');

-- loading data and validating the data
-- root location
list @stage_sch.csv_stg/initial;

-- SQL Command to check the data in stage location
SELECT
    $1::TEXT AS locationid,
    $2::TEXT AS city,
    $3::TEXT AS state,
    $4::TEXT AS zipcode,
    $5::TEXT AS activeflag,
    $6::TEXT AS createddate,
    $7::TEXT AS modifieddate
FROM @stage_sch.csv_stg/initial/location
(FILE_FORMAT => 'stage_sch.csv_file_format');