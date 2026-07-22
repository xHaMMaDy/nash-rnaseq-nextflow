process HISAT2_BUILD {
    tag "${fasta.simpleName}"
    label 'process_medium'

    input:
    path fasta

    output:
    path 'hisat2_index', emit: index

    script:
    """
    mkdir -p hisat2_index
    hisat2-build \
        --threads ${task.cpus} \
        ${fasta} \
        hisat2_index/genome
    """

    stub:
    """
    mkdir -p hisat2_index
    touch hisat2_index/genome.{1,2,3,4,5,6,7,8}.ht2
    """
}
