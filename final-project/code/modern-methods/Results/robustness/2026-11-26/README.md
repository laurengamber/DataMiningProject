# November 26 report figures

Built from the selected models and the [November 25 experiments](../2026-11-25/README.md).

| File | Contents |
| --- | --- |
| `report_selection/build_figures.py` | Builds both figures below from saved results; no models are refit |
| `report_selection/publication_examples.pdf` / `.png` | Fig. 6 in the final report: dominant-topic shares for four illustrative themes |
| `report_selection/topic_split_merge.pdf` / `.png` | Fig. 7 in the final report: cross-model article overlap |
| `report_selection/figure_data_and_provenance.json` | The numbers plotted in both figures, with source files and hashes |
| `report_selection/selection.json` | The topic pairs and outlets chosen for the figures |
| `interpretation_review/approved_interpretations.json` | Interpretations of the figures approved by the team for the report text |

Rebuild from the repository root (the command is also in the
[final-project README](../../../../../README.md#reproducing-the-principal-comparisons)):

```sh
uv run python final-project/code/modern-methods/Results/robustness/2026-11-26/report_selection/build_figures.py
```
