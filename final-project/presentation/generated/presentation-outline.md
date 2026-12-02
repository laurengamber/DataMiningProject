# AV News Topic Modeling: 19-Minute Presentation Outline

Based on the updated [presentation guidelines](presentation-assignment.md), [Progress Report 3](../progress-report-3/pr3-submission.tex), and the implementation and saved results linked below. Suggested title: **What Does Autonomous Vehicle News Emphasize? Comparing LDA and BERTopic Across Publications.**

The central message is that both models recover similar broad themes, but model choice changes topic boundaries, coverage, and the size—and sometimes direction—of publication differences.

The assignment allows **17–20 minutes of speaking, followed by 5–8 minutes for Q&A and completion of peer review forms**. This plan targets **19 minutes**, including transitions and speaker handoffs: **4 minutes for introduction, 4 minutes for methodology, and 11 minutes for findings, implications, and conclusions**. Both opening sections fall within the requested 3–5 minutes. Q&A and peer review are separate from the speaking time.

## Timing at a glance

| Slide | Time window | Duration | Focus |
| --- | --- | --- | --- |
| 1 | 0:00–1:00 | 1:00 | Introduction: motivation and project overview |
| 2 | 1:00–2:00 | 1:00 | Introduction: research questions and contribution |
| 3 | 2:00–4:00 | 2:00 | Introduction: corpus construction and quality |
| 4 | 4:00–5:15 | 1:15 | Methodology: classical pipeline, LDA |
| 5 | 5:15–7:00 | 1:45 | Methodology: modern pipeline, BERTopic |
| 6 | 7:00–8:00 | 1:00 | Methodology: evaluation design |
| 7 | 8:00–9:45 | 1:45 | RQ1: What themes emerged? |
| 8 | 9:45–12:00 | 2:15 | RQ2: How do publications differ? |
| 9 | 12:00–14:15 | 2:15 | RQ3: What changes with the model? |
| 10 | 14:15–16:15 | 2:00 | Robustness and human review |
| 11 | 16:15–17:45 | 1:30 | Failure cases, limitations, and implications |
| 12 | 17:45–19:00 | 1:15 | Conclusions and next steps |
| **Speaking total** | **0:00–19:00** | **19:00** | **Introduction 4:00; methodology 4:00; findings/conclusions 11:00** |
| After the talk | Starts 19:00; ends 24:00–27:00 | 5:00–8:00 | Q&A and peer review forms |

## Slide-by-slide structure

### 1. Motivation and project overview — 60 seconds

- Open with the motivating question: “When news outlets cover autonomous vehicles, are they telling the same kinds of stories?”
- Explain why this matters: news coverage helps shape perceptions of emerging technology, but thousands of articles are difficult to summarize manually.
- Introduce the comparison: two topic-modeling pipelines applied to the same news corpus.
- Preview the central finding: the broad stories recur, but the model changes how those stories are grouped and how large publication differences appear.

**Suggested visual:** Title, team names, and three short theme labels such as deployment, safety, and regulation. Keep introductions brief.

### 2. Research questions and contribution — 60 seconds

- **RQ1:** What themes characterize AV coverage from 2016 to early 2020?
- **RQ2:** How does theme prevalence differ across publications?
- **RQ3:** How does the choice of topic model affect the themes identified?
- Explain the contribution in one sentence: the project compares outlets and tests how much the resulting interpretation depends on the modeling method.
- Position the work briefly: Kang et al. modeled paragraphs pooled across publications; this study compares publications using article-level LDA and BERTopic on a shared corpus. Differences in data and modeling unit limit direct comparisons with that study.

**Suggested visual:** Three numbered questions and a small “shared corpus → two models → publication comparisons” diagram. Use the prior-work citation from the report.

### 3. Corpus construction and quality — 120 seconds

- Start with the All the News dataset: approximately 2.79 million English-language articles.
- Show the filtering sequence: AV keyword/regular-expression search → 7,337 articles → removal of five duplicate bodies → **7,332 articles across 25 publications**, January 2016–March 2020.
- Explain the inputs: article bodies drive the models; publication and date support interpretation. This is unsupervised topic discovery, with no target labels.
- Flag uneven representation: the four largest publications contribute **52.9%** of articles.
- Briefly report the 30-article audit: 24 centrally relevant, five peripheral, one irrelevant; some articles contained boilerplate or malformed text. The fitted corpus was unchanged after this audit.
- Explain the consequence: these are themes in a keyword-selected historical corpus, not a census of AV journalism. Company-name search terms, unequal outlet sizes, and unequal date coverage may shape what emerges.

**Suggested visual:** A simple filtering diagram plus the publication concentration statistic and date range. Use a small monthly-count chart only if readable. Keep the complete regex and publication table in backup slides.

### 4. Classical pipeline: LDA — 75 seconds

- Explain the intuition: LDA represents each article as a mixture of topics and each topic as a distribution of words.
- Walk through preprocessing → unigram count matrix → LDA → keywords and article topic mixtures.
- Name the implementation choices that affect interpretation: English plus 50 custom stopwords; counts retain words appearing in at least five and at most 50% of articles. LDA uses counts, not TF-IDF.
- Summarize selection: explored 10–70 topics, selected **40 topics**, then tuned the priors and iteration count. Final settings: `alpha = 0.1`, `eta = 0.025`, `max_iter = 50`.
- Explain that a dominant topic is the largest component of an article's mixture; it is used for assignment comparisons, while the LDA heat map uses average topic proportions.

**Suggested visual:** Pipeline diagram with one illustrative article shown as a mixture of three topics. Label the example as illustrative. Put model equations and tuning tables in backup slides.

### 5. Modern pipeline: BERTopic — 105 seconds

- Explain the intuition: represent articles by semantic vectors, then group nearby articles into topics.
- Walk through **GTE-small embeddings → UMAP → HDBSCAN → class-based TF-IDF keywords**.
- Explain chunking briefly: long articles are split into non-overlapping chunks of at most 480 tokens; their vectors are averaged with token-count weights and normalized into one article vector. This uses text beyond GTE-small's 512-token input limit. Cached vectors are reused across configurations and seeds.
- Summarize selection: six configurations; selected 30 UMAP neighbors and a minimum cluster size of 25.
- State the outcome: **70 topics**, with **1,323 articles (18.04%) unassigned**. HDBSCAN can leave an article outside the discovered clusters.

**Suggested visual:** A pipeline parallel to the LDA slide, ending in topic clusters and an unassigned group. Emphasize the different treatment of mixed or difficult articles.

### 6. How the models were evaluated — 60 seconds

- Define coherence as how closely a topic's top words relate, keyword diversity as how much top-word vocabulary is reused, and seed stability as how consistent assignments remain across reruns.
- Explain the common basis: both models' top ten keywords are scored against the same reference corpus. Adjusted Rand index (ARI) compares article groupings across seeds without requiring matching topic numbers; it is not an accuracy score.
- Add two interpretation checks: cross-model topic overlap and a human assessment of article–label fit.
- Mention robustness checks: alternate seeds, BERTopic configurations, a shared publication period, and an exploratory 80/20 split.
- State that final descriptive models use the full corpus. The split is exploratory because configuration and stopword development already used the full dataset.

**Suggested visual:** Three evaluation questions: “Do topics make sense?”, “Do assignments repeat?”, and “Do substantive findings hold?”

### 7. RQ1: What themes emerged? — 105 seconds

- Group the findings into six families: company deployment and strategy; safety incidents; regulation and policy; legal disputes; sensing/computing hardware; and mobility services.
- Use two concrete examples recovered by both models: Waymo deployment (211 LDA / 438 BERTopic articles) and the Uber–Waymo trade-secret litigation (409 / 334 articles). Counts use LDA dominant topics and BERTopic assignments; similarly named topics need not contain the same articles.
- Explain that coverage is often organized around companies and events. Ethics, jobs, and public opinion appear as smaller topics.
- Note the completed interpretive work: **110 approved topic labels**, developed from keywords and representative articles.
- End with the implication: broad themes recur across models, but the corpus emphasizes companies and events. Small ethics, jobs, or opinion topics do not establish that these issues were unimportant outside this sample.

**Suggested visual:** Six theme groups with a small example table drawn from the report's selected interpretive labels. Show a few readable keywords, rather than the full 40- and 70-topic inventories.

### 8. RQ2: How do publications differ? — 135 seconds

- Lead with the stronger example: **The Verge emphasizes Waymo more than TechCrunch** under both models. Dominant-topic shares are **6.14% versus 3.05% for LDA**, and **9.28% versus 7.00% for BERTopic**.
- Make the denominator concrete: The Verge contributes **830** articles and TechCrunch **1,214**; the LDA Waymo shares are 51/830 and 37/1,214. Compare within-outlet shares rather than raw counts.
- Show how magnitude changes: The Hill's congressional share is **33.99% under LDA versus 8.22% under BERTopic**, reflecting different topic boundaries. BERTopic distributes related coverage among congressional politics, legislation, and safety-guideline topics.
- Briefly mention the weaker example: Vox exceeds Reuters on litigation in the selected runs, but that ordering reverses for one LDA seed.
- State the interpretation: some publication differences persist, while exact shares depend on the model. These describe this corpus's coverage, not editorial bias or all of an outlet's output.

**Suggested visual:** Use selected panels from `publication_examples.pdf`, with readable labels and publication sample sizes. These panels use dominant-topic shares with all outlet articles in the denominator, including BERTopic outliers. The original LDA heat map uses mean topic proportions instead; do not treat the two measures as interchangeable.

### 9. RQ3: What changes with the model? — 135 seconds

Show a compact comparison:

| Measure | LDA | BERTopic |
| --- | --- | --- |
| Topics | 40 | 70 |
| Assigned articles | 7,332 / 7,332 | 6,009 / 7,332 |
| Mean coherence, c_v | 0.6552 | 0.7047 |
| Seed stability, ARI at seeds 7 / 21 | 0.3230 / 0.3469 | 0.9614 / 0.9760 |

- Explain the tradeoff: BERTopic has higher coherence and greater assignment stability on the evaluated articles; LDA assigns every article and retains topic mixtures.
- Qualify the stability comparison: BERTopic ARI includes only articles assigned in both runs; LDA ARI includes all articles. BERTopic's outlier-status agreement is about 91%, and its embeddings are cached across seeds.
- Explain why LDA dominant assignments can change: **68.71%** of articles have a maximum topic probability below 0.5. Reducing a mixture to one winning topic loses information.
- Use one split/merge example: LDA's Uber testing/crash topic separates into several BERTopic event topics, while BERTopic's Tesla topic combines multiple LDA themes. More topics do not mean finer distinctions everywhere.
- End with the implication: BERTopic supports discovery of specific storylines, while LDA retains mixtures and full article coverage. The comparison does not establish a single best model for every purpose.

**Suggested visual:** The small table plus one simplified panel from `topic_split_merge.pdf`. Explain that overlap counts describe shared articles, not accuracy. Keep keyword diversity in backup because different stopword policies complicate comparison.

### 10. Robustness and human review — 120 seconds

- **Publication checks:** The Verge–TechCrunch Waymo direction survives the tested seeds, BERTopic configurations, and shared-period restriction (2016–2018; 4,931 articles from 11 publications). Vox–Reuters litigation reverses under LDA seed 7. Agreement in selected runs alone is insufficient evidence of a stable publication difference.
- **Exploratory split:** BERTopic leaves **30.97%** of held-out articles unassigned. Configuration development preceded the split, so this does not establish untouched test-set performance.
- **Human review:** One reviewer rated both labels for 100 articles, producing 200 ratings. All sampled articles came from the BERTopic-assigned subset.
- **Result:** The ordinal mixed model found little evidence of a label-fit difference: LDA odds ratio **0.918**, 95% CI **0.536–1.573**, `p = 0.756`. This does not demonstrate equivalence, and it does not assess BERTopic's outliers.
- **Implication:** Higher automatic coherence did not translate into a demonstrated human-rated advantage in this sample. Treat automatic scores, coverage, and human interpretation as complementary evidence.

**Suggested visual:** Three short evidence blocks: stable finding, seed-sensitive finding, and human-review result. Show the odds ratio and interval against a reference of 1; keep regression thresholds and the full rubric in backup. Spend roughly half the slide on robustness and half on the human result.

### 11. Failure cases, limitations, and implications — 90 seconds

- Show one memorable artifact: BERTopic's leftover-HTML cluster, with keywords `pm`, `iframe`, and `var`.
- Explain that format can become a topic: both models isolate the same 27 Hill.TV segments; newsletters and transcripts also cluster together.
- Connect the key limitations to interpretation: unequal outlet/date coverage, source-identifying words, mixed-theme articles, and BERTopic's unassigned coverage can affect publication comparisons.
- Bound the claims: one English-language corpus from 2016–early 2020, selected by regex, plus a single-reviewer assessment. The small corpus audit does not establish corpus-wide defect rates.
- Connect limitations to next steps: remove boilerplate and inspect relevance before refitting; examine outliers by publication; seek additional independent ratings. These are follow-up analyses, not completed findings.

**Suggested visual:** One artifact example beside three concise limitations. Avoid reading a full limitations paragraph aloud.

### 12. Conclusions and next steps — 75 seconds

Spend about 55 seconds answering the research questions and stating what the audience should take away:

1. AV coverage centers on deployment, safety, litigation, policy, and hardware.
2. Publications share these themes but differ in emphasis; some differences survive multiple checks.
3. Model choice changes coverage, granularity, and stability, so publication comparisons should be checked across models or seeds.

Use the final 20 seconds for the closing sentence and transition to questions. If mentioning work remaining before the final submission, keep it to one sentence: **PR3 still lists the validated runtime comparison, publication-level outlier analysis, and final validation/refinement as unfinished.** Stage timing logs and publication exports exist in the repository, but do not turn them into a runtime-superiority or outlet-coverage claim without completing that analysis.

**Suggested closing sentence:** “The strongest conclusions are the ones that survive a change in how we model the articles.”

## Existing material to reuse

Paths below are relative to this outline.

| Material | Suggested use |
| --- | --- |
| [Publication comparison panels](../code/modern-methods/Results/robustness/2026-11-26/report_selection/publication_examples.pdf) | Main evidence for slide 8 |
| [Topic split/merge panels](../code/modern-methods/Results/robustness/2026-11-26/report_selection/topic_split_merge.pdf) | One example for slide 9 |
| [Monthly article counts](../progress-report-3/figures/monthly_articles.pdf) | Optional data visual or backup |
| [LDA heat map](../progress-report-3/figures/heatmap_lda_column.pdf) and [BERTopic heat map](../progress-report-3/figures/heatmap_BERT_column.pdf) | Backup; dense for the main talk |
| [LDA topic inventory](../progress-report-3/tables/lda_table.tex) and [BERTopic inventory](../progress-report-3/tables/BERT_table.tex) | Backup and example selection |
| [Human-review rubric](../progress-report-3/tables/HumanReview_Rubric.tex) and [regression results](../progress-report-3/tables/polr_table.tex) | Backup for evaluation questions |

Redesign or crop dense report figures for slide readability. Keep denominators and essential qualifications visible. Add brief source citations to the data and method slides; a reference slide can follow the closing slide without adding spoken content.

## Source references for slide preparation

Use the report for the research narrative and the following files to check implementation details and numbers. These links are preparation notes, not additional spoken content.

| Evidence | Source |
| --- | --- |
| Shared article set and duplicate handling | [Corpus construction](../code/shared/corpus.py) |
| LDA preprocessing, representation, and fitting | [Preprocessing](../code/classical-methods/preprocessing.py), [count matrix](../code/classical-methods/representation.py), [LDA implementation](../code/classical-methods/lda.py), and [selected configuration](../code/classical-methods/selected_configuration.json) |
| BERTopic chunk pooling and model configuration | [Embedding helpers](../code/modern-methods/src/topic_helpers.py) and [modeling notebook](../code/modern-methods/notebooks/02_modern_topic_modeling.ipynb) |
| Common coherence reference, ARI populations, and publication denominators | [Shared evaluation functions](../code/shared/evaluation.py) |
| Selected-model metrics and seed stability | [Comparison metrics](../code/modern-methods/Results/comparison/n30_c25_s42/pipeline_comparison.csv) and [seed results](../code/modern-methods/Results/comparison/n30_c25_s42/seed_stability.csv) |
| Publication examples and split/merge counts | [Figure data and provenance](../code/modern-methods/Results/robustness/2026-11-26/report_selection/figure_data_and_provenance.json) and [figure-building code](../code/modern-methods/Results/robustness/2026-11-26/report_selection/build_figures.py) |
| Exploratory split and robustness | [Robustness implementation](../code/comparison/robustness.py) and [split metrics](../code/modern-methods/Results/robustness/2026-11-25/split_metrics.csv) |
| Human-review statistical model | [R analysis](../code/shared/HumanReviewing.Rmd) and the report's [regression table](../progress-report-3/tables/polr_table.tex) |

**Status note:** The Python comparison CSV and some READMEs still describe a pending two-reviewer workflow. The latest PR3 reports the completed **single-reviewer** analysis; use that sample description and its regression table for slide 10. The R file shows the ordinal mixed-model specification, but its local input filenames and sampling steps should be reconciled with the completed ratings during the final validation already listed in PR3. Do not describe the completed review as two-reviewer validation or claim inter-reviewer agreement.

## Delivery and timing adjustments

- Rehearse to the checkpoints: finish the introduction by **4:00**, methods/evaluation by **8:00**, publication findings by **12:00**, and robustness/human review by **16:15**. Start the conclusion by **17:45** and finish speaking at **19:00**.
- For three presenters, one balanced division is slides 1–4 (**5:15**), slides 5–8 (**6:45**), and slides 9–12 (**7:00**). Assign blocks by familiarity and rehearse the two handoffs; these speaking roles do not limit who answers questions.
- Keep equations, full tuning grids, complete topic inventories, and detailed regression output in backup slides. Explain the purpose of each method and show the evidence needed to answer the research questions.
- For a **17-minute version**, shorten slide 3 to 1:30, slide 5 to 1:15, slide 7 to 1:30, slide 8 to 2:00, slide 9 to 2:00, and slide 11 to 1:15. These reductions total 2:00, leaving **3:30 introduction + 3:30 methodology + 10:00 findings/conclusions**. Keep Q&A/peer review separate.
- If rehearsing toward **20 minutes**, use the extra minute for a representative-article example on slide 7 or a more careful reading of the split/merge figure on slide 9. Keep the opening sections at four minutes each and treat 20:00 as the speaking limit.

## Q&A and peer-review preparation — 5–8 minutes after the talk

The instructor explicitly expects **every team member to answer questions about the research**, and part of the grade reflects individual understanding. Each person should rehearse concise answers across the whole project, including:

- Why use both LDA and BERTopic? How was 40 chosen for LDA, and how did BERTopic's clustering produce 70 topics?
- How do topic mixtures, dominant-topic shares, and BERTopic assignments differ?
- Why is BERTopic's ARI higher, and how do cached embeddings and excluded outliers qualify the comparison?
- Which publication finding survives the checks, and which reverses under a different seed?
- Why is the 80/20 split exploratory, and what does the single-reviewer result establish?
- How could keyword selection, source words, boilerplate, and unequal publication coverage affect the conclusions?

Use backup slides for the regex, parameter grids, topic inventories, denominators, robustness details, and review rubric. Leave the three research-question answers visible while taking questions and allowing classmates time to complete peer review forms.

Come prepared to ask meaningful questions about the other team's presentation. Useful prompts include: “Which result was most sensitive to preprocessing or model settings?”, “What evidence supports generalizing beyond your sample?”, and “Which failure case would most change your conclusion if corrected?” Adapt the question to the work presented.
