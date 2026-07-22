include { FASTQC as FASTQC_RAW }     from '../modules/local/fastqc'
include { FASTP }                    from '../modules/local/fastp'
include { FASTQC as FASTQC_TRIMMED } from '../modules/local/fastqc'
include { HISAT2_BUILD }             from '../modules/local/hisat2_build'
include { HISAT2_ALIGN }             from '../modules/local/hisat2_align'
include { FEATURECOUNTS }            from '../modules/local/featurecounts'
include { DESEQ2 }                   from '../modules/local/deseq2'
include { MULTIQC }                  from '../modules/local/multiqc'

workflow RNASEQ {
    take:
    samples
    fasta
    gtf
    samplesheet
    deseq2_script

    main:
    FASTQC_RAW(samples)
    FASTP(samples)
    FASTQC_TRIMMED(FASTP.out.reads)

    HISAT2_BUILD(fasta)
    HISAT2_ALIGN(FASTP.out.reads, HISAT2_BUILD.out.index)

    bam_files = HISAT2_ALIGN.out.bam
        .map { _meta, bam, _bai -> bam }
        .collect()
    FEATURECOUNTS(bam_files, gtf)
    DESEQ2(FEATURECOUNTS.out.counts, samplesheet, deseq2_script)

    raw_fastqc_files = FASTQC_RAW.out.archives
        .map { _meta, archives -> archives }
        .flatten()
    trimmed_fastqc_files = FASTQC_TRIMMED.out.archives
        .map { _meta, archives -> archives }
        .flatten()
    fastp_files = FASTP.out.reports
        .map { _meta, json, html -> [json, html] }
        .flatten()
    alignment_files = HISAT2_ALIGN.out.qc
        .map { _meta, log, flagstat -> [log, flagstat] }
        .flatten()

    multiqc_inputs = raw_fastqc_files
        .mix(trimmed_fastqc_files, fastp_files, alignment_files, FEATURECOUNTS.out.summary)
        .collect()
    MULTIQC(multiqc_inputs)

    emit:
    counts = FEATURECOUNTS.out.counts
    differential_expression = DESEQ2.out.results
    report = MULTIQC.out.report
}
