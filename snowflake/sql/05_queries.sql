-- ============================================================
-- 05_queries.sql  |  Analytical queries on the star schema
-- Run each query separately and screenshot the result.
-- ============================================================
USE WAREHOUSE TWITTER_WH;
USE DATABASE TWITTER_DW;

-- Q1. Rows in every table
SELECT 'STG_TWEETS_RAW' AS table_name, COUNT(*) AS row_count FROM STAGING.STG_TWEETS_RAW
UNION ALL SELECT 'DIM_TOPIC',         COUNT(*) FROM DW.DIM_TOPIC
UNION ALL SELECT 'DIM_AUDIENCE_TIER', COUNT(*) FROM DW.DIM_AUDIENCE_TIER
UNION ALL SELECT 'DIM_TWEET_TYPE',    COUNT(*) FROM DW.DIM_TWEET_TYPE
UNION ALL SELECT 'DIM_LENGTH_BAND',   COUNT(*) FROM DW.DIM_LENGTH_BAND
UNION ALL SELECT 'FACT_TWEET',        COUNT(*) FROM DW.FACT_TWEET;

-- Q2. Cleaning audit: how 351 raw rows became 300
SELECT
  (SELECT COUNT(*) FROM STAGING.STG_TWEETS_RAW)                                   AS raw_rows,
  (SELECT COUNT(*) FROM STAGING.STG_TWEETS_RAW WHERE user_id IS NULL)             AS missing_user_id,
  (SELECT COUNT(*) FROM STAGING.STG_TWEETS_RAW WHERE user_id IS NOT NULL)
    - (SELECT COUNT(*) FROM STAGING.VW_TWEETS_CLEAN)                              AS duplicate_tweets_removed,
  (SELECT COUNT(*) FROM DW.FACT_TWEET)                                            AS clean_rows_in_fact;

-- Q3. Tweets per topic and share of all tweets
SELECT t.topic_name AS topic,
       COUNT(*)     AS tweets,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM DW.FACT_TWEET f
JOIN DW.DIM_TOPIC t ON t.topic_key = f.topic_key
GROUP BY t.topic_name
ORDER BY tweets DESC;

-- Q4. Engagement per topic: retweet share and average retweet count
SELECT t.topic_name AS topic,
       COUNT(*) AS tweets,
       ROUND(100.0 * SUM(CASE WHEN ty.tweet_type = 'Retweet' THEN 1 ELSE 0 END) / COUNT(*), 1) AS retweet_share_pct,
       ROUND(AVG(f.retweet_count), 1) AS avg_retweet_count
FROM DW.FACT_TWEET f
JOIN DW.DIM_TOPIC      t  ON t.topic_key = f.topic_key
JOIN DW.DIM_TWEET_TYPE ty ON ty.tweet_type_key = f.tweet_type_key
GROUP BY t.topic_name
ORDER BY avg_retweet_count DESC;

-- Q5. Engagement by audience size
SELECT a.tier_name AS audience_tier,
       COUNT(*)                         AS tweets,
       ROUND(AVG(f.followers_count), 0) AS avg_followers,
       ROUND(AVG(f.retweet_count), 1)   AS avg_retweet_count,
       MAX(f.retweet_count)             AS max_retweet_count
FROM DW.FACT_TWEET f
JOIN DW.DIM_AUDIENCE_TIER a ON a.audience_tier_key = f.audience_tier_key
GROUP BY a.tier_name, a.audience_tier_key
ORDER BY a.audience_tier_key;

-- Q6. Original tweets vs retweets for each topic
SELECT t.topic_name AS topic,
       SUM(CASE WHEN ty.tweet_type = 'Original' THEN 1 ELSE 0 END) AS original_tweets,
       SUM(CASE WHEN ty.tweet_type = 'Retweet'  THEN 1 ELSE 0 END) AS retweets
FROM DW.FACT_TWEET f
JOIN DW.DIM_TOPIC      t  ON t.topic_key = f.topic_key
JOIN DW.DIM_TWEET_TYPE ty ON ty.tweet_type_key = f.tweet_type_key
GROUP BY t.topic_name
ORDER BY t.topic_name;

-- Q7. Tweet length band vs engagement
SELECT lb.band_name AS length_band,
       COUNT(*)                       AS tweets,
       ROUND(AVG(f.retweet_count), 1) AS avg_retweet_count
FROM DW.FACT_TWEET f
JOIN DW.DIM_LENGTH_BAND lb ON lb.length_band_key = f.length_band_key
GROUP BY lb.band_name, lb.length_band_key
ORDER BY lb.length_band_key;

-- Q8. Top 5 most retweeted tweets
SELECT t.topic_name AS topic,
       f.retweet_count,
       LEFT(f.tweet_text, 80) AS tweet_start
FROM DW.FACT_TWEET f
JOIN DW.DIM_TOPIC t ON t.topic_key = f.topic_key
ORDER BY f.retweet_count DESC, f.tweet_key
LIMIT 5;

-- Q9. Rank topics by average retweets (window function)
SELECT topic, avg_retweet_count,
       RANK() OVER (ORDER BY avg_retweet_count DESC) AS engagement_rank
FROM (
  SELECT t.topic_name AS topic, ROUND(AVG(f.retweet_count), 1) AS avg_retweet_count
  FROM DW.FACT_TWEET f
  JOIN DW.DIM_TOPIC t ON t.topic_key = f.topic_key
  GROUP BY t.topic_name
) s
ORDER BY engagement_rank;
