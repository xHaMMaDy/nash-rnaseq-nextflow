process HISAT2_ALIGN {
    tag "${meta.id}"
    label 'process_high'

    input:
    tuple val(meta), path(reads)
    path index

    output:
    tuple val(meta), path("${meta.id}.sorted.bam"), path("${meta.id}.sorted.bam.bai"), emit: bam
    tuple val(meta), path("${meta.id}.hisat2.log"), path("${meta.id}.flagstat.txt"), emit: qc

    script:
    """
    hisat2 \
        -x ${index}/genome \
        -1 ${reads[0]} \
        -2 ${reads[1]} \
        --threads ${task.cpus} \
        --no-unal \
        2> ${meta.id}.hisat2.log \
    | samtools sort \
        -@ ${task.cpus} \
        -o ${meta.id}.sorted.bam

    samtools index -@ ${task.cpus} ${meta.id}.sorted.bam
    samtools flagstat -@ ${task.cpus} ${meta.id}.sorted.bam > ${meta.id}.flagstat.txt
    """

    stub:
    """
    touch ${meta.id}.sorted.bam ${meta.id}.sorted.bam.bai
    echo '100.00% overall alignment rate' > ${meta.id}.hisat2.log
    echo '10 + 0 in total' > ${meta.id}.flagstat.txt
    """
}
