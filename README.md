# Twitter Topic Classification, Pattern Mining & Clustering

An end-to-end data warehousing, data mining and machine learning project on 351 tweets about
five topics (sports, health, flood, terrorism, politics), presented in an 11-page Power BI dashboard.

| Part | What it covers |
|---|---|
| **Data warehouse** | Star schema (1 fact + 4 dimensions) and a full Snowflake deployment with SQL |
| **Supervised learning** | Tweet topic classification: Naive Bayes, Logistic Regression, SVM and a Hybrid TF-IDF + SVM |
| **Pattern mining** | Apriori and FP-Growth with association rules (support, confidence, lift) |
| **Unsupervised learning** | K-Means, K-Medoids, Hierarchical and DBSCAN clustering, K = 2 to 5 |
| **Dashboard** | Power BI with model, support and K slicers |

## Dashboard

Pages in presentation order, mapped to the jury evaluation items:

| # | Page | Jury item |
|---|---|---|
| 1 | Data Warehouse Design | A. Star schema, fact and dimension tables |
| 2 | Snowflake Deployment | B. Snowflake database, loading, SQL queries |
| 3 | Overview | C. Supervised dataset |
| 4 | Classification Pipeline | F. Pre-processing and training steps |
| 5 | Pattern mining | D. Apriori and FP-Growth |
| 6 | Algorithms | E. Model comparison and validation |
| 7 | Performance | F, J. Predictions and metrics |
| 8 | Unsupervised Dataset | G. Unsupervised dataset |
| 9 | Clustering Comparison | H. Four-algorithm comparison |
| 10 | Best algorithm | H. Parameters and best algorithm |
| 11 | K-Medoids | I. K-Medoids implementation |

The tab order in Power BI follows this table. The exported PDF in [`dashboard/`](dashboard/) and the screenshots below come from an earlier tab order and will be replaced after the final export.

Screenshots:

![Overview](docs/screenshots/01_overview.png)
![Algorithms](docs/screenshots/02_algorithms.png)
![Clustering comparison](docs/screenshots/07_clustering_comparison.png)
![K-Medoids](docs/screenshots/08_kmedoids.png)
![Data warehouse](docs/screenshots/09_data_warehouse.png)

## Key results

### Classification (60 test tweets, plus 5-fold x 5 repeat cross-validation)

| Model | Test accuracy | F1 (weighted) | CV accuracy |
|---|---|---|---|
| Naive Bayes | 68.33 | 60.92 | 66.67 +/- 2.98 |
| Logistic Regression | 80.00 | 75.34 | 75.80 +/- 2.59 |
| SVM | 85.00 | 84.67 | 81.33 +/- 3.40 |
| **Hybrid TF-IDF + SVM** | **86.67** | **86.06** | **84.13 +/- 3.30** |

The hybrid (word TF-IDF 1-2 grams + character TF-IDF 3-5 grams) beat the plain SVM in 19 of 25
cross-validation runs (4 lost, 2 tied), Wilcoxon p = 0.0003.

### Pattern mining (3% minimum support)
21 frequent itemsets (identical for Apriori and FP-Growth) and 2 rules. Strongest rule:
**mental -> health** (support 3.36%, confidence 90.91%, lift 4.67).

### Clustering (5 scaled features, K = 2)

| Algorithm | Clusters | Silhouette | Davies-Bouldin | Calinski-Harabasz |
|---|---|---|---|---|
| K-Means | 2 | 0.6523 | 0.4975 | 519.5 |
| **K-Medoids** | 2 | **0.6548** | 0.4757 | 516.1 |
| Hierarchical (Ward) | 2 | 0.6535 | 0.4640 | 499.7 |
| DBSCAN (eps 1.1) | 3 + 40 noise | 0.5574* | 0.4306* | 343.7* |

\*DBSCAN scores exclude its noise points, so they are not directly comparable.

- **K-Medoids** is the selected algorithm: highest silhouette, and real tweets as cluster centres
  make it robust to extreme accounts (one account has 1.97 million followers).
- K = 2 has the best silhouette and Davies-Bouldin for all three K-based algorithms; Calinski-Harabasz
  peaks at K = 3. At K = 3, K-Medoids splits the retweet-heavy group into high- and low-engagement tweets.
- Clusters describe **how** people tweet (retweets, audience, length), not **what** they tweet about:
  83 to 97% of every topic falls in the same cluster.

### Data warehouse and Snowflake
Star schema `TWITTER_DW.DW`: `FACT_TWEET` (300 rows) with `DIM_TOPIC`, `DIM_AUDIENCE_TIER`,
`DIM_TWEET_TYPE`, `DIM_LENGTH_BAND`. Cleaning in SQL: 351 raw rows, 1 missing user_id, 50
duplicates removed, 300 loaded. See [`snowflake/`](snowflake/).

![Star schema](snowflake/images/star_schema.png)

## Repository structure

```
.
├── README.md
├── LICENSE
├── requirements.txt
├── data/
│   ├── README.md                data dictionary
│   ├── raw/                     original tweet dataset (351 rows)
│   ├── processed/               supervised and pattern-mining tables used by the dashboard
│   └── unsupervised/            prepared clustering data and all clustering tables
├── notebooks/                   unsupervised (clustering) notebook
├── src/export_for_powerbi.py    exports the clustering tables for Power BI
├── snowflake/                   SQL scripts, load data, diagrams, expected results
├── dashboard/                   exported PDF, theme JSON and background image
└── docs/                        architecture diagrams, screenshots, build guide, design mockup
```

## How to run

1. **Python environment** (the pinned versions matter for K-Medoids):
   ```bash
   pip install -r requirements.txt
   ```
2. **Clustering notebook:** open `notebooks/unsupervised_clustering.ipynb` in Jupyter or Google Colab and
   run all cells. It reads `data/raw/twitter_dataset.csv` (or `/content/` on Colab). The last cell
   writes the Power BI tables to `powerbi_unsup/`.
3. **Snowflake:** follow [`snowflake/README.md`](snowflake/README.md) (6 SQL scripts, about 15 minutes).
4. **Dashboard:** open the Power BI file in Power BI Desktop (add `dashboard/twitter_dashboard.pbix`)
   and point the data sources to `data/`. Use the **model**, **minimum support** and **K** slicers.

## Notes and limitations

- Small dataset (300 cleaned tweets) with imbalanced classes; politics has only 30 tweets and is the weakest class.
- The test set has 60 tweets, so cross-validation is the stronger evidence for the model ranking.
- Apriori and FP-Growth return identical results and finish in milliseconds at this size.
- The `userId` column is partly damaged in the source file (for example values like `9.99E+17`), so it is not used as a key.
- The tweets are public text used for academic purposes and contain Twitter handles. Follow the platform's
  terms if you reuse them.

## Team

- [Member 1 name]
- [Member 2 name]
- [Member 3 name]
- [Member 4 name]

## License

MIT License. See [LICENSE](LICENSE).
