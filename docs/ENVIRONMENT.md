# Verified native environment

The v0.1.0 end-to-end test passed on Ubuntu 24.04 under WSL2 with:

| Component | Verified version |
|---|---|
| Java | OpenJDK 21.0.11 |
| Nextflow | 26.04.6 |
| FastQC | 0.12.1 |
| fastp | 0.23.4 |
| HISAT2 | 2.2.1 |
| SAMtools | 1.19.2 |
| featureCounts | 2.0.6 |
| MultiQC | 1.18 |
| R | 4.3.3 |
| DESeq2 | 1.42.0 |

The complete apt software download was approximately 247 MB. The generated test dataset was approximately 488 KB, and the complete published test output was approximately 33.4 MB.

No FASTQ, genome, annotation, container image, or Conda environment was downloaded for the test.
