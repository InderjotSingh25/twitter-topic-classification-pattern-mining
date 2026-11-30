-- ============================================================
-- 04_etl_load_dw.sql  |  Clean the data and load the star schema
-- Cleaning rule (same as the Python pipeline):
--   1) drop rows with a missing user_id   (351 -> 350)
--   2) drop duplicate tweet texts          (350 -> 300)
-- ============================================================
USE WAREHOUSE TWITTER_WH;
USE DATABASE TWITTER_DW;

-- Re-runnable: empty the star schema (fact first, then dimensions)
DELETE FROM DW.FACT_TWEET;
DELETE FROM DW.DIM_TOPIC;
DELETE FROM DW.DIM_AUDIENCE_TIER;
DELETE FROM DW.DIM_TWEET_TYPE;
DELETE FROM DW.DIM_LENGTH_BAND;

-- Cleaned tweets (keeps the first occurrence of each text)
CREATE OR REPLACE VIEW STAGING.VW_TWEETS_CLEAN AS
SELECT *
FROM STAGING.STG_TWEETS_RAW
WHERE user_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (PARTITION BY twitt ORDER BY id) = 1;

-- ---------- Dimensions ----------
INSERT INTO DW.DIM_TOPIC VALUES
  (1, 'flood',     'Floods, relief work and damage'),
  (2, 'health',    'Health care, disease and mental health'),
  (3, 'politics',  'Politicians, government and elections'),
  (4, 'sports',    'Sports events, teams and athletes'),
  (5, 'terrorism', 'Terror attacks, remembrance and security');

INSERT INTO DW.DIM_AUDIENCE_TIER VALUES
  (1, 'Micro',      0,     499),
  (2, 'Small',    500,    4999),
  (3, 'Medium',  5000,   49999),
  (4, 'Large',  50000,  999999999);

INSERT INTO DW.DIM_TWEET_TYPE VALUES
  (1, 'Original'),
  (2, 'Retweet');

INSERT INTO DW.DIM_LENGTH_BAND VALUES
  (1, 'Short',       0,   99),
  (2, 'Medium',    100,  139),
  (3, 'Long',      140,  199),
  (4, 'Very long', 200, 9999);

-- ---------- Fact table ----------
INSERT INTO DW.FACT_TWEET
SELECT
  ROW_NUMBER() OVER (ORDER BY c.id)                AS tweet_key,
  c.id                                             AS source_tweet_id,
  c.user_id,
  t.topic_key,
  a.audience_tier_key,
  ty.tweet_type_key,
  lb.length_band_key,
  c.followers_count,
  c.friends_count,
  c.retwit_count                                   AS retweet_count,
  LENGTH(c.twitt)                                  AS tweet_length,
  c.twitt                                          AS tweet_text
FROM STAGING.VW_TWEETS_CLEAN c
JOIN DW.DIM_TOPIC         t  ON t.topic_name = c.topic
JOIN DW.DIM_AUDIENCE_TIER a  ON c.followers_count BETWEEN a.min_followers AND a.max_followers
JOIN DW.DIM_TWEET_TYPE    ty ON ty.tweet_type = CASE WHEN UPPER(c.retwit) = 'TRUE' THEN 'Retweet' ELSE 'Original' END
JOIN DW.DIM_LENGTH_BAND   lb ON LENGTH(c.twitt) BETWEEN lb.min_chars AND lb.max_chars;

-- ---------- Checks ----------
SELECT 'FACT_TWEET' AS table_name, COUNT(*) AS rows_loaded FROM DW.FACT_TWEET;   -- expect 300
SELECT COUNT(*) AS orphan_rows                                                    -- expect 0
FROM DW.FACT_TWEET f
LEFT JOIN DW.DIM_TOPIC t ON t.topic_key = f.topic_key
WHERE t.topic_key IS NULL;
