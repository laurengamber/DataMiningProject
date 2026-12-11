# Research workflow figure

library(tidyverse)

# Colors ------------------------------------------------------------------
col_lda   <- "#2F6B9A"; fill_lda  <- "#E6EFF7"   # LDA pipeline
col_bert  <- "#B5622A"; fill_bert <- "#FBEDE2"   # BERTopic pipeline
col_share <- "#4D4D4D"; fill_panel <- "#F1F1F1"  # shared stages

txt_pt <- 5.6     # box text size (pt)
hdr_pt <- 7.2     # stage header size (pt)

# Column x-ranges (inches) --------------------------------------------------
cols <- tibble(
  stage = c("1. Data", "2. Preprocessing", "3. Modeling", "4. Evaluation", "5. Interpretation"),
  xmin  = c(0.00, 1.45, 2.95, 4.45, 5.95),
  xmax  = c(1.25, 2.75, 4.25, 5.75, 7.20)
) %>% mutate(x = (xmin + xmax) / 2)

# Background bands and panels ----------------------------------------------
bands <- tribble(
  ~xmin, ~xmax, ~ymin, ~ymax, ~fill,      ~colour,
  1.38,  4.32,  1.72,  3.36,  fill_lda,   NA,        # LDA lane
  1.38,  4.32,  0.00,  1.62,  fill_bert,  NA,        # BERTopic lane
  4.40,  5.80,  0.00,  3.36,  fill_panel, NA,        # evaluation panel
  5.90,  7.20,  0.00,  3.36,  fill_panel, NA         # interpretation panel
)

lane_labels <- tribble(
  ~x,    ~y,    ~label,              ~colour,
  1.45,  3.27,  "LDA pipeline",      col_lda,
  1.45,  1.53,  "BERTopic pipeline", col_bert
)

# Boxes ------------------------------------------------------------------
box <- function(id, xmin, xmax, ymin, ymax, label, colour = col_share,
                fill = "white", linetype = "solid") {
  tibble(id, xmin, xmax, ymin, ymax, label, colour, fill, linetype)
}

c1 <- cols[1, ]; c2 <- cols[2, ]; c3 <- cols[3, ]; c4 <- cols[4, ]; c5 <- cols[5, ]
inset <- 0.07   # inner margin for boxes inside panels

boxes <- bind_rows(
  # 1. Data
  box("d1", c1$xmin, c1$xmax, 2.68, 3.26, "All the News dataset\n2.79M articles, 2016-2020"),
  box("d2", c1$xmin, c1$xmax, 1.88, 2.46, "Regex filter for AV terms\n7,337 articles, 25 outlets"),
  box("d3", c1$xmin, c1$xmax, 1.08, 1.66, "Drop duplicate bodies\n(keep earliest): 7,332"),
  box("d4", c1$xmin, c1$xmax, 0.18, 0.76, "Manual audit of\n30 sampled articles",
      linetype = "dashed"),

  # 2. Preprocessing
  box("p_lda", c2$xmin, c2$xmax, 1.86, 3.14,
      "Tokenize, lowercase\nRemove sklearn and\n50 custom stopwords\nUnigram counts\n(min_df 5, max_df 0.5)\n21,528 terms",
      col_lda),
  box("p_bert", c2$xmin, c2$xmax, 0.10, 1.40,
      "Light text cleaning\nSplit into 480-token chunks\nEmbed chunks (GTE-small)\nToken-weighted mean\n(384-d article vector)",
      col_bert),

  # 3. Modeling
  box("m_lda", c3$xmin, c3$xmax, 2.62, 3.14,
      "LDA, K = 40\nalpha 0.1, eta 0.025\n50 iterations", col_lda),
  box("o_lda", c3$xmin, c3$xmax, 1.86, 2.34,
      "Topic mixture and\ndominant topic\nfor every article", col_lda),
  box("m_bert", c3$xmin, c3$xmax, 0.88, 1.40,
      "UMAP: 5-d, 30 neighbors\nHDBSCAN: min. size 25\n(6 configs compared)", col_bert),
  box("o_bert", c3$xmin, c3$xmax, 0.10, 0.60,
      "c-TF-IDF keywords\n70 topics + outliers\n(18% unassigned)", col_bert),

  # 4. Evaluation (shared)
  box("e1", c4$xmin + inset, c4$xmax - inset, 2.70, 3.18, "Coherence (c_v) and\nkeyword diversity"),
  box("e2", c4$xmin + inset, c4$xmax - inset, 2.10, 2.58, "Seed stability\n(ARI, seeds 7 and 21)"),
  box("e3", c4$xmin + inset, c4$xmax - inset, 1.50, 1.98, "Topic overlap\n(Jaccard, shared articles)"),
  box("e4", c4$xmin + inset, c4$xmax - inset, 0.80, 1.38,
      "Human review of labels\n100 articles, ordinal\nmixed model"),
  box("e5", c4$xmin + inset, c4$xmax - inset, 0.10, 0.68,
      "Robustness: configs,\n2016-2018 subset,\n80/20 split"),

  # 5. Interpretation (shared)
  box("i1", c5$xmin + inset, c5$xmax - inset, 2.62, 3.18, "Interpretive labels\nfor all 110 topics"),
  box("i2", c5$xmin + inset, c5$xmax - inset, 1.72, 2.36,
      "Outlet comparisons\nheat maps and\npairwise topic shares"),
  box("i3", c5$xmin + inset, c5$xmax - inset, 0.10, 1.46,
      "RQ1: themes in\nAV coverage\n\nRQ2: differences\nbetween outlets\n\nRQ3: effect of\nmodel choice")
) %>%
  mutate(x = (xmin + xmax) / 2, y = (ymin + ymax) / 2)

edge <- function(id, side) {
  b <- boxes[boxes$id == id, ]
  switch(side,
         top    = c(b$x, b$ymax), bottom = c(b$x, b$ymin),
         left   = c(b$xmin, b$y), right  = c(b$xmax, b$y))
}
arw <- function(from, to, linetype = "solid") {
  tibble(x = from[1], y = from[2], xend = to[1], yend = to[2], linetype = linetype)
}

# Arrows 
split_x <- 1.33   
join_x  <- 4.36   

arrows <- bind_rows(
  arw(edge("d1", "bottom"), edge("d2", "top")),
  arw(edge("d2", "bottom"), edge("d3", "top")),
  arw(edge("d3", "bottom"), edge("d4", "top"), "dashed"),
  arw(c(split_x, edge("p_lda", "left")[2]),  edge("p_lda", "left")),
  arw(c(split_x, edge("p_bert", "left")[2]), edge("p_bert", "left")),
  arw(c(edge("p_lda", "right")[1],  edge("m_lda", "left")[2]),  edge("m_lda", "left")),
  arw(c(edge("p_bert", "right")[1], edge("m_bert", "left")[2]), edge("m_bert", "left")),
  arw(edge("m_lda", "bottom"),  edge("o_lda", "top")),
  arw(edge("m_bert", "bottom"), edge("o_bert", "top")),
  arw(c(join_x, 1.68), c(4.40, 1.68)),                 # into evaluation panel
  arw(c(5.80, 1.68), c(5.90, 1.68)),                   # into interpretation panel
  arw(edge("i1", "bottom"), edge("i2", "top")),
  arw(edge("i2", "bottom"), edge("i3", "top"))
)

# Connector lines (no arrowheads): split and join
connectors <- tribble(
  ~x,                       ~y,                         ~xend,    ~yend,
  edge("d3", "right")[1],   edge("d3", "right")[2],     split_x,  edge("d3", "right")[2],
  split_x,                  edge("p_bert", "left")[2],  split_x,  edge("p_lda", "left")[2],
  edge("o_lda", "right")[1], edge("o_lda", "right")[2], join_x,   edge("o_lda", "right")[2],
  edge("o_bert", "right")[1], edge("o_bert", "right")[2], join_x, edge("o_bert", "right")[2],
  join_x,                   edge("o_bert", "right")[2], join_x,   edge("o_lda", "right")[2]
)

# Plot 
arrow_head <- arrow(length = unit(0.055, "in"), type = "closed")

workflow <- ggplot() +
  geom_rect(data = bands, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
            fill = bands$fill, colour = NA) +
  geom_text(data = lane_labels, aes(x, y, label = label), colour = lane_labels$colour,
            hjust = 0, fontface = "bold", size = 6 / .pt) +
  geom_segment(data = connectors, aes(x, y, xend = xend, yend = yend),
               colour = col_share, linewidth = 0.35) +
  geom_segment(data = arrows, aes(x, y, xend = xend, yend = yend, linetype = linetype),
               colour = col_share, linewidth = 0.35, arrow = arrow_head) +
  geom_rect(data = boxes, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax,
                              linetype = linetype),
            fill = boxes$fill, colour = boxes$colour, linewidth = 0.4) +
  geom_text(data = boxes, aes(x, y, label = label),
            size = txt_pt / .pt, lineheight = 0.95, colour = "black") +
  geom_text(data = cols, aes(x, 3.56, label = stage),
            fontface = "bold", size = hdr_pt / .pt) +
  scale_linetype_identity() +
  coord_fixed(xlim = c(0, 7.2), ylim = c(0, 3.7), expand = FALSE) +
  theme_void()

ggsave("workflow.pdf", workflow, width = 7.2, height = 3.7)
