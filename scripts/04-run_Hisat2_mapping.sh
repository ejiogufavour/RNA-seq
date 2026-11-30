#!/bin/bash

#SBATCH --partition=pibu_el8
#SBATCH --mail-user=favour.ejiogu@students.unibe.ch
#SBATCH --mail-type=start,end,fail
#SBATCH --job-name="RNAseq Hisat2 Mapping"
#SBATCH --mem=32G
#SBATCH --cpus-per-task=8
#SBATCH --time=02:00:00
#SBATCH --error=.logs/errors/%x_%A_%a.err
#SBATCH --output=.logs/outputs/%x_%A_%a.out
#SBATCH --array=0-14

THREADS=$SLURM_CPUS_PER_TASK

SAMPLE_LIST=(SRR7821949 SRR7821950 SRR7821951 SRR7821952 SRR7821953
SRR7821954 SRR7821955 SRR7821956 SRR7821957 SRR7821968
SRR7821969 SRR7821970 SRR7821971 SRR7821972 SRR7821973)

SAMPLE=${SAMPLE_LIST[$SLURM_ARRAY_TASK_ID]}

WORKDIR=/data/users/fejiogu/RNA-seq
CONTAINER=$WORKDIR/containers/hisat2_samtools_408dfd02f175cd88.sif
REFNAME=Mus_musculus.GRCm39
INDEX=$WORKDIR/reference/${REFNAME}.idx
REFSEQ=$WORKDIR/reference/${REFNAME}.dna.primary_assembly.fa
READDIR=$WORKDIR/raw_data
OUTDIR=$WORKDIR/results/${SAMPLE}/HISAT2

mkdir -p "$OUTDIR"
cd "$OUTDIR"

# Fail early with a clear message if reads are missing
for f in "$READDIR/${SAMPLE}_1.fastq.gz" "$READDIR/${SAMPLE}_2.fastq.gz"; do
    [ -f "$f" ] || { echo "Missing: $f" >&2; exit 1; }
done

apptainer exec --bind "$WORKDIR" "$CONTAINER" bash -c "
set -euo pipefail

hisat2 -p $THREADS --dta \
    -x $INDEX \
    -1 $READDIR/${SAMPLE}_1.fastq.gz \
    -2 $READDIR/${SAMPLE}_2.fastq.gz \
    --summary-file $OUTDIR/${SAMPLE}.hisat2_summary.txt \
    -S $OUTDIR/${SAMPLE}.sam

samtools view -b -@ $THREADS $OUTDIR/${SAMPLE}.sam > $OUTDIR/${SAMPLE}.bam

samtools sort -@ $THREADS -o $OUTDIR/${SAMPLE}.sorted.bam $OUTDIR/${SAMPLE}.bam

samtools index -@ $THREADS $OUTDIR/${SAMPLE}.sorted.bam

rm $OUTDIR/${SAMPLE}.sam $OUTDIR/${SAMPLE}.bam
"