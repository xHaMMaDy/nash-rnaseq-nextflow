#!/usr/bin/env Rscript

suppressPackageStartupMessages({
    library(DESeq2)
    library(ggplot2)
})

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 5) {
    stop(
        "Usage: run_deseq2.R <featurecounts.tsv> <samplesheet.csv> ",
        "<control> <case> <min_count>"
    )
}

counts_path <- args[[1]]
samplesheet_path <- args[[2]]
control_level <- args[[3]]
case_level <- args[[4]]
min_count <- as.integer(args[[5]])

counts_table <- read.delim(
    counts_path,
    comment.char = "#",
    check.names = FALSE,
    stringsAsFactors = FALSE
)

annotation_columns <- c("Geneid", "Chr", "Start", "End", "Strand", "Length")
missing_annotation <- setdiff(annotation_columns, colnames(counts_table))
if (length(missing_annotation) > 0) {
    stop("Invalid featureCounts table; missing: ", paste(missing_annotation, collapse = ", "))
}

count_columns <- setdiff(colnames(counts_table), annotation_columns)
if (length(count_columns) < 2) {
    stop("At least two sample count columns are required")
}

count_matrix <- as.matrix(counts_table[, count_columns, drop = FALSE])
storage.mode(count_matrix) <- "integer"
rownames(count_matrix) <- counts_table$Geneid

clean_sample_name <- function(value) {
    value <- basename(value)
    sub("\\.sorted\\.bam$", "", value)
}
colnames(count_matrix) <- vapply(count_columns, clean_sample_name, character(1))

metadata <- read.csv(samplesheet_path, stringsAsFactors = FALSE, check.names = FALSE)
required_metadata <- c("sample", "condition")
missing_metadata <- setdiff(required_metadata, colnames(metadata))
if (length(missing_metadata) > 0) {
    stop("Samplesheet is missing: ", paste(missing_metadata, collapse = ", "))
}
if (anyDuplicated(metadata$sample)) {
    stop("Samplesheet contains duplicate sample IDs")
}

missing_samples <- setdiff(colnames(count_matrix), metadata$sample)
if (length(missing_samples) > 0) {
    stop("No samplesheet metadata for: ", paste(missing_samples, collapse = ", "))
}

metadata <- metadata[match(colnames(count_matrix), metadata$sample), , drop = FALSE]
rownames(metadata) <- metadata$sample
if (!all(c(control_level, case_level) %in% metadata$condition)) {
    stop("Both contrast levels must exist in the samplesheet: ", control_level, ", ", case_level)
}
metadata$condition <- relevel(factor(metadata$condition), ref = control_level)

keep <- rowSums(count_matrix) >= min_count
if (!any(keep)) {
    stop("No genes passed the minimum total count threshold of ", min_count)
}
count_matrix <- count_matrix[keep, , drop = FALSE]

dds <- DESeqDataSetFromMatrix(
    countData = count_matrix,
    colData = metadata,
    design = ~ condition
)

fit_deseq <- function(dataset) {
    fitted <- tryCatch(
        DESeq(dataset, fitType = "parametric", quiet = TRUE),
        error = function(error) NULL
    )
    if (is.null(fitted)) {
        fitted <- tryCatch(
            DESeq(dataset, fitType = "mean", quiet = TRUE),
            error = function(error) NULL
        )
    }
    if (is.null(fitted)) {
        dataset <- estimateSizeFactors(dataset)
        dataset <- estimateDispersionsGeneEst(dataset)
        dispersions(dataset) <- mcols(dataset)$dispGeneEst
        fitted <- nbinomWaldTest(dataset)
    }
    fitted
}

dds <- fit_deseq(dds)
result <- results(
    dds,
    contrast = c("condition", case_level, control_level),
    alpha = 0.05
)
result <- result[order(result$padj, na.last = TRUE), ]

result_table <- as.data.frame(result)
result_table$gene_id <- rownames(result_table)
result_table <- result_table[, c("gene_id", setdiff(colnames(result_table), "gene_id"))]
write.table(
    result_table,
    file = "deseq2_results.tsv",
    sep = "\t",
    quote = FALSE,
    row.names = FALSE
)

normalized <- counts(dds, normalized = TRUE)
normalized_table <- data.frame(gene_id = rownames(normalized), normalized, check.names = FALSE)
write.table(
    normalized_table,
    file = "normalized_counts.tsv",
    sep = "\t",
    quote = FALSE,
    row.names = FALSE
)

plot_table <- result_table
plot_table$significant <- !is.na(plot_table$padj) &
    plot_table$padj < 0.05 &
    abs(plot_table$log2FoldChange) >= 1
plot_table$minus_log10_padj <- -log10(pmax(plot_table$padj, .Machine$double.xmin, na.rm = TRUE))

volcano <- ggplot(plot_table, aes(x = log2FoldChange, y = minus_log10_padj)) +
    geom_point(aes(color = significant), alpha = 0.75, size = 1.8) +
    scale_color_manual(values = c(`FALSE` = "grey65", `TRUE` = "#b2182b")) +
    geom_vline(xintercept = c(-1, 1), linetype = "dashed", color = "grey45") +
    geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "grey45") +
    labs(
        title = paste(case_level, "versus", control_level),
        x = "log2 fold change",
        y = "-log10 adjusted p-value",
        color = "Significant"
    ) +
    theme_minimal(base_size = 11)
ggsave("volcano_plot.pdf", volcano, width = 7, height = 5)

log_counts <- log2(normalized + 1)
pca_matrix <- log_counts
pca_method <- "log2 normalized counts"
if (nrow(dds) >= 500) {
    transformed <- tryCatch(
        varianceStabilizingTransformation(dds, blind = TRUE),
        error = function(error) NULL
    )
    if (!is.null(transformed)) {
        pca_matrix <- assay(transformed)
        pca_method <- "variance-stabilized counts"
    }
}

pca_fit <- prcomp(t(pca_matrix), center = TRUE, scale. = FALSE)
percent_variance <- round(100 * (pca_fit$sdev^2 / sum(pca_fit$sdev^2)))
pca_data <- data.frame(
    name = rownames(pca_fit$x),
    PC1 = pca_fit$x[, 1],
    PC2 = pca_fit$x[, 2],
    condition = metadata[rownames(pca_fit$x), "condition"]
)
pca <- ggplot(pca_data, aes(x = PC1, y = PC2, color = condition, label = name)) +
    geom_point(size = 3) +
    geom_text(vjust = -0.8, size = 3) +
    labs(
        title = paste("PCA of", pca_method),
        x = paste0("PC1: ", percent_variance[[1]], "% variance"),
        y = paste0("PC2: ", percent_variance[[2]], "% variance")
    ) +
    theme_minimal(base_size = 11)
ggsave("pca_plot.pdf", pca, width = 7, height = 5)

gene_variance <- apply(log_counts, 1, var)
top_genes <- head(order(gene_variance, decreasing = TRUE), 25)
heatmap_matrix <- log_counts[top_genes, , drop = FALSE]
heatmap_matrix <- t(scale(t(heatmap_matrix)))
heatmap_matrix[is.na(heatmap_matrix)] <- 0
condition_colors <- setNames(c("#2166ac", "#b2182b"), c(control_level, case_level))

pdf("heatmap.pdf", width = 8, height = 7)
heatmap(
    heatmap_matrix,
    Colv = NA,
    scale = "none",
    col = colorRampPalette(c("#2166ac", "white", "#b2182b"))(100),
    ColSideColors = condition_colors[as.character(metadata$condition)],
    margins = c(8, 8),
    main = "Most variable genes"
)
legend(
    "topright",
    legend = names(condition_colors),
    fill = condition_colors,
    border = NA,
    bty = "n"
)
dev.off()

sink("deseq2_session_info.txt")
sessionInfo()
sink()
