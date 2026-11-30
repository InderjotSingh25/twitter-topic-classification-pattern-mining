-- ============================================================
-- 06_views.sql  |  Reporting views (what Power BI can connect to)
-- ============================================================
USE WAREHOUSE TWITTER_WH;
USE DATABASE TWITTER_DW;

CREATE OR REPLACE VIEW DW.VW_TOPIC_SUMMARY AS
SELECT t.topic_name AS topic,
       COUNT(*) AS tweets,
       ROUND(100.0 * SUM(CASE WHEN ty.tweet_type = 'Retweet' THEN 1 ELSE 0 END) / COUNT(*), 1) AS retweet_share_pct,
       ROUND(AVG(f.retweet_count), 1) AS avg_retweet_count
FROM DW.FACT_TWEET f
JOIN DW.DIM_TOPIC      t  ON t.topic_key = f.topic_key
JOIN DW.DIM_TWEET_TYPE ty ON ty.tweet_type_key = f.tweet_type_key
GROUP BY t.topic_name;

CREATE OR REPLACE VIEW DW.VW_AUDIENCE_ENGAGEMENT AS
SELECT a.tier_name AS audience_tier, a.audience_tier_key,
       COUNT(*) AS tweets,
       ROUND(AVG(f.followers_count), 0) AS avg_followers,
       ROUND(AVG(f.retweet_count), 1)   AS avg_retweet_count
FROM DW.FACT_TWEET f
JOIN DW.DIM_AUDIENCE_TIER a ON a.audience_tier_key = f.audience_tier_key
GROUP BY a.tier_name, a.audience_tier_key;

SHOW VIEWS IN SCHEMA DW;
SELECT * FROM DW.VW_TOPIC_SUMMARY ORDER BY tweets DESC;
