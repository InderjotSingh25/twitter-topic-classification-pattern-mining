-- ============================================================
-- 02_create_tables.sql  |  Staging table + star schema
-- NOTE: PRIMARY KEY / FOREIGN KEY are documentation in Snowflake
-- (declared, but not enforced); the ETL keeps them consistent.
-- ============================================================
USE WAREHOUSE TWITTER_WH;
USE DATABASE TWITTER_DW;

-- ---------- STAGING: raw copy of the CSV (351 rows) ----------
CREATE OR REPLACE TABLE STAGING.STG_TWEETS_RAW (
  user_id          VARCHAR,
  followers_count  INTEGER,
  friends_count    INTEGER,
  twitt            VARCHAR,
  topic            VARCHAR,
  id               INTEGER,
  retwit           VARCHAR,
  retwit_count     INTEGER
);

-- ---------- DIMENSION TABLES ----------
CREATE OR REPLACE TABLE DW.DIM_TOPIC (
  topic_key          INTEGER PRIMARY KEY,
  topic_name         VARCHAR NOT NULL,
  topic_description  VARCHAR
);

CREATE OR REPLACE TABLE DW.DIM_AUDIENCE_TIER (
  audience_tier_key  INTEGER PRIMARY KEY,
  tier_name          VARCHAR NOT NULL,
  min_followers      INTEGER NOT NULL,
  max_followers      INTEGER NOT NULL
);

CREATE OR REPLACE TABLE DW.DIM_TWEET_TYPE (
  tweet_type_key     INTEGER PRIMARY KEY,
  tweet_type         VARCHAR NOT NULL
);

CREATE OR REPLACE TABLE DW.DIM_LENGTH_BAND (
  length_band_key    INTEGER PRIMARY KEY,
  band_name          VARCHAR NOT NULL,
  min_chars          INTEGER NOT NULL,
  max_chars          INTEGER NOT NULL
);

-- ---------- FACT TABLE (grain: one cleaned tweet) ----------
CREATE OR REPLACE TABLE DW.FACT_TWEET (
  tweet_key          INTEGER PRIMARY KEY,
  source_tweet_id    INTEGER,
  user_id            VARCHAR,
  topic_key          INTEGER NOT NULL,
  audience_tier_key  INTEGER NOT NULL,
  tweet_type_key     INTEGER NOT NULL,
  length_band_key    INTEGER NOT NULL,
  followers_count    INTEGER,
  friends_count      INTEGER,
  retweet_count      INTEGER,
  tweet_length       INTEGER,
  tweet_text         VARCHAR,
  FOREIGN KEY (topic_key)         REFERENCES DW.DIM_TOPIC(topic_key),
  FOREIGN KEY (audience_tier_key) REFERENCES DW.DIM_AUDIENCE_TIER(audience_tier_key),
  FOREIGN KEY (tweet_type_key)    REFERENCES DW.DIM_TWEET_TYPE(tweet_type_key),
  FOREIGN KEY (length_band_key)   REFERENCES DW.DIM_LENGTH_BAND(length_band_key)
);

SHOW TABLES IN SCHEMA STAGING;
SHOW TABLES IN SCHEMA DW;
