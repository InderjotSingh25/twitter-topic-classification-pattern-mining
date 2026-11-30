# ==========================================================
# EXPORT TABLES FOR THE POWER BI UNSUPERVISED PAGES
# Paste this as a NEW cell at the END of unsupervised_.ipynb
# and run it. It uses the variables already in your notebook.
# ==========================================================
import os, zipfile
out_dir = "powerbi_unsup"
os.makedirs(out_dir, exist_ok=True)

# ---------- 1. one row per tweet: features + PCA + all cluster labels ----------
points = df_cluster.copy()                      # original (unscaled) features
points.insert(0, "row_id", range(1, len(points) + 1))
points["topic"] = topic_labels.values
points["pca_x"] = X_pca[:, 0]
points["pca_y"] = X_pca[:, 1]
points["kmeans_cluster"] = kmeans_labels
points["kmedoids_cluster"] = kmedoids_labels
points["hierarchical_cluster"] = hierarchical_labels
points["dbscan_cluster"] = dbscan_labels         # -1 = noise
points["kmeans_label"] = "Cluster " + points["kmeans_cluster"].astype(str)
points["kmedoids_label"] = "Cluster " + points["kmedoids_cluster"].astype(str)
points["hierarchical_label"] = "Cluster " + points["hierarchical_cluster"].astype(str)
points["dbscan_label"] = np.where(dbscan_labels == -1, "Noise",
                                  ["Cluster " + str(c) for c in dbscan_labels])
points["is_kmedoids_medoid"] = 0
points.loc[kmedoids_model.medoid_indices_, "is_kmedoids_medoid"] = 1
points["marker_size"] = np.where(points["is_kmedoids_medoid"] == 1, 30, 3)   # bigger dot for medoids
points["tweet_text"] = df["twitt"].astype(str).str.replace(r"\s+", " ", regex=True).str.strip().values
points.to_csv(f"{out_dir}/unsup_points.csv", index=False)

# ---------- 2. algorithm comparison (metrics + parameters + notes) ----------
info = {
 "K-Means":      ("k = 2 (highest silhouette for k = 2..10), n_init = 10, random_state = 42",
                  "Fast and simple; compact clusters; easy to explain",
                  "Sensitive to outliers and scale; needs k in advance; assumes round clusters"),
 "K-Medoids":    ("k = 2, method = PAM, metric = euclidean, init = k-medoids++, random_state = 42",
                  "Centres are real tweets; robust to outliers; highest silhouette",
                  "Slower than K-Means; needs k in advance"),
 "Hierarchical": ("n_clusters = 2, linkage = Ward, metric = euclidean",
                  "No random start; dendrogram shows structure; lowest Davies-Bouldin of the full-assignment methods",
                  "Cannot undo merges; slow on large data; needs a cut level"),
 "DBSCAN":       ("eps = 1.1, min_samples = 5, metric = euclidean",
                  "Finds noise and outliers; no need to choose k; any cluster shape",
                  "Sensitive to eps; leaves 11% of tweets as noise; hard with varying density"),
}
principle = {
 "K-Means":      "Assigns each tweet to the nearest of k centroids (means), then moves the centroids until nothing changes",
 "K-Medoids":    "Like K-Means, but each centre is a real tweet (a medoid) chosen to minimise total distance, so outliers pull less",
 "Hierarchical": "Starts with every tweet alone and repeatedly merges the two clusters that add the least variance (Ward) until k remain",
 "DBSCAN":       "Groups tweets packed closely together (at least 5 neighbours within eps); tweets in sparse areas become noise",
}
cmp_df = comparison_df.copy()
cmp_df.columns = ["algorithm", "clusters", "silhouette", "davies_bouldin",
                  "calinski_harabasz", "noise_points"]
cmp_df["noise_pct"] = (cmp_df["noise_points"] / len(df_scaled) * 100).round(2)
cmp_df["working_principle"] = cmp_df["algorithm"].map(principle)
cmp_df["parameters"] = cmp_df["algorithm"].map(lambda a: info[a][0])
cmp_df["strengths"]  = cmp_df["algorithm"].map(lambda a: info[a][1])
cmp_df["limitations"] = cmp_df["algorithm"].map(lambda a: info[a][2])
cmp_df["metric_note"] = np.where(cmp_df["algorithm"] == "DBSCAN",
                                 "Metrics computed without noise points", "All 351 tweets included")
cmp_df.round(4).to_csv(f"{out_dir}/unsup_algorithm_comparison.csv", index=False)

# ---------- 3. K selection (elbow + silhouette) ----------
pd.DataFrame({"k": list(range(2, 2 + len(inertia_values))), "inertia": inertia_values,
              "silhouette": silhouette_values}).round(4).to_csv(
              f"{out_dir}/unsup_k_selection.csv", index=False)

# ---------- 4. DBSCAN parameter experiments ----------
dbscan_experiment_df.round(4).to_csv(f"{out_dir}/unsup_dbscan_experiments.csv", index=False)

# ---------- 5. cluster sizes for every algorithm ----------
rows = []
for name, lab in [("K-Means", kmeans_labels), ("K-Medoids", kmedoids_labels),
                  ("Hierarchical", hierarchical_labels), ("DBSCAN", dbscan_labels)]:
    vc = pd.Series(lab).value_counts().sort_index()
    for c, n in vc.items():
        rows.append({"algorithm": name,
                     "cluster": "Noise" if c == -1 else f"Cluster {c}", "tweets": int(n)})
pd.DataFrame(rows).to_csv(f"{out_dir}/unsup_cluster_sizes.csv", index=False)

# ---------- 6. K-Medoids detail: profile, topic mix, medoid records ----------
prof = df_cluster.copy()
prof["cluster"] = kmedoids_labels
profile = prof.groupby("cluster").agg(
    tweets=("retwit", "size"), avg_followers=("followersCount", "mean"),
    avg_friends=("friendsCount", "mean"), retweet_share=("retwit", "mean"),
    avg_retweet_count=("retwitCount", "mean"), avg_tweet_length=("tweet_length", "mean")
).round(2).reset_index()
profile["cluster"] = "Cluster " + profile["cluster"].astype(str)
profile.to_csv(f"{out_dir}/unsup_kmedoids_profile.csv", index=False)

topic_mix = (pd.crosstab(topic_labels.values, kmedoids_labels)
             .stack().reset_index())
topic_mix.columns = ["topic", "cluster", "tweets"]
topic_mix["cluster"] = "Cluster " + topic_mix["cluster"].astype(str)
topic_mix.to_csv(f"{out_dir}/unsup_kmedoids_topic.csv", index=False)

med = points.loc[kmedoids_model.medoid_indices_,
                 ["row_id", "topic", "followersCount", "friendsCount", "retwit",
                  "retwitCount", "tweet_length", "kmedoids_cluster", "tweet_text"]].copy()
med["cluster"] = "Cluster " + med["kmedoids_cluster"].astype(str)
med.drop(columns="kmedoids_cluster").to_csv(f"{out_dir}/unsup_kmedoids_medoids.csv", index=False)

# ---------- 7. preprocessing summary (skewness before / after log) ----------
pre = pd.DataFrame({
    "feature": ["followersCount", "friendsCount", "retwitCount", "retwit", "tweet_length"],
    "step_applied": ["log1p + RobustScaler"] * 3 + ["RobustScaler (binary 0/1)", "RobustScaler"],
    "skew_before": [df_cluster[c].skew() for c in
                    ["followersCount", "friendsCount", "retwitCount", "retwit", "tweet_length"]],
    "skew_after_log": [df_transformed[c].skew() for c in
                       ["followersCount", "friendsCount", "retwitCount", "retwit", "tweet_length"]],
})
pre.round(3).to_csv(f"{out_dir}/unsup_preprocessing.csv", index=False)

# ---------- 8. attribute selection (used / dropped and why) ----------
attrs = pd.DataFrame([
 ["userId", "Dropped", "Identifier, no meaning for clustering"],
 ["id", "Dropped", "Identifier, no meaning for clustering"],
 ["twitt", "Used only to make tweet_length", "Raw text is not numeric; its length is used instead"],
 ["topic", "Kept for interpretation only", "Not used to form clusters, so clusters are not biased by the label"],
 ["followersCount", "Used", "Size of the account's audience"],
 ["friendsCount", "Used", "How many accounts the user follows"],
 ["retwit", "Used", "Whether the tweet is a retweet (0/1)"],
 ["retwitCount", "Used", "How much the tweet was shared"],
 ["tweet_length", "Used (created)", "Characters in the tweet text"],
], columns=["attribute", "role", "reason"])
attrs.to_csv(f"{out_dir}/unsup_attribute_selection.csv", index=False)

# ---------- 8b. prepared (scaled) dataset ----------
prep = df_prepared.copy()
prep.insert(0, "row_id", range(1, len(prep) + 1))
prep.round(4).to_csv(f"{out_dir}/unsup_prepared.csv", index=False)

# ---------- 9. PCA variance ----------
pd.DataFrame({"component": ["PC1", "PC2", "Total (2D)"],
              "explained_variance_pct": [pca.explained_variance_ratio_[0] * 100,
                                         pca.explained_variance_ratio_[1] * 100,
                                         pca.explained_variance_ratio_.sum() * 100]}
             ).round(2).to_csv(f"{out_dir}/unsup_pca_variance.csv", index=False)


# ---------- 10. long format for the algorithm slicer (one row per tweet per algorithm) ----------
long_rows = []
for alg, col in [("K-Means", "kmeans_label"), ("K-Medoids", "kmedoids_label"),
                 ("Hierarchical", "hierarchical_label"), ("DBSCAN", "dbscan_label")]:
    t = points[["row_id", "topic", "pca_x", "pca_y"]].copy()
    t["algorithm"] = alg
    t["cluster"] = points[col].values
    t["is_medoid"] = (points["is_kmedoids_medoid"].values if alg == "K-Medoids" else 0)
    t["marker_size"] = np.where(t["is_medoid"] == 1, 30, 3)
    long_rows.append(t)
pd.concat(long_rows)[["algorithm", "row_id", "cluster", "pca_x", "pca_y", "topic",
                      "is_medoid", "marker_size"]].to_csv(
    f"{out_dir}/unsup_points_long.csv", index=False)


# ---------- 11. K EXPERIMENT: K = 2..5 (K-Means, K-Medoids, Hierarchical) + DBSCAN (no K) ----------
from sklearn.cluster import KMeans, AgglomerativeClustering
from sklearn_extra.cluster import KMedoids
from sklearn.metrics import silhouette_score, davies_bouldin_score, calinski_harabasz_score

Xk = np.asarray(df_scaled)
topics_arr = topic_labels.values
K_LIST = [2, 3, 4, 5]
K_PARAMS = {
 "K-Means":      "n_init = 10, random_state = 42",
 "K-Medoids":    "method = PAM, init = k-medoids++, metric = euclidean, random_state = 42",
 "Hierarchical": "linkage = Ward, metric = euclidean",
}
def _fit(alg, k):
    if alg == "K-Means":
        m = KMeans(n_clusters=k, random_state=42, n_init=10)
    elif alg == "K-Medoids":      # same settings as the main K-Medoids cells (PAM + k-medoids++)
        m = KMedoids(n_clusters=k, metric="euclidean", method="pam", init="k-medoids++", random_state=42)
    else:
        m = AgglomerativeClustering(n_clusters=k, metric="euclidean", linkage="ward")
    lab = m.fit_predict(Xk)
    med = set(m.medoid_indices_.tolist()) if alg == "K-Medoids" else set()
    return lab, med

def _name(c):
    return "Noise" if c == -1 else f"Cluster {c}"

exp_rows, pt_rows, size_rows, prof_rows, topic_rows, med_rows = [], [], [], [], [], []
configs = [(a, k) for a in ["K-Means", "K-Medoids", "Hierarchical"] for k in K_LIST]
configs += [("DBSCAN", k) for k in K_LIST]            # DBSCAN has no K: same result repeated for every K

for alg, k in configs:
    cid = f"{alg} K={k}"
    if alg == "DBSCAN":
        lab = DBSCAN(eps=1.1, min_samples=5, metric="euclidean").fit_predict(Xk)
        med = set()
        ok = lab != -1
        sil = silhouette_score(Xk[ok], lab[ok]); dbi = davies_bouldin_score(Xk[ok], lab[ok])
        chs = calinski_harabasz_score(Xk[ok], lab[ok])
        n_cl = len(set(lab[ok])); noise = int((~ok).sum())
        par = "eps = 1.1, min_samples = 5, metric = euclidean (DBSCAN does not use K)"
    else:
        lab, med = _fit(alg, k)
        sil = silhouette_score(Xk, lab); dbi = davies_bouldin_score(Xk, lab)
        chs = calinski_harabasz_score(Xk, lab)
        n_cl = len(set(lab)); noise = 0
        par = f"K = {k}, " + K_PARAMS[alg]
    exp_rows.append(dict(config_id=cid, algorithm=alg, k=k, clusters=n_cl, noise_points=noise,
                         silhouette=sil, davies_bouldin=dbi, calinski_harabasz=chs, parameters=par))
    for i in range(len(lab)):
        pt_rows.append(dict(config_id=cid, algorithm=alg, k=k, row_id=i + 1, cluster=_name(lab[i]),
                            pca_x=X_pca[i, 0], pca_y=X_pca[i, 1], topic=topics_arr[i],
                            is_medoid=int(i in med), marker_size=30 if i in med else 3))
    for c in sorted(set(lab)):
        msk = lab == c; d = df_cluster[msk]
        size_rows.append(dict(config_id=cid, algorithm=alg, k=k, cluster=_name(c), tweets=int(msk.sum())))
        prof_rows.append(dict(config_id=cid, algorithm=alg, k=k, cluster=_name(c), tweets=int(msk.sum()),
                              avg_followers=d["followersCount"].mean(), avg_friends=d["friendsCount"].mean(),
                              retweet_pct=d["retwit"].mean() * 100, avg_retweet_count=d["retwitCount"].mean(),
                              avg_tweet_length=d["tweet_length"].mean()))
        for t in sorted(set(topics_arr)):
            topic_rows.append(dict(config_id=cid, algorithm=alg, k=k, topic=t, cluster=_name(c),
                                   tweets=int(((topics_arr == t) & msk).sum())))
    for i in sorted(med):
        r = df_cluster.iloc[i]
        med_rows.append(dict(config_id=cid, algorithm=alg, k=k, cluster=_name(lab[i]), row_id=i + 1,
                             topic=topics_arr[i], followersCount=r["followersCount"], friendsCount=r["friendsCount"],
                             retwit=int(r["retwit"]), retwitCount=r["retwitCount"], tweet_length=r["tweet_length"]))

exp_df = pd.DataFrame(exp_rows)
exp_df["best_k_for_algorithm"] = (exp_df.groupby("algorithm")["silhouette"].transform("max") == exp_df["silhouette"]).astype(int)
exp_df.round(4).to_csv(f"{out_dir}/unsup_k_experiments.csv", index=False)
pd.DataFrame(pt_rows).round(4).to_csv(f"{out_dir}/unsup_k_points.csv", index=False)
pd.DataFrame(size_rows).to_csv(f"{out_dir}/unsup_k_sizes.csv", index=False)
pd.DataFrame(prof_rows).round(2).to_csv(f"{out_dir}/unsup_k_profiles.csv", index=False)
pd.DataFrame(topic_rows).to_csv(f"{out_dir}/unsup_k_topic.csv", index=False)
pd.DataFrame(med_rows).to_csv(f"{out_dir}/unsup_k_medoids.csv", index=False)

# ---------- zip and download ----------
with zipfile.ZipFile("powerbi_unsup.zip", "w") as z:
    for f in os.listdir(out_dir):
        z.write(os.path.join(out_dir, f), f)
print("Exported:", sorted(os.listdir(out_dir)))
try:
    from google.colab import files
    files.download("powerbi_unsup.zip")
except Exception:
    pass
