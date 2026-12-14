"""BERTopic outlier (unassigned) rate by publication for the selected model.

Reads the selected BERTopic assignments (n30_c25_s42) and the deduplicated corpus,
then writes the share of each publication's articles that HDBSCAN placed in the
outlier class (topic -1), with Wilson 95% intervals and a chi-square test of
independence between publication and outlier status.

Publications follow the heat maps: Vice and Vice News are combined into Vice, and
only outlets with at least 50 articles are listed individually. The remaining
outlets are pooled as "Other" for the table and the test.

Run from the repository root:
    uv run python final-project/code/comparison/outlier_rates.py
"""

from pathlib import Path

import numpy as np
import pandas as pd
from scipy.stats import chi2_contingency, norm

ROOT = Path(__file__).resolve().parents[2]
ASSIGNMENTS = ROOT / "code/modern-methods/Results/assignments.csv"
CORPUS = ROOT / "data/corpus.csv"
OUT = ROOT / "code/modern-methods/Results/comparison/n30_c25_s42/outlier_rate_by_publication.csv"
MIN_ARTICLES = 50
RUN_ID = "n30_c25_s42"


def wilson(k, n, level=0.95):
    z = norm.ppf(1 - (1 - level) / 2)
    p = k / n
    centre = (p + z**2 / (2 * n)) / (1 + z**2 / n)
    half = z * np.sqrt(p * (1 - p) / n + z**2 / (4 * n**2)) / (1 + z**2 / n)
    return centre - half, centre + half


def main():
    assign = pd.read_csv(ASSIGNMENTS)
    assign = assign[(assign.model == "bertopic") & (assign.run_id == RUN_ID)]
    corpus = pd.read_csv(CORPUS, usecols=["article_id", "publication"])
    df = corpus.merge(assign[["article_id", "topic_id"]], on="article_id", how="left")
    if len(df) != 7332 or df.topic_id.isna().any():
        raise ValueError("Assignments do not cover the 7,332-article corpus")

    df["outlet"] = df.publication.replace({"Vice News": "Vice"})
    sizes = df.outlet.value_counts()
    large = sizes[sizes >= MIN_ARTICLES].index
    df["group"] = df.outlet.where(df.outlet.isin(large), "Other")
    df["outlier"] = df.topic_id.eq(-1)

    table = df.groupby("group").outlier.agg(articles="size", outliers="sum").reset_index()
    table["rate"] = table.outliers / table.articles
    table[["ci_low", "ci_high"]] = [wilson(k, n) for k, n in zip(table.outliers, table.articles)]
    table = table.sort_values("rate", ascending=False)

    total = pd.DataFrame([{
        "group": "All articles",
        "articles": len(df),
        "outliers": int(df.outlier.sum()),
        "rate": df.outlier.mean(),
        "ci_low": wilson(df.outlier.sum(), len(df))[0],
        "ci_high": wilson(df.outlier.sum(), len(df))[1],
    }])
    table = pd.concat([table, total], ignore_index=True)

    counts = pd.crosstab(df.group, df.outlier)
    chi2, p, dof, _ = chi2_contingency(counts)
    cramers_v = np.sqrt(chi2 / (len(df) * (min(counts.shape) - 1)))

    OUT.parent.mkdir(parents=True, exist_ok=True)
    table.to_csv(OUT, index=False)
    with open(OUT.with_suffix(".txt"), "w") as fh:
        fh.write(f"chi2={chi2:.3f} dof={dof} p={p:.3g} cramers_v={cramers_v:.3f} groups={counts.shape[0]}\n")

    print(table.to_string(index=False, float_format=lambda x: f"{x:.4f}"))
    print(f"chi2={chi2:.3f} dof={dof} p={p:.3g} cramers_v={cramers_v:.3f}")


if __name__ == "__main__":
    main()
