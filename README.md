# NASH RNA-seq Nextflow

[![Nextflow CI](https://github.com/xHaMMaDy/nash-rnaseq-nextflow/actions/workflows/nextflow-ci.yml/badge.svg)](https://github.com/xHaMMaDy/nash-rnaseq-nextflow/actions/workflows/nextflow-ci.yml)
[![Nextflow](https://img.shields.io/badge/Nextflow-%E2%89%A526.04.0-23B5AF)](https://www.nextflow.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A modular Nextflow DSL2 workflow for reproducible paired-end bulk RNA-seq analysis of **Normal versus NASH** samples.

This project reconstructs and modernizes an earlier analysis of six public RNA-seq runs from [BioProject PRJNA1040226](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1040226). It replaces the original non-splice-aware BWA alignment with HISAT2 and adds deterministic test data, automated checks, explicit metadata, and reproducible differential-expression reporting.

## Workflow

```mermaid
flowchart LR
    A["Paired FASTQ"] --> B["FastQC: raw"]
    A --> C["fastp"]
    C --> D["FastQC: trimmed"]
    C --> E["HISAT2"]
    R["Reference FASTA"] --> I["HISAT2 index"]
    I --> E
    E --> F["Sorted BAM + index"]
    F --> G["featureCounts"]
    T["GTF annotation"] --> G
    G --> H["DESeq2: NASH vs Normal"]
    B --> M["MultiQC"]
    C --> M
    D --> M
    E --> M
    G --> M
```

The pipeline produces raw and trimmed QC, adapter-trimmed reads, coordinate-sorted BAM files, gene-level counts, a MultiQC report, normalized counts, differential-expression results, PCA, a volcano plot, and a heatmap.

## Quick test

Requirements: Bash, Java 17 or later, Nextflow 26.04 or later, Python 3, FastQC, fastp, HISAT2, SAMtools, Subread, MultiQC, R, DESeq2, and ggplot2.

```bash
python3 tests/generate_test_data.py
nextflow run . -profile test
```

The generator creates six tiny paired-end samples locally. No sequencing data or reference genome is downloaded.

Run the full verification script:

```bash
bash tests/run_tests.sh
```

## Run with your own data

```bash
nextflow run . \
  --input samplesheet.csv \
  --fasta reference.fa \
  --gtf annotation.gtf \
  --outdir results
```

The required samplesheet format is:

```csv
sample,condition,fastq_1,fastq_2
Normal_1,Normal,/data/Normal_1_R1.fastq.gz,/data/Normal_1_R2.fastq.gz
NASH_1,NASH,/data/NASH_1_R1.fastq.gz,/data/NASH_1_R2.fastq.gz
```

See [usage documentation](docs/USAGE.md) for all parameters, recovered-data instructions, and resource guidance. The exact locally verified tool versions are recorded in [the environment report](docs/ENVIRONMENT.md).

## Design decisions

- **DSL2 modules:** each bioinformatics task has an isolated process interface.
- **Splice-aware alignment:** HISAT2 is appropriate for RNA-seq reads; BWA is retained only in the historical record.
- **Explicit contrast:** DESeq2 reports `NASH / Normal`, so positive log2 fold change means higher expression in NASH.
- **No automatic data downloads:** users provide FASTQ, FASTA, and GTF paths.
- **Small CI fixture:** deterministic synthetic reads exercise every process without large files.
- **Native profile first:** containers are intentionally disabled in v0.1 to keep local software downloads and storage small.

## Recovered study subset

| Condition | Public runs |
|---|---|
| Normal | SRR26823429, SRR26823430, SRR26823431 |
| NASH | SRR26823433, SRR26823434, SRR26823435 |

The recovered project used the GRCh38 chromosome 22 reference subset. The original source scripts were unavailable, so this repository is a transparent reconstruction—not a claim that the historical code was recovered verbatim. Details are recorded in [the reconstruction note](docs/RECOVERED_PROJECT.md).

## Project status

Version 0.1 is designed for local execution and portfolio-grade reproducibility. The tiny test profile is the supported continuous-integration target. A complete GRCh38 run requires user-supplied reference files and substantially more compute/storage; the workflow never downloads them automatically.

## License

Released under the [MIT License](LICENSE).
