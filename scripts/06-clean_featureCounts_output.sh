#!/bin/bash

#SBATCH --partition=pibu_el8
#SBATCH --mail-user=favour.ejiogu@students.unibe.ch
#SBATCH --mail-type=start,end,fail
#SBATCH --job-name="RNAseq featureCounts_Clean_output"
#SBATCH --mem=8G
#SBATCH --cpus-per-task=1
#SBATCH --time=02:00:00
#SBATCH --error=.logs/errors/%x_%j.err
#SBATCH --output=.logs/outputs/%x_%j.out

# Usage: ./clean_featurecounts.sh <featureCounts_output.txt> <clean_counts.csv>
#
# Converts a raw featureCounts table into a CSV with:
#   - the "# Program:..." comment line removed
#   - only Geneid + count columns (Chr, Start, End, Strand, Length dropped)
#   - column names shortened to sample IDs (path and .sorted.bam removed)

set -euo pipefail

IN=/data/users/fejiogu/RNA-seq/results/featureCounts/output.txt
OUT=/data/users/fejiogu/RNA-seq/results/featureCounts/clean_output.csv

# Drop the comment line(s) starting with '#'
CLEAN=$(grep -v '^#' "$IN")

# Header: first remaining line -> keep col 1 and cols 7+, tabs to commas,
# strip directory paths (everything up to the last '/' in each field),
# then strip the .sorted.bam suffix
echo "$CLEAN" | head -n1 | cut -f1,7- | tr '\t' ',' \
    | sed -E 's#[^,]*/##g; s#\.sorted\.bam##g' > "$OUT"

# Data rows: everything after the header
tail -n+3 "$IN" | cut -f1,7- | tr "\t" "," >> "$OUT"
