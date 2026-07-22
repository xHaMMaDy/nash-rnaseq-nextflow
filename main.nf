nextflow.enable.dsl = 2

include { RNASEQ } from './workflows/rnaseq'

workflow {
    if (!params.input) {
        error "Missing required parameter: --input"
    }
    if (!params.fasta) {
        error "Missing required parameter: --fasta"
    }
    if (!params.gtf) {
        error "Missing required parameter: --gtf"
    }

    def samplesheet = file(params.input, checkIfExists: true)
    def fasta = file(params.fasta, checkIfExists: true)
    def gtf = file(params.gtf, checkIfExists: true)

    def deseq2_script = file("${projectDir}/bin/run_deseq2.R", checkIfExists: true)

    samples_ch = channel
        .fromPath(samplesheet, checkIfExists: true)
        .splitCsv(header: true)
        .map { row ->
            def required = ['sample', 'condition', 'fastq_1', 'fastq_2']
            required.each { field ->
                if (!row[field]?.trim()) {
                    error "Samplesheet row is missing '${field}': ${row}"
                }
            }

            def sample = row.sample.trim()
            if (!(sample ==~ /[A-Za-z0-9][A-Za-z0-9_.-]*/)) {
                error "Invalid sample ID '${sample}'. Use letters, numbers, dots, dashes, and underscores only."
            }

            def meta = [
                id: sample,
                condition: row.condition.trim()
            ]
            def reads = [
                file(row.fastq_1.trim(), checkIfExists: true),
                file(row.fastq_2.trim(), checkIfExists: true)
            ]

            tuple(meta, reads)
        }

    RNASEQ(
        samples_ch,
        channel.value(fasta),
        channel.value(gtf),
        channel.value(samplesheet),
        channel.value(deseq2_script)
    )
}
