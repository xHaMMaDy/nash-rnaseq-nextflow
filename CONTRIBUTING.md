# Contributing

Issues and focused pull requests are welcome.

## Development checks

1. Use Nextflow 26.04 or later.
2. Generate the deterministic fixture with `python3 tests/generate_test_data.py`.
3. Run `bash tests/run_tests.sh` before opening a pull request.
4. Keep modules focused on one tool and declare every output explicitly.
5. Do not commit FASTQ, BAM, reference-genome, work, or result directories.

Changes affecting scientific behavior must document the rationale and update the usage guide.
