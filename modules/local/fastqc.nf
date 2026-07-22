process FASTQC {
    tag "${meta.id}"
    label 'process_low'

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path('*_fastqc.zip'), emit: archives
    tuple val(meta), path('*_fastqc.html'), emit: reports

    script:
    """
    fastqc \
        --threads ${task.cpus} \
        --quiet \
        --outdir . \
        ${reads.join(' ')}
    """

    stub:
    def prefixes = reads.collect { read -> read.name.replaceFirst(/\.(fastq|fq)(\.gz)?$/, '') }
    def outputs = prefixes.collectMany { prefix -> ["${prefix}_fastqc.zip", "${prefix}_fastqc.html"] }
    """
    touch ${outputs.join(' ')}
    """
}
