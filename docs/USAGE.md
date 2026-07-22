# Usage

## Prerequisites

- A POSIX environment such as Linux, macOS, or Ubuntu under WSL
- Java 17 or later
- Nextflow 26.04 or later
- FastQC 0.12 or later
- fastp
- HISAT2
- SAMtools
- Subread/featureCounts
- MultiQC
- R with DESeq2 and ggplot2

The current release uses native executables and does not pull containers or Conda environments.

## Input samplesheet

Supply a CSV file with exactly one row per biological sample:

| Column | Meaning |
|---|---|
| `sample` | Unique identifier containing letters, numbers, `.`, `_`, or `-` |
| `condition` | Experimental group; must include the configured control and case |
| `fastq_1` | Path to mate 1 |
| `fastq_2` | Path to mate 2 |

Paths may be absolute or relative to the directory from which Nextflow is launched.

## Parameters

| Parameter | Default | Description |
|---|---:|---|
| `--input` | required | CSV samplesheet |
| `--fasta` | required | Reference FASTA |
| `--gtf` | required | Matching gene annotation |
| `--outdir` | `results` | Published results directory |
| `--control` | `Normal` | DESeq2 reference level |
| `--case` | `NASH` | DESeq2 numerator level |
| `--strandedness` | `0` | featureCounts mode: 0 unstranded, 1 forward, 2 reverse |
| `--min_read_length` | `30` | Minimum length retained by fastp |
| `--min_count` | `10` | Minimum total gene count before DESeq2 |
| `--max_cpus` | `4` | Local CPU ceiling |
| `--max_memory` | `12.GB` | Local memory ceiling |

## Tiny end-to-end test

```bash
python3 tests/generate_test_data.py
nextflow run . -profile test
```

The generated fixture is measured in kilobytes and is safe to delete after testing.

## Recovered chromosome 22 data

The helper below creates a samplesheet from the existing six-run archive without copying any FASTQ files:

```bash
bash scripts/build_recovered_samplesheet.sh \
  /path/to/recovered-project \
  samplesheet.recovered.csv
```

Run with the recovered GRCh38 chromosome 22 reference:

```bash
nextflow run . -profile recovered_chr22 \
  --input samplesheet.recovered.csv \
  --fasta /path/to/recovered-project/SRR26823429/sample_data/genome.fa \
  --gtf /path/to/recovered-project/SRR26823429/sample_data/genome.fa.gtf
```

This command may generate large BAM and work files because it processes the complete recovered reads. It is intentionally not part of CI and should only be launched after checking available storage.

## Resume and inspect

Nextflow caches completed tasks:

```bash
nextflow run . -profile test -resume
```

Execution trace, timeline, DAG, and report files are written under `pipeline_info` inside the selected output directory.

## Cleaning

After confirming published results, remove cached work through Nextflow rather than deleting arbitrary directories:

```bash
nextflow clean -f
```

Never point cleanup commands at the recovered raw-data directory.
