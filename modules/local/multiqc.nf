process MULTIQC {
    tag 'project report'
    label 'process_low'

    input:
    path qc_files

    output:
    path 'multiqc_report.html', emit: report
    path 'multiqc_report_data', emit: data

    script:
    """
    multiqc \
        --force \
        --filename multiqc_report.html \
        --outdir . \
        .
    """

    stub:
    """
    mkdir -p multiqc_report_data
    echo '<html><body>MultiQC stub report</body></html>' > multiqc_report.html
    echo '{}' > multiqc_report_data/multiqc_data.json
    """
}
