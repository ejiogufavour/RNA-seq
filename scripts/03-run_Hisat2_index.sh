#!/bin/bash

#SBATCH --partition=pibu_el8
#SBATCH --mail-user=favour.ejiogu@students.unibe.ch
#SBATCH --mail-type=start,end,fail
#SBATCH --job-name="RNAseq Hisat2 index"
#SBATCH --mem-per-cpu=150GB
#SBATCH --cpus-per-task=1
#SBATCH --time=20:00:00
#SBATCH --error=.logs/errors/%x_%j.err
#SBATCH --output=.logs/outputs/%x_%j.out

THREADS=$SLURM_CPUS_PER_TASK

WORKDIR=/data/users/fejiogu/RNA-seq
CONTAINTER=$WORKDIR/containers/hisat2_samtools_408dfd02f175cd88.sif
REFDIR=$WORKDIR/reference
REFSEQ_GTF=$WORKDIR/reference/Mus_musculus.GRCm39.116.gtf
REFSEQ_FASTA=$WORKDIR/reference/Mus_musculus.GRCm39.dna.primary_assembly.fa
OUTNAME=$WORKDIR/reference/Mus_musculus.GRCm39

cd $REFDIR 

#First extract splice sites and exon regions 
apptainer exec "$CONTAINTER" hisat2_extract_splice_sites.py "$REFSEQ_GTF" > "${OUTNAME}.ss"

apptainer exec "$CONTAINTER" hisat2_extract_exons.py "$REFSEQ_GTF" > "${OUTNAME}.exon"

#Perform the HISAT2 Indexing of our reference (fasta file)
apptainer exec "$CONTAINTER" hisat2-build -p $THREADS --ss "${OUTNAME}.ss" --exon "${OUTNAME}.exon" \
 "$REFSEQ_FASTA" "${OUTNAME}.idx"
