#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_dir"

python3 tests/generate_test_data.py

case "$repo_dir" in
    */nash-rnaseq-nextflow) ;;
    *) echo "Refusing to clean unexpected directory: $repo_dir" >&2; exit 1 ;;
esac
rm -rf -- "$repo_dir/results-test" "$repo_dir/work"
rm -f -- "$repo_dir"/.nextflow.log*

nextflow run . -profile test

required_outputs=(
    results-test/counts/gene_counts.tsv
    results-test/differential_expression/deseq2_results.tsv
    results-test/differential_expression/normalized_counts.tsv
    results-test/differential_expression/volcano_plot.pdf
    results-test/differential_expression/pca_plot.pdf
    results-test/differential_expression/heatmap.pdf
    results-test/multiqc/multiqc_report.html
    results-test/pipeline_info/execution_trace.txt
)

for output in "${required_outputs[@]}"; do
    if [[ ! -s "$output" ]]; then
        echo "Missing or empty test output: $output" >&2
        exit 1
    fi
done

grep -q $'gene_id\tbaseMean\tlog2FoldChange' \
    results-test/differential_expression/deseq2_results.tsv

echo "All end-to-end checks passed."
