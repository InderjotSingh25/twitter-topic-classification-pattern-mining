# Data dictionary

Percent values are already on a 0-100 scale.

## data/raw
| File | Description |
|---|---|
| `twitter_dataset.csv` | Original dataset: 351 tweets, columns userId, followersCount, friendsCount, twitt, topic, id, retwit, retwitCount |

## data/processed (supervised learning and pattern mining)
| File | Description |
|---|---|
| `fact_tweets.csv` | 300 cleaned tweets with topic, cleaned text and train/test split |
| `tweets_classified.csv` | Every tweet with the Hybrid model's prediction |
| `test_predictions.csv` | Predictions of all four models on the 60 test tweets |
| `class_distribution.csv` | Tweets per topic, original (351) vs cleaned (300) |
| `model_comparison.csv` | Test-set and cross-validation metrics (the p-value is rounded to 0.0; exact value about 0.0003) |
| `cv_folds.csv` | Accuracy of each cross-validation run |
| `per_class_metrics.csv` | Per-topic precision, recall, F1 for each model |
| `confusion_matrix.csv` | Confusion matrix for each model (long format) |
| `frequent_itemsets.csv`, `association_rules.csv`, `apriori_vs_fpgrowth.csv` | Pattern mining output at each minimum support |
| `top_words_by_topic.csv` | Highest-weight words per topic |
| `pipeline_stages.csv`, `pipeline_steps.csv` | Pipeline row counts and steps |

## data/unsupervised
| File | Description |
|---|---|
| `unsupervised_twitter_data.csv` | Prepared clustering data (5 features, log transform + RobustScaler, plus topic) |
| `powerbi_tables/unsup_points.csv` | One row per tweet: features, PCA coordinates, labels from all four algorithms (K = 2) |
| `powerbi_tables/unsup_algorithm_comparison.csv` | Metrics, parameters, working principle, strengths and limitations (K = 2) |
| `powerbi_tables/unsup_points_long.csv` | The four K = 2 clusterings in long format (one row per tweet per algorithm) |
| `powerbi_tables/unsup_k_selection.csv`, `unsup_dbscan_experiments.csv` | Elbow / silhouette by K and DBSCAN eps experiments |
| `powerbi_tables/unsup_cluster_sizes.csv`, `unsup_kmedoids_*.csv` | Cluster sizes, K-Medoids profile, topic mix and medoid tweets (K = 2) |
| `powerbi_tables/unsup_preprocessing.csv`, `unsup_attribute_selection.csv`, `unsup_prepared.csv`, `unsup_pca_variance.csv` | Dataset preparation tables |
| `powerbi_tables/unsup_k_experiments.csv` | One row per algorithm and K (2 to 5): clusters, silhouette, Davies-Bouldin, Calinski-Harabasz. DBSCAN has no K, so its result repeats for each K |
| `powerbi_tables/unsup_k_points.csv`, `unsup_k_sizes.csv`, `unsup_k_profiles.csv`, `unsup_k_topic.csv`, `unsup_k_medoids.csv` | Per-tweet labels, cluster sizes, profiles, topic mix and medoids for every `config_id` (for example `K-Medoids K=3`) |

## Data note
The tweets are public text collected for academic use and contain Twitter handles inside the tweet
text. If you reuse the data, follow the platform's terms and anonymise handles where needed.
