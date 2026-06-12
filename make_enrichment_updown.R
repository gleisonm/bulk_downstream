#!/usr/bin/env Rscript
# Regenera as figuras de enriquecimento separadas por direção (up/down) para os slides.
# Replica o contraste viral (V+ vs V-, Visit 1a) usado no asthma_analysis.qmd.
suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
  library(DESeq2)
  library(clusterProfiler)
  library(org.Hs.eg.db)
  library(cowplot)
})
options(stringsAsFactors = FALSE)
set.seed(42)
dir.create("slides_figs", showWarnings = FALSE)

# ---- Importação e alinhamento (idêntico ao .qmd) ----
meta <- read.csv("GSE115823/metadata_parsed_robust.csv")
counts_raw <- read.csv("GSE115823/GSE115823_raw_counts_blood_muppits511.txt.gz",
                       header = TRUE, row.names = 1, check.names = FALSE)
common_samples <- intersect(colnames(counts_raw), meta$title)
counts <- counts_raw[, common_samples, drop = FALSE]
meta <- meta %>% filter(title %in% common_samples) %>%
  arrange(match(title, colnames(counts)))
stopifnot(all(meta$title == colnames(counts)))

# ---- Subset Visit 1a (idêntico ao .qmd) ----
meta_1a <- meta %>%
  filter(used_in_analysis == "Yes", analysis.visit == "Visit 1a") %>%
  mutate(
    case.or.control.status.event = factor(case.or.control.status.event, levels = c("Control", "Case")),
    viral.type.at.visit = factor(viral.type.at.visit, levels = c("Non-viral", "Viral")),
    Sex = factor(Sex),
    age_c = as.numeric(scale(age.in.years))
  )
counts_1a <- counts[, meta_1a$title]

# ---- DESeq2: contraste viral ----
dds_virus <- DESeqDataSetFromMatrix(counts_1a, meta_1a, ~ age_c + Sex + viral.type.at.visit)
dds_virus <- dds_virus[rowSums(counts(dds_virus)) >= 10, ]
dds_virus <- DESeq(dds_virus)
res_vir <- results(dds_virus, contrast = c("viral.type.at.visit", "Viral", "Non-viral"))

res_vir_tbl <- as.data.frame(res_vir) %>%
  tibble::rownames_to_column("gene") %>%
  mutate(ensembl_id = sub("\\..*$", "", gene))

gene_symbols <- AnnotationDbi::select(org.Hs.eg.db,
  keys = res_vir_tbl$ensembl_id, columns = c("ENSEMBL", "SYMBOL"), keytype = "ENSEMBL")
gene_symbols <- gene_symbols[!duplicated(gene_symbols$ENSEMBL), ]
res_vir_tbl <- res_vir_tbl %>%
  left_join(gene_symbols, by = c("ensembl_id" = "ENSEMBL")) %>%
  arrange(padj)

message("Viral DEGs (padj<0.05 & |LFC|>0.5): ",
        sum(res_vir_tbl$padj < 0.05 & abs(res_vir_tbl$log2FoldChange) > 0.5, na.rm = TRUE))

# ---- ORA por direção ----
up_genes <- res_vir_tbl %>% filter(padj < 0.05, log2FoldChange >  0.5) %>% pull(ensembl_id) %>% unique()
dn_genes <- res_vir_tbl %>% filter(padj < 0.05, log2FoldChange < -0.5) %>% pull(ensembl_id) %>% unique()
message("Up: ", length(up_genes), " | Down: ", length(dn_genes))

run_ora <- function(ens) {
  if (length(ens) < 5) return(NULL)
  ez <- bitr(ens, fromType = "ENSEMBL", toType = "ENTREZID", OrgDb = org.Hs.eg.db)
  tryCatch(enrichGO(ez$ENTREZID, OrgDb = org.Hs.eg.db, ont = "BP",
                    pAdjustMethod = "BH", readable = TRUE),
           error = function(e) { message("ORA falhou: ", conditionMessage(e)); NULL })
}
ego_up <- run_ora(up_genes)
ego_dn <- run_ora(dn_genes)

ora_panel <- function(ego, titulo, fill_hi, fill_lo) {
  if (is.null(ego) || nrow(as.data.frame(ego)) == 0)
    return(ggplot() + theme_void() +
             labs(title = titulo, subtitle = "Nenhuma via significativa"))
  d <- as.data.frame(ego) %>% arrange(p.adjust) %>% slice_head(n = 10) %>%
    mutate(GeneRatio = sapply(strsplit(GeneRatio, "/"), function(x) as.numeric(x[1]) / as.numeric(x[2])),
           Description = factor(Description, levels = rev(Description)))
  ggplot(d, aes(x = GeneRatio, y = Description, size = Count, color = p.adjust)) +
    geom_point() +
    scale_color_gradient(low = fill_hi, high = fill_lo) +
    theme_bw(base_size = 12) +
    labs(title = titulo, y = NULL)
}

p_up <- ora_panel(ego_up, "Up-regulados (V+ > V-)", "#B2182B", "#F4A582")
p_dn <- ora_panel(ego_dn, "Down-regulados (V+ < V-)", "#2166AC", "#92C5DE")

ggsave("slides_figs/fig_ora_updown.png",
       plot_grid(p_up, p_dn, ncol = 2, labels = NULL),
       width = 13, height = 5.6, dpi = 150, bg = "white")
message("OK -> slides_figs/fig_ora_updown.png")

# ---- GSEA dividido por sinal (ativado/suprimido) ----
rank_vec <- res_vir_tbl$stat
names(rank_vec) <- res_vir_tbl$ensembl_id
rank_vec <- sort(na.omit(rank_vec), decreasing = TRUE)
ez_rank <- bitr(names(rank_vec), fromType = "ENSEMBL", toType = "ENTREZID", OrgDb = org.Hs.eg.db)
rv <- rank_vec[names(rank_vec) %in% ez_rank$ENSEMBL]
names(rv) <- ez_rank$ENTREZID[match(names(rv), ez_rank$ENSEMBL)]
rv <- tapply(rv, names(rv), mean)
rv <- sort(setNames(as.numeric(rv), names(rv)), decreasing = TRUE)

gsea <- tryCatch(
  gseGO(geneList = rv, OrgDb = org.Hs.eg.db, ont = "BP",
        pAdjustMethod = "BH", seed = TRUE, verbose = FALSE),
  error = function(e) { message("GSEA falhou: ", conditionMessage(e)); NULL })

gsea_tbl <- if (!is.null(gsea)) as.data.frame(gsea) else data.frame()
if (nrow(gsea_tbl) > 0) {
  gsea_top <- gsea_tbl %>%
    mutate(direcao = ifelse(NES > 0, "Ativado (up em V+)", "Suprimido (down em V+)")) %>%
    group_by(direcao) %>% arrange(desc(abs(NES))) %>% slice_head(n = 8) %>% ungroup() %>%
    mutate(Description = factor(Description, levels = Description[order(NES)]))

  p_gsea <- ggplot(gsea_top, aes(x = NES, y = Description, color = p.adjust, size = setSize)) +
    geom_point() +
    geom_vline(xintercept = 0, linetype = "dashed", color = "grey50") +
    facet_grid(direcao ~ ., scales = "free_y", space = "free_y") +
    scale_color_viridis_c(option = "C") +
    theme_bw(base_size = 12) +
    labs(title = "GSEA — GO BP (V+ vs V-): ativado vs suprimido", y = NULL, x = "NES")

  ggsave("slides_figs/fig_gsea_updown.png", p_gsea,
         width = 11, height = 6.2, dpi = 150, bg = "white")
  message("OK -> slides_figs/fig_gsea_updown.png  (ativados: ",
          sum(gsea_tbl$NES > 0), " | suprimidos: ", sum(gsea_tbl$NES < 0), ")")
} else {
  message("GSEA sem vias significativas — figura não gerada.")
}
