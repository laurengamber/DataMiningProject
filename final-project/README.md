# Final-project analysis

We compare LDA and BERTopic on the same 7,332 articles after removing duplicates
(`final-project/data/corpus.csv`; source: `final-project/data/self_driving_articles.csv`).
The selected comparison is BERTopic `n30_c25_s42` versus LDA `lda_k40_s42`. All 110 topic labels are approved, and independent human ratings are pending.

- Code and run instructions: [code/](code/README.md)
- Modern (BERTopic) notebooks: [code/modern-methods/notebooks](code/modern-methods/notebooks/README.md)
- Model comparison: [code/comparison](code/comparison/README.md)
- Human review: [code/human-review](code/human-review/README.md)
- Robustness checks: [code/modern-methods/Results/robustness/2026-11-25](code/modern-methods/Results/robustness/2026-11-25/README.md)
- Results and interpretation: [PR3 results notes](progress-report-3/generated/pr3-results-notes.md)

Notebook 01 reserves 100 articles for human review before topic naming. Missing inputs show as pending.

## Reproducing the principal comparisons

All paths start at the repository root. Every output is bound to the corpus hash `c73293f76ba4b0a18d685e5724f75b1123a86c9012497fc324090989642a8f99`; the scripts stop if a file does not match it. Run from `uv run` or `.venv/bin/python`.

**Configuration**

| Model | Settings | Where saved |
| --- | --- | --- |
| LDA `lda_k40_s42` | K = 40, seed 42, 50 iterations, `doc_topic_prior` 0.1, `topic_word_prior` 0.025; `CountVectorizer` with `min_df=5`, `max_df=0.5` | `final-project/code/classical-methods/selected_configuration.json`, `.../results/manifest.json` |
| BERTopic `n30_c25_s42` | `thenlper/gte-small` embeddings (384 dimensions, 480-token chunks, mean-pooled); UMAP `n_neighbors=30`, 5 components, `min_dist=0`, cosine; HDBSCAN `min_cluster_size=25`, `min_samples=10`, Euclidean, `eom`; unigrams, `min_article_frequency=5`, top 10 words; seed 42 | `final-project/code/modern-methods/Results/manifest.json` (`parameters`, library versions) |
| Selection | Highest grid mean c_v (0.705, 70 topics, 18.0% unassigned), chosen by the team on 2026-11-25 | `.../Results/modern/selection.json` |

Seeds 7 and 21 repeat both selected configurations (`.../Results/robustness/2026-11-25/lda_full_s{7,21}/`, `.../Results/modern/runs/n30_c25_s{7,21}/`).

**Article assignments** (one row per article: `article_id, model, run_id, topic_id, membership_strength`)

- BERTopic: `final-project/code/modern-methods/Results/assignments.csv` (topic `-1` = unassigned).
- LDA: `final-project/code/modern-methods/Results/classical/assignments.csv`, the dominant topic of each article.
- Shared corpus: `final-project/data/corpus.csv` (7,332 articles after de-duplication). The 100 articles reserved for human review are listed in `.../Results/modern/review_sample.json`, and the robustness split in `.../Results/robustness/2026-11-25/split_ids.csv`.

**Topic labels**

- BERTopic: `.../Results/topic_labels.csv` (keyword label, approved label, evidence IDs, confirmation status).
- LDA: `.../Results/comparison/n30_c25_s42/classical_labels.csv`, bound to the original exports by `classical_labels_identity.json`. The `*_draft_labels.csv` files are unapproved drafts.
- All 110 labels were approved by Mary Kate in an assisted review. They are naming decisions, not independent fit ratings; independent human ratings are pending.

**Theme matching rules**

1. *Topic overlap:* each topic is its ten highest-ranked terms. Cross-model similarity is Jaccard (`|A ∩ B| / |A ∪ B|`), with ties kept (`.../Results/comparison/n30_c25_s42/jaccard.csv`, `best_lexical_matches.csv`). Article-level agreement is in `assignment_contingency.csv`.
2. *Robustness matching:* topics from two runs are paired one-to-one by maximizing shared articles. Retention (overlap ÷ baseline topic size), purity (overlap ÷ other topic size) and keyword Jaccard are saved with the match, and all overlap edges are kept to expose splits and merges. A match is not a claim of semantic equivalence; the keywords must be read.
3. *Principal themes:* the report tracks seven themes, defined in `THEMES` in `final-project/code/comparison/robustness_reports.py` as (LDA topic, BERTopic topic): Tesla (9, 0), Waymo (35, 1), Litigation (7, 2), Freight (11, 7), Congress (4, 20), Urban mobility (28, 16), Hill.TV format (1, 67). Results are in `.../Results/robustness/2026-11-25/principal_theme_sensitivity.csv`, and shared-period results are in `shared_period/principal_theme_shares.csv`.
4. *Publication comparisons:* a publication's share is its articles in a topic divided by all of its articles, with unassigned articles in the denominator. Main summaries use outlets with at least 50 articles and matched topics only. Vice and Vice News stay separate in the data; see the Data section of the report.

**Commands**

```sh
uv run python final-project/code/modern-methods/export_results.py
uv run python final-project/code/modern-methods/verify_notebooks.py --execute comparison
MPLBACKEND=Agg .venv/bin/python final-project/code/comparison/robustness.py lda
MPLBACKEND=Agg .venv/bin/python final-project/code/comparison/robustness.py modern
MPLBACKEND=Agg .venv/bin/python final-project/code/comparison/robustness_reports.py
```

Refits use cached embeddings and the saved manifests, so reruns reproduce the selected models without recomputing embeddings. The robustness commands set thread counts to one; see `.../Results/robustness/2026-11-25/README.md` for the full environment variables. `Results/comparison/status.json` lists any pending inputs.
