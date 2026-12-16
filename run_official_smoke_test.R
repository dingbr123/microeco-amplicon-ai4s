#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) {
  normalizePath(args[[1]], mustWork = FALSE)
} else {
  file.path(getwd(), "microeco-smoke-test")
}

if (!requireNamespace("microeco", quietly = TRUE)) {
  stop('microeco is not installed. Run install.packages("microeco") first.', call. = FALSE)
}
if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop('ggplot2 is not installed. Run install.packages("ggplot2") first.', call. = FALSE)
}

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "objects"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "tables", "basic"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "tables", "taxa_abund"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "tables", "alpha_diversity"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "tables", "beta_diversity"), recursive = TRUE, showWarnings = FALSE)

library(microeco)
library(magrittr)
library(ggplot2)

set.seed(123)
theme_set(theme_bw())

data(sample_info_16S)
data(otu_table_16S)
data(taxonomy_table_16S)
data(phylo_tree_16S)
data(env_data_16S)

taxonomy_table_16S %<>% tidy_taxonomy

mt <- microtable$new(
  sample_table = sample_info_16S,
  otu_table = otu_table_16S,
  tax_table = taxonomy_table_16S,
  phylo_tree = phylo_tree_16S
)
mt_raw <- clone(mt)

mt$tax_table %<>% base::subset(Kingdom == "k__Archaea" | Kingdom == "k__Bacteria")
mt$filter_pollution(taxa = c("mitochondria", "chloroplast"))
mt$tidy_dataset()
mt$save_table(dirpath = file.path(out_dir, "tables", "basic"), sep = ",")

mt$cal_abund()
mt$save_abund(dirpath = file.path(out_dir, "tables", "taxa_abund"))

mt_rarefied <- clone(mt)
mt_rarefied$rarefy_samples(sample.size = 10000)
mt_rarefied$cal_alphadiv(PD = FALSE)
mt_rarefied$save_alphadiv(dirpath = file.path(out_dir, "tables", "alpha_diversity"))

mt_rarefied$cal_betadiv(unifrac = FALSE)
mt_rarefied$save_betadiv(dirpath = file.path(out_dir, "tables", "beta_diversity"))

t_abund <- trans_abund$new(dataset = mt, taxrank = "Phylum", ntaxa = 8)
p_abund <- t_abund$plot_bar(
  others_color = "grey70",
  facet = "Group",
  xtext_keep = FALSE,
  legend_text_italic = FALSE
)
ggsave(
  filename = file.path(out_dir, "figures", "phylum_composition.png"),
  plot = p_abund,
  width = 9,
  height = 6,
  dpi = 300
)

t_alpha <- trans_alpha$new(dataset = mt_rarefied, group = "Group")
suppressWarnings(t_alpha$cal_diff(method = "KW"))
write.csv(
  t_alpha$res_diff,
  file.path(out_dir, "tables", "alpha_kw.csv"),
  row.names = FALSE
)
p_alpha <- t_alpha$plot_alpha(plot_type = "errorbar", measure = "Shannon")
ggsave(
  filename = file.path(out_dir, "figures", "alpha_shannon.png"),
  plot = p_alpha,
  width = 7,
  height = 5,
  dpi = 300
)

t_beta <- trans_beta$new(
  dataset = mt_rarefied,
  group = "Group",
  measure = "bray"
)
t_beta$cal_ordination(method = "PCoA")
p_beta <- t_beta$plot_ordination(
  plot_color = "Group",
  plot_shape = "Group",
  plot_type = c("point", "ellipse")
)
ggsave(
  filename = file.path(out_dir, "figures", "pcoa_bray.png"),
  plot = p_beta,
  width = 7,
  height = 5,
  dpi = 300
)

t_beta$cal_manova(manova_all = TRUE)
write.csv(
  t_beta$res_manova,
  file.path(out_dir, "tables", "permanova.csv"),
  row.names = FALSE
)
t_beta$cal_betadisper()
capture.output(
  t_beta$res_betadisper,
  file = file.path(out_dir, "tables", "permdips.txt")
)
saveRDS(
  t_beta$res_betadisper,
  file.path(out_dir, "objects", "betadisper-test.rds")
)

t_diff <- trans_diff$new(
  dataset = mt,
  method = "wilcox",
  group = "Group",
  taxa_level = "Genus",
  filter_thres = 0.001
)
write.csv(
  t_diff$res_diff,
  file.path(out_dir, "tables", "genus_wilcox.csv"),
  row.names = FALSE
)
p_diff <- t_diff$plot_diff_bar(use_number = 1:20)
ggsave(
  filename = file.path(out_dir, "figures", "genus_wilcox_bar.png"),
  plot = p_diff,
  width = 8,
  height = 7,
  dpi = 300
)

env_mt <- clone(mt_rarefied)
t_env <- trans_env$new(
  dataset = env_mt,
  add_data = env_data_16S[, 4:11]
)
t_env$cal_ordination(method = "dbRDA", use_measure = "bray")
t_env$cal_ordination_anova()
t_env$cal_ordination_envfit()
write.csv(
  t_env$res_ordination_terms,
  file.path(out_dir, "tables", "dbrda_terms.csv"),
  row.names = FALSE
)
capture.output(
  t_env$res_ordination_envfit,
  file = file.path(out_dir, "tables", "dbrda_envfit.txt")
)
t_env$trans_ordination(adjust_arrow_length = TRUE, max_perc_env = 1.5)
p_env <- t_env$plot_ordination(plot_color = "Group")
ggsave(
  filename = file.path(out_dir, "figures", "dbrda_environment.png"),
  plot = p_env,
  width = 8,
  height = 6,
  dpi = 300
)

save(
  mt_raw,
  mt,
  mt_rarefied,
  file = file.path(out_dir, "objects", "official_smoke_test.RData")
)
writeLines(
  capture.output(utils::sessionInfo()),
  file.path(out_dir, "session-info.txt")
)

cat("Official microeco smoke test completed:", out_dir, "\n")
