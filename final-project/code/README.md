# Final-project code

This folder contains the code for our LDA and BERTopic analyses, their comparison, and the human review.

The selected comparison is BERTopic `n30_c25_s42` versus LDA `lda_k40_s42`.
Results and interpretation are in the [final report](../final-report/final_report.tex);
robustness checks are in the
[follow-up results](modern-methods/Results/robustness/2026-11-25/README.md). All 110 topic
labels are approved, and one reviewer rated label fit for 100 articles under both models.
The [final-project README](../README.md) gives the software setup, data access, the full order of analysis, and the R analyses.

| Folder | Contents |
| --- | --- |
| [classical-methods](classical-methods/) | LDA preprocessing, fitting, topic interpretation, and saved results |
| [modern-methods](modern-methods/notebooks/README.md) | Article embeddings, BERTopic experiments, and publication results |
| [shared](shared/) | Functions both methods use for the dataset and evaluation, plus the R files for the report tables, heat maps, human-review model, and workflow figure |
| [comparison](comparison/README.md) | Comparisons of the models, robustness checks, and BERTopic outlier rates by publication |
| [human-review](human-review/README.md) | Notebooks for the planned two-reviewer review (not used for the reported results) |

## Running the project

Start Jupyter from the repository root with `uv run jupyter lab`. Run modern notebook 01 to build the shared corpus, run `classical-methods/main.py` for LDA, and run modern notebooks 02–03 for BERTopic. Then use [pipeline_comparison.ipynb](comparison/pipeline_comparison.ipynb) to compare the results. The [final-project README](../README.md#order-of-analysis) lists every step in order, including the R analyses.

## Data and results

These paths start at the repository root:

- `data/self_driving_articles.csv`: source articles. Copyrighted text, so it is ignored by Git; rebuild it from Kaggle as described in [the final-project README](../README.md#data-access).
- `final-project/data/corpus.csv`: shared dataset after removing duplicates. Modern notebook 01 regenerates it; it is ignored by Git.
- `final-project/code/modern-methods/Results/modern/`: modern runs and saved embeddings.
- [Modern consolidated results](modern-methods/Results/README.md): selected-model CSVs directly in `modern-methods/Results/`; refresh with `uv run python final-project/code/modern-methods/export_results.py`.
- `final-project/code/classical-methods/results/`: Laura's LDA exports.
- `final-project/code/modern-methods/Results/comparison/`: comparison results and review files.

To check the notebook files without running the analysis:

```sh
uv run python final-project/code/modern-methods/verify_notebooks.py
```

The folder READMEs explain the individual steps. Missing inputs show as pending.
