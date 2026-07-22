#!/usr/bin/env python3
"""Generate a deterministic, tiny paired-end RNA-seq dataset for CI."""

from __future__ import annotations

import csv
import random
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "tests" / "data"
READS = DATA / "reads"
RANDOM_SEED = 20260722
READ_LENGTH = 75


def reverse_complement(sequence: str) -> str:
    return sequence.translate(str.maketrans("ACGT", "TGCA"))[::-1]


def write_fastq_record(handle, name: str, sequence: str, mate: int) -> None:
    quality = "I" * len(sequence)
    handle.write(f"@{name}/{mate}\n{sequence}\n+\n{quality}\n")


def main() -> None:
    random.seed(RANDOM_SEED)
    READS.mkdir(parents=True, exist_ok=True)

    reference = "".join(random.choice("ACGT") for _ in range(12_000))
    (DATA / "reference.fa").write_text(
        ">chrTest synthetic_reference\n"
        + "\n".join(reference[index : index + 80] for index in range(0, len(reference), 80))
        + "\n",
        encoding="utf-8",
    )

    genes: list[tuple[str, int, int]] = []
    with (DATA / "annotation.gtf").open("w", encoding="utf-8", newline="") as gtf:
        for index in range(10):
            gene_id = f"GENE{index + 1:02d}"
            start = 501 + index * 1_100
            end = start + 599
            genes.append((gene_id, start, end))
            attributes = f'gene_id "{gene_id}"; gene_name "{gene_id}";'
            gtf.write(f"chrTest\tsynthetic\tgene\t{start}\t{end}\t.\t+\t.\t{attributes}\n")
            gtf.write(f"chrTest\tsynthetic\texon\t{start}\t{end}\t.\t+\t.\t{attributes}\n")

    base_counts = {
        "Normal": [12, 34, 20, 18, 25, 22, 15, 28, 19, 24],
        "NASH": [38, 11, 21, 19, 24, 23, 16, 27, 20, 25],
    }
    replicate_offsets = [-2, 0, 2]
    rows: list[dict[str, str]] = []

    for condition in ("Normal", "NASH"):
        for replicate, offset in enumerate(replicate_offsets, start=1):
            sample = f"{condition}_{replicate}"
            read1_path = READS / f"{sample}_R1.fastq"
            read2_path = READS / f"{sample}_R2.fastq"

            with read1_path.open("w", encoding="utf-8") as read1, read2_path.open(
                "w", encoding="utf-8"
            ) as read2:
                record = 0
                for gene_index, (_, gene_start, _) in enumerate(genes):
                    pair_count = max(4, base_counts[condition][gene_index] + offset)
                    for pair_index in range(pair_count):
                        fragment_start = (
                            gene_start
                            - 1
                            + 25
                            + ((pair_index * 7 + replicate * 13) % 260)
                        )
                        mate1 = reference[fragment_start : fragment_start + READ_LENGTH]
                        mate2_template = reference[
                            fragment_start + 200 : fragment_start + 200 + READ_LENGTH
                        ]
                        mate2 = reverse_complement(mate2_template)
                        record += 1
                        read_name = f"{sample}_{record:05d}"
                        write_fastq_record(read1, read_name, mate1, 1)
                        write_fastq_record(read2, read_name, mate2, 2)

            rows.append(
                {
                    "sample": sample,
                    "condition": condition,
                    "fastq_1": read1_path.relative_to(ROOT).as_posix(),
                    "fastq_2": read2_path.relative_to(ROOT).as_posix(),
                }
            )

    with (DATA / "samplesheet.csv").open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(
            handle,
            fieldnames=["sample", "condition", "fastq_1", "fastq_2"],
        )
        writer.writeheader()
        writer.writerows(rows)

    print(f"Generated {len(rows)} samples under {DATA}")


if __name__ == "__main__":
    main()
