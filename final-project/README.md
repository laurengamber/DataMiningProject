# Final-project analysis

We compare LDA and BERTopic on the same 7,332 articles after removing duplicates
(`final-project/data/corpus.csv`; source: `final-project/data/self_driving_articles.csv`).
The selected comparison is BERTopic `n30_c25_s42` versus LDA `lda_k40_s42`. All 110 topic labels are approved, and one reviewer rated label fit for 100 articles under both models.

- Final report, response to feedback memo, and contribution statement: [final-report/](final-report/)
- Code and run instructions: [code/](code/README.md)
- Modern (BERTopic) notebooks: [code/modern-methods/notebooks](code/modern-methods/notebooks/README.md)
- Model comparison: [code/comparison](code/comparison/README.md)
- Human review: [code/human-review](code/human-review/README.md)
- Robustness checks: [code/modern-methods/Results/robustness/2026-11-25](code/modern-methods/Results/robustness/2026-11-25/README.md)

Earlier course submissions (the proposal, progress reports 1–3, and the presentation materials) are kept in `coursework/` as a record of the project's development. The final report in `final-report/` supersedes them.

## Software

- **Python 3.13**, with every package pinned in `uv.lock` at the repository root. Run `uv sync` once from the repository root. GTE-small embeddings use the GPU through PyTorch's MPS backend when it is available and the CPU otherwise.
- **R**, with the tidyverse, lubridate, ordinal, knitr, and kableExtra packages:

  ```r
  install.packages(c("tidyverse", "lubridate", "ordinal", "knitr", "kableExtra"))
  ```

  The topic tables, heat maps and workflow figure were regenerated with R 4.6.2, tidyverse 2.0.0 (ggplot2 4.0.5), knitr 1.52 and kableExtra 1.4.1; the full session is in [code/shared/R_sessionInfo.txt](code/shared/R_sessionInfo.txt). The versions used earlier for the corpus filter (lubridate) and the human-review model (ordinal) were not recorded.

The reported results were produced on an Apple M5 Mac (10 logical CPUs, 16 GB of memory) under macOS.

## Data access

The source is the ["All the News" dataset](https://www.kaggle.com/datasets/davidmckinley/all-the-news-dataset/data) (McKinley, 2021) on Kaggle. It holds copyrighted news text, so it is not included here. Download `all-the-news-2-1.csv` from Kaggle (a free account is required) and follow the dataset's terms of use.

1. **Filter AV articles (R).** Place `all-the-news-2-1.csv` next to [data/Text Mining News Articles.Rmd](data/Text%20Mining%20News%20Articles.Rmd) and knit it. It keeps articles whose title or body matches the AV regular expression and writes `self_driving_articles.csv` (7,337 articles). Because this file contains copyrighted article text, it is ignored by Git and must be rebuilt after cloning. Copy it to both `final-project/data/` (read by the R analyses) and `data/` at the repository root (read by `shared/corpus.py`).
2. **Remove duplicates (Python).** Modern notebook 01 calls `shared.corpus.audit_corpus` to drop duplicate article bodies (keeping the earliest) and writes `final-project/data/corpus.csv` (7,332 articles). This file is ignored by Git and must be regenerated after cloning. Notebook 01 also reserves the 100 articles for human review before topic naming. The 30 audited articles and their judgments, reported in the paper's Data section, are in `code/modern-methods/Results/robustness/2026-11-25/audit_review/2026-11-25/human_judgments.csv`; notebook 01 reads their IDs from there so the review sample never overlaps them. (On a fresh clone, `audit_corpus` also writes a blank `final-project/data/corpus_review.csv` sheet for a new audit; it is not the audited sample.)

## Order of analysis

Run these from the repository root. Each step uses saved outputs from the steps before it.

[`run_all.sh`](run_all.sh) runs steps 1–5 in order (except the human-review model, whose ratings are not in the repository); its header lists what it needs first. To run the steps one at a time:

1. **Corpus and embeddings:** modern notebook 01 (`uv run python final-project/code/modern-methods/verify_notebooks.py --execute 01`).
2. **LDA:** `uv run python final-project/code/classical-methods/main.py` writes `code/classical-methods/results/`.
3. **BERTopic:** modern notebooks 02 and 03 (`--execute 02 03`).
4. **Comparison, robustness, outlier rates, and runtimes:** the commands under [Reproducing the principal comparisons](#reproducing-the-principal-comparisons).
5. **Tables, heat maps, human review, and workflow figure (R):** the R files listed under [R analyses](#r-analyses).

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
- All 110 labels were approved by Mary Kate in an assisted review. They are naming decisions, not fit ratings. Fit was rated separately by one reviewer (see [R analyses](#r-analyses)).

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
uv run python final-project/code/comparison/outlier_rates.py
uv run python final-project/code/modern-methods/Results/robustness/2026-11-26/report_selection/build_figures.py
```

The last command rebuilds Figs. 6 and 7 (`publication_examples.pdf`, `topic_split_merge.pdf`) from the saved results.

Refits use cached embeddings and the saved manifests, so reruns reproduce the selected models without recomputing embeddings. The robustness commands set thread counts to one; see `.../Results/robustness/2026-11-25/README.md` for the full environment variables. `Results/comparison/status.json` lists any missing inputs.

**BERTopic outlier rate by publication** (report Table VII): `outlier_rates.py` reads the BERTopic assignments and `final-project/data/corpus.csv`, combines Vice and Vice News, pools outlets with fewer than 50 articles, and writes rates with Wilson 95% intervals to `.../Results/comparison/n30_c25_s42/outlier_rate_by_publication.csv`. The chi-square test is saved next to it in `outlier_rate_by_publication.txt`.

**Runtimes** (report Table VIII): embedding generation is in `.../Results/modern/embedding_execution.json` (`embedding_seconds`). Preprocessing, fitting, assignment, and evaluation times for both models are in `.../Results/robustness/2026-11-25/new_stage_timings.csv`, written by the two `robustness.py` commands above. Each time comes from a single run, not a repeated benchmark.

## Tests

The helper, pipeline, export and notebook tests (43 tests, about 20 seconds) run from the repository root:

```sh
PYTHONPATH=final-project/code/modern-methods:final-project/code MPLBACKEND=Agg uv run python -m unittest discover -s final-project/code/modern-methods/tests
```

## R analyses

`tables and heatmaps.Rmd` sets its input and output paths at the top of the file and writes directly into `final-report/`. The other R files read and write in their own working directory, using the file names below: copy their inputs into the same folder first, then copy their outputs into `final-project/final-report/tables/` or `final-project/final-report/figures/`. `run_all.sh` does this for the workflow figure.

| R file | Inputs (copy from) | Outputs |
| --- | --- | --- |
| [data/Text Mining News Articles.Rmd](data/Text%20Mining%20News%20Articles.Rmd) | `all-the-news-2-1.csv` (Kaggle) | `self_driving_articles.csv` |
| [code/shared/tables and heatmaps.Rmd](code/shared/tables%20and%20heatmaps.Rmd) | `self_driving_articles.csv` (`final-project/data/`); `topics.csv`, `terms.csv`, `mixtures.csv` (`code/classical-methods/results/`); `assignments.csv`, `terms.csv` (`code/modern-methods/Results/`). Paths are set at the top of the file; knit it from its own folder. | Written directly to `final-report/tables/` (`lda_table.tex`, `BERT_table.tex`) and `final-report/figures/` (`heatmap_lda_column.pdf`, `heatmap_BERT_column.pdf`, `heatmap_BERT_full_supp.pdf`) |
| [code/shared/HumanReviewing.Rmd](code/shared/HumanReviewing.Rmd) | The same corpus and assignment/term files as above for the sampling chunks; `lda_humanreview.csv` and `BERTopic_humanreview.csv` (completed ratings) for the model chunk | Blank rating sheets, then `polr_table.tex` (ordinal mixed model, `ordinal::clmm`) |
| [code/shared/workflow_figure.R](code/shared/workflow_figure.R) | None | `workflow.pdf` |

The completed rating files `lda_humanreview.csv` and `BERTopic_humanreview.csv` are not in the repository. The ordinal-model table (Table X in the final report) therefore cannot be regenerated from the repository alone. The rating scale is in [final-report/tables/HumanReview_Rubric.tex](final-report/tables/HumanReview_Rubric.tex).

`final-report/figures/monthly_articles.py` (Python) draws the monthly article figure.
