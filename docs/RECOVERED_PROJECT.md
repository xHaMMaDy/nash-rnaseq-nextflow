# Recovered project and reconstruction scope

## Provenance

The local archive corresponds to six paired-end human RNA-seq runs from [PRJNA1040226](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1040226), titled *Alternative splicing in human metabolic liver disease*.

| Run | Recovered label | Condition |
|---|---|---|
| SRR26823429 | Normal_8 | Normal |
| SRR26823430 | Normal_7 | Normal |
| SRR26823431 | Normal_6 | Normal |
| SRR26823433 | NASH_2 | NASH |
| SRR26823434 | NASH_12 | NASH |
| SRR26823435 | NASH_10 | NASH |

The archive contains 12 raw FASTQs, 12 trimmed FASTQs, six BAMs and indexes, per-sample FastQC/MultiQC reports, a featureCounts matrix, normalized counts, DESeq2 results, a volcano plot, and a heatmap. Its reference header identifies chromosome 22 from GRCh38.

## What could not be recovered

The original Bash and R source scripts were not present. Tool output and embedded command metadata show a historical chain using Trimmomatic, BWA, SAMtools, featureCounts, and DESeq2, but do not fully establish every original parameter or the factor-reference order used by the missing DESeq2 script.

## Reconstruction policy

This repository therefore makes deliberate, documented choices:

1. Use HISAT2 for splice-aware alignment.
2. Count exon-overlapping paired fragments by `gene_id` with featureCounts.
3. Define the DESeq2 contrast explicitly as NASH versus Normal.
4. Keep the original archive read-only and outside Git.
5. Test with deterministic synthetic reads rather than redistributing human FASTQs.

Results from the reconstructed workflow should not be expected to numerically match the historical BWA-derived table. That difference is scientific transparency, not a regression.
