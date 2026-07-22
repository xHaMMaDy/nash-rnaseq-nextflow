process FASTP {
    tag "${meta.id}"
    label 'process_medium'

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("${meta.id}_R{1,2}.trimmed.fastq.gz"), emit: reads
    tuple val(meta), path("${meta.id}.fastp.json"), path("${meta.id}.fastp.html"), emit: reports

    script:
    """
    fastp \
        --in1 ${reads[0]} \
        --in2 ${reads[1]} \
        --out1 ${meta.id}_R1.trimmed.fastq.gz \
        --out2 ${meta.id}_R2.trimmed.fastq.gz \
        --json ${meta.id}.fastp.json \
        --html ${meta.id}.fastp.html \
        --thread ${task.cpus} \
        --detect_adapter_for_pe \
        --length_required ${params.min_read_length}
    """

    stub:
    """
    touch ${meta.id}_R1.trimmed.fastq.gz ${meta.id}_R2.trimmed.fastq.gz
    echo '{}' > ${meta.id}.fastp.json
    echo '<html><body>fastp stub</body></html>' > ${meta.id}.fastp.html
    """
}
