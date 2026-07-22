#!/usr/bin/env bash
set -euo pipefail

data_root="${1:?Usage: build_recovered_samplesheet.sh DATA_ROOT [OUTPUT_CSV]}"
output="${2:-samplesheet.recovered.csv}"

declare -A conditions=(
    [SRR26823429]=Normal
    [SRR26823430]=Normal
    [SRR26823431]=Normal
    [SRR26823433]=NASH
    [SRR26823434]=NASH
    [SRR26823435]=NASH
)

printf 'sample,condition,fastq_1,fastq_2\n' > "$output"
for run in SRR26823429 SRR26823430 SRR26823431 SRR26823433 SRR26823434 SRR26823435; do
    read1="${data_root}/${run}/fqData/${run}_1.fastq.gz"
    read2="${data_root}/${run}/fqData/${run}_2.fastq.gz"
    [[ -f "$read1" ]] || { echo "Missing $read1" >&2; exit 1; }
    [[ -f "$read2" ]] || { echo "Missing $read2" >&2; exit 1; }
    printf '%s,%s,%s,%s\n' "$run" "${conditions[$run]}" "$read1" "$read2" >> "$output"
done

echo "Wrote $output"
