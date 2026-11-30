# Snowflake data warehouse pack

Star schema + Snowflake SQL + Power BI tables for the DWDM end-semester jury
(Dashboard 1: data warehouse design, Dashboard 2: Snowflake deployment).

## Business problem
A media-monitoring team collects tweets about five topics (sports, health, flood, terrorism,
politics). They want to know which topics get the most engagement, whether bigger audiences
get more retweets, and how tweet type and length affect engagement. The warehouse stores one
clean row per tweet with four descriptive dimensions.

## Folder contents
| Folder | What is inside |
|---|---|
| `sql/` | 6 numbered SQL scripts (run in order) + fallback load script |
| `data/` | `twitter_raw_351.csv` (the file you upload to Snowflake) |
| `images/` | `star_schema.png`, `snowflake_flow.png` (for the Power BI pages and the report) |
| `powerbi_csv/` | 8 small tables for the Power BI pages (exact results of the SQL queries) |

## Run it in Snowflake (about 15 minutes)
1. Sign up for a free trial at **signup.snowflake.com** and open **Snowsight** (the web app).
2. **Projects > Worksheets > + (new SQL worksheet)**. Paste `sql/01_setup.sql`, click the
   arrow next to **Run** and choose **Run all**. Screenshot the results (warehouse, database, schemas).
3. Paste and run `sql/02_create_tables.sql`. Screenshot the table lists.
4. Load the data, **option A (shows a real stage upload):**
   - Go to **Data > Databases > TWITTER_DW > STAGING > Stages > TWEET_STAGE**.
   - Click **+ Files** and upload `data/twitter_raw_351.csv`.
   - Run `sql/03_copy_into.sql`. The last line must return 351.
   **Option B (if the upload gives trouble):** run `sql/03b_load_raw_inserts.sql` instead.
5. Run `sql/04_etl_load_dw.sql`. Expect 300 rows in FACT_TWEET and 0 orphan rows.
6. Run `sql/05_queries.sql` one query at a time (select a query, press Ctrl+Enter). Screenshot
   each result. The numbers must match `powerbi_csv/` (listed below).
7. Run `sql/06_views.sql` to create the reporting views.

## Expected results (so you can check Snowflake)
| Check | Expected |
|---|---|
| Rows | STG_TWEETS_RAW 351, FACT_TWEET 300, DIM_TOPIC 5, DIM_AUDIENCE_TIER 4, DIM_TWEET_TYPE 2, DIM_LENGTH_BAND 4 |
| Cleaning audit | 351 raw, 1 missing user_id, 50 duplicates removed, 300 clean |
| Tweets per topic | sports 93, health 87, flood 50, terrorism 40, politics 30 |
| Highest avg retweets | health 949.6, then terrorism 887.1, politics 338.3, flood 291.8, sports 155.8 |

## Design decisions to explain at the jury
- **Grain:** one row per cleaned tweet.
- **Why these dimensions:** every one comes from a real attribute in the data (topic, follower
  count, retweet flag, tweet length). Follower count and tweet length are grouped into bands so
  they can be sliced and diced.
- **Why no user dimension:** the userId column is unreliable (some IDs are damaged, for example
  `9.99E+17`), so `user_id` is kept in the fact table as a plain attribute.
- **Staging vs DW:** raw data is loaded first (STAGING), cleaned by SQL, then loaded into the
  star schema (DW). The cleaning rule matches the Python pipeline: drop missing user_id, drop
  duplicate tweet texts (351 to 300).
- **Constraints:** Snowflake stores PRIMARY KEY and FOREIGN KEY definitions but does not enforce
  them, so the ETL checks for orphan rows.
- **Source file note:** for loading, line breaks inside tweets were replaced with spaces in
  `twitter_raw_351.csv`. Nothing else was changed.

## Optional: connect Power BI to Snowflake
**Home > Get data > Snowflake**. Server: `<your-account>.snowflakecomputing.com`, Warehouse:
`TWITTER_WH`. Choose the views `DW.VW_TOPIC_SUMMARY` and `DW.VW_AUDIENCE_ENGAGEMENT`.
