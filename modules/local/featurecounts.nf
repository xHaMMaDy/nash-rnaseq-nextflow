process FEATURECOUNTS {
    tag 'all samples'
    label 'process_medium'

    input:
    path bams
    path gtf

    output:
    path 'gene_counts.tsv', emit: counts
    path 'gene_counts.tsv.summary', emit: summary

    script:
    """
    featureCounts \
        -T ${task.cpus} \
        -p \
        --countReadPairs \
        -B \
        -C \
        -s ${params.strandedness} \
        -t exon \
        -g gene_id \
        -a ${gtf} \
        -o gene_counts.tsv \
        ${bams.join(' ')}
    """

    stub:
    """
    printf '# Program: featureCounts\nGeneid\tChr\tStart\tEnd\tStrand\tLength' > gene_counts.tsv
    for bam in ${bams.join(' ')}; do printf '\t%s' "\$bam" >> gene_counts.tsv; done
    printf '\nGENE1\tchrTest\t1\t500\t+\t500' >> gene_counts.tsv
    for bam in ${bams.join(' ')}; do printf '\t10' >> gene_counts.tsv; done
    printf '\n' >> gene_counts.tsv
    printf 'Status' > gene_counts.tsv.summary
    for bam in ${bams.join(' ')}; do printf '\t%s' "\$bam" >> gene_counts.tsv.summary; done
    printf '\nAssigned' >> gene_counts.tsv.summary
    for bam in ${bams.join(' ')}; do printf '\t10' >> gene_counts.tsv.summary; done
    printf '\n' >> gene_counts.tsv.summary
    """
}
