process DESEQ2 {
    tag "${params.case} vs ${params.control}"
    label 'process_low'

    input:
    path counts
    path samplesheet
    path deseq2_script

    output:
    path 'deseq2_results.tsv', emit: results
    path 'normalized_counts.tsv', emit: normalized_counts
    path 'volcano_plot.pdf', emit: volcano
    path 'pca_plot.pdf', emit: pca
    path 'heatmap.pdf', emit: heatmap
    path 'deseq2_session_info.txt', emit: session_info

    script:
    """
    Rscript ${deseq2_script} \
        ${counts} \
        ${samplesheet} \
        ${params.control} \
        ${params.case} \
        ${params.min_count}
    """

    stub:
    """
    printf 'gene_id\tbaseMean\tlog2FoldChange\tlfcSE\tstat\tpvalue\tpadj\n' > deseq2_results.tsv
    printf 'gene_id\n' > normalized_counts.tsv
    touch volcano_plot.pdf pca_plot.pdf heatmap.pdf
    echo 'DESeq2 stub run' > deseq2_session_info.txt
    """
}
