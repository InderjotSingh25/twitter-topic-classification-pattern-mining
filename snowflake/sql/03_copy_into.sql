-- ============================================================
-- 03_copy_into.sql  |  Load the CSV into the staging table
-- Before running: upload data/twitter_raw_351.csv to the stage
--   Snowsight: Data > Databases > TWITTER_DW > STAGING > Stages
--              > TWEET_STAGE > "+ Files" > choose the CSV
-- (No upload possible? Use 03b_load_raw_inserts.sql instead.)
-- ============================================================
USE WAREHOUSE TWITTER_WH;
USE DATABASE TWITTER_DW;

LIST @STAGING.TWEET_STAGE;      -- the CSV must appear here

TRUNCATE TABLE STAGING.STG_TWEETS_RAW;
COPY INTO STAGING.STG_TWEETS_RAW
  FROM @STAGING.TWEET_STAGE/twitter_raw_351.csv
  FILE_FORMAT = (FORMAT_NAME = 'STAGING.CSV_FORMAT')
  ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*) AS raw_rows FROM STAGING.STG_TWEETS_RAW;   -- expect 351
