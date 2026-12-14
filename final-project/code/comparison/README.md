# Compare the methods

[pipeline_comparison.ipynb](pipeline_comparison.ipynb) brings together the BERTopic and LDA results for the [final report](../../final-report/final_report.tex).

## Current results

The selected comparison is BERTopic `n30_c25_s42` versus LDA `lda_k40_s42`; see the
[final report](../../final-report/final_report.tex). All 110 topic labels are approved.

The human review in the report used one reviewer, not the two independent reviewers this
notebook was built for. Its ratings were analyzed in R with an ordinal mixed model
([HumanReviewing.Rmd](../shared/HumanReviewing.Rmd)), so the notebook's two-reviewer summary
(`RUN_HUMAN_SUMMARY`) was not used for the reported results.

LDA exports in `classical-methods/` are read-only. Approved LDA names live in
`Results/comparison/<modern-run>/classical_labels.csv`, bound to the original exports by
`classical_labels_identity.json`, and are applied in memory only. The `*_draft_labels.csv`
files are the original assistant drafts; they never enable review packets.

## When to run it

Run modern notebooks 01–03, record our model choice, and validate the saved LDA exports. The comparison notebook uses those saved results without refitting the models. Missing files show as pending; files that do not match the dataset or selected runs cause an error.

We can compare the numerical results before topic naming or human review is finished. Once both sets of labels are final, the notebook prepares the review packet.

From the repository root:

```sh
uv run python final-project/code/modern-methods/verify_notebooks.py --execute comparison
```

## What we compare

- Coherence, keyword diversity, vocabulary coverage, and the share of unassigned articles.
- Top-ten-word Jaccard overlap, with LDA topics in rows and BERTopic topics in columns. Best matches include ties.
- How often the models assign the same articles to each pair of topics.
- Topic shares by publication, using heatmaps and complete CSV tables.
- Recorded runtimes, with the hardware and stages included.
- If two reviewers' ratings are present: each reviewer's mean score, exact agreement, agreement within one point, and quadratic-weighted kappa with a 1,000-resample bootstrap interval.

Unassigned BERTopic articles are excluded from fit scores, and their share by publication is reported separately (see below). The notebook includes questions to help us interpret the tables and write the report.

## File locations

Paths below are relative to `../modern-methods/`:

| Path | Contents |
| --- | --- |
| `../classical-methods/results/` | Laura's `assignments.csv`, `terms.csv`, `topics.csv`, and `manifest.json`; see the [required format](../modern-methods/notebooks/README.md#lauras-handoff) |
| `Results/modern/` | Reserved review sample, modern runs, model choice, and topic labels |
| `Results/comparison/<modern-run>/` | Comparison tables, PNG/PDF figures, runtime details, and report checklists |
| `Results/comparison/<modern-run>/human_review/` | Review packet and separate answer CSVs |
| `Results/comparison/status.json` | Current inputs and any missing files; check this before using older results |
| `Results/comparison/n30_c25_s42/outlier_rate_by_publication.csv` | BERTopic outlier rate by publication with Wilson 95% intervals (report Table VII); the chi-square test is in the matching `.txt` |

The saved manifests check that the outputs use the same data and model runs. Rerunning keeps existing reviewer answers and stops if the review inputs have changed. Full article text and individual answers are ignored by Git.

The [reviewer notebooks](../human-review/README.md) support a two-reviewer review; they were not used for the reported results.

Modern notebook 03 covers modern results only. This notebook covers the comparison.
[robustness_results.ipynb](robustness_results.ipynb) reports the seed, sensitivity,
shared-period, exploratory 80/20 and timing checks (`verify_notebooks.py --execute robustness`).
The split follows earlier full-corpus development and is not untouched testing.

## Outlier rate by publication

[outlier_rates.py](outlier_rates.py) computes the share of each publication's articles that the selected BERTopic model left unassigned (topic `-1`). It combines Vice and Vice News, as the heat maps do, pools outlets with fewer than 50 articles as Other, and adds Wilson 95% intervals and a chi-square test of independence between outlet and outlier status. It needs `final-project/data/corpus.csv` (from modern notebook 01). From the repository root:

```sh
uv run python final-project/code/comparison/outlier_rates.py
```
