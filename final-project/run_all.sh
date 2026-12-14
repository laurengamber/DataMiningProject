#!/usr/bin/env bash
# Rerun the final-project analysis from the filtered article file to the report's
# figures and tables. Run from anywhere; paths are resolved from the repository root.
#
# Before running:
#   1. `uv sync` at the repository root (Python environment from uv.lock).
#   2. R with tidyverse, knitr and kableExtra (see README.md, Software).
#   3. The filtered article file, copied to BOTH
#        data/self_driving_articles.csv                (repository root)
#        final-project/data/self_driving_articles.csv
#      It contains copyrighted text, so it is not in the repository. Build it from the
#      Kaggle source with final-project/data/"Text Mining News Articles.Rmd"
#      (see README.md, Data access).
#
# Not rerun here: the Kaggle filter (needs the 2.7 million-article source file) and the
# human-review model (the completed ratings are not in the repository).
#
# Usage: final-project/run_all.sh
# Runtime on an Apple M5: roughly 30-60 minutes, most of it in the robustness refits.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
FP=final-project
export MPLBACKEND=Agg

step() { printf '\n=== %s ===\n' "$1"; }

for f in data/self_driving_articles.csv "$FP/data/self_driving_articles.csv"; do
  [[ -f "$f" ]] || { echo "Missing $f (see the header of this script)." >&2; exit 1; }
done

step "1/6 Corpus de-duplication and GTE-small embeddings (modern notebook 01)"
uv run python "$FP/code/modern-methods/verify_notebooks.py" --execute 01

step "2/6 LDA pipeline"
uv run python "$FP/code/classical-methods/main.py"

step "3/6 BERTopic grid and evaluation (modern notebooks 02 and 03)"
uv run python "$FP/code/modern-methods/verify_notebooks.py" --execute 02 03

step "4/6 Comparison, robustness, outlier rates and runtimes"
uv run python "$FP/code/modern-methods/export_results.py"
uv run python "$FP/code/modern-methods/verify_notebooks.py" --execute comparison
# Thread pools capped at one, as for the reported runtimes (Table VIII).
OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 uv run python "$FP/code/comparison/robustness.py" lda
OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NUMBA_NUM_THREADS=1 uv run python "$FP/code/comparison/robustness.py" modern
uv run python "$FP/code/comparison/robustness_reports.py"
uv run python "$FP/code/comparison/outlier_rates.py"

step "5/6 Report figures from Python (Figs. 2, 6 and 7)"
uv run python "$FP/final-report/figures/monthly_articles.py"
uv run python "$FP/code/modern-methods/Results/robustness/2026-11-26/report_selection/build_figures.py"

step "6/6 Report tables and figures from R (Tables IV-V, Figs. 3-5 and S1)"
(
  cd "$FP/code/shared"
  tmp="$(mktemp -d)"
  Rscript -e "knitr::purl('tables and heatmaps.Rmd', output = '$tmp/heatmaps.R', quiet = TRUE); source('$tmp/heatmaps.R')"
  (cd "$tmp" && Rscript "$ROOT/$FP/code/shared/workflow_figure.R" && cp workflow.pdf "$ROOT/$FP/final-report/figures/workflow.pdf")
  rm -rf "$tmp"
)

step "Done"
echo "Outputs were rewritten in place. Run 'git status' and 'git diff --stat' to see what changed."
