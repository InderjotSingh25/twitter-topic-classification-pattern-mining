-- ============================================================
-- 01_setup.sql  |  Snowflake environment
-- Project: Twitter Topic Classification & Pattern Mining
-- Run this first, in a Snowsight SQL worksheet.
-- ============================================================
USE ROLE SYSADMIN;

-- Virtual warehouse = the compute that runs every query
CREATE WAREHOUSE IF NOT EXISTS TWITTER_WH
  WITH WAREHOUSE_SIZE = 'XSMALL'
       AUTO_SUSPEND   = 60          -- stop after 60 s idle to save credits
       AUTO_RESUME    = TRUE
       INITIALLY_SUSPENDED = TRUE;
USE WAREHOUSE TWITTER_WH;

-- Database and two schemas: STAGING (raw) and DW (star schema)
CREATE DATABASE IF NOT EXISTS TWITTER_DW;
USE DATABASE TWITTER_DW;
CREATE SCHEMA IF NOT EXISTS STAGING;
CREATE SCHEMA IF NOT EXISTS DW;

-- How Snowflake should read the CSV file
CREATE OR REPLACE FILE FORMAT STAGING.CSV_FORMAT
  TYPE = 'CSV'
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('')
  EMPTY_FIELD_AS_NULL = TRUE
  ENCODING = 'UTF8';

-- Internal stage = a folder inside Snowflake where the CSV is uploaded
CREATE OR REPLACE STAGE STAGING.TWEET_STAGE
  FILE_FORMAT = STAGING.CSV_FORMAT
  DIRECTORY   = (ENABLE = TRUE)
  ENCRYPTION  = (TYPE = 'SNOWFLAKE_SSE');

-- Show what was created (take a screenshot of these results)
SHOW WAREHOUSES LIKE 'TWITTER_WH';
SHOW DATABASES  LIKE 'TWITTER_DW';
SHOW SCHEMAS IN DATABASE TWITTER_DW;
