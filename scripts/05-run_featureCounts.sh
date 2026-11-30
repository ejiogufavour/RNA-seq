#!/bin/bash

#SBATCH --partition=pibu_el8
#SBATCH --mail-user=favour.ejiogu@students.unibe.ch
#SBATCH --mail-type=start,end,fail
#SBATCH --job-name="RNAseq featureCounts"
#SBATCH --mem=32G
#SBATCH --cpus-per-task=8
#SBATCH --time=02:00:00
#SBATCH --error=.logs/errors/%x_%j.err
#SBATCH --output=.logs/outputs/%x_%j.out

THREADS=$SLURM_CPUS_PER_TASK

WORKDIR=/data/users/fejiogu/RNA-seq
CONTAINER=$WORKDIR/containers/subread_2.0.6.sif
REFGTF=$WORKDIR/reference/Mus_musculus.GRCm39.116.gtf
OUTDIR=$WORKDIR/results/featureCounts

mkdir -p $OUTDIR

INPUTBAM=$(ls $WORKDIR/results/SRR78219*/HISAT2/*.sorted.bam)

apptainer exec --bind "$WORKDIR" "$CONTAINER" \
     featureCounts -T $THREADS -p --countReadPairs -t exon -s 2 -g gene_id \
     -a "$REFGTF" \
     -o "$OUTDIR/output.txt" \
     $INPUTBAM 

## NOTE ##
##   -p   If specified, libraries are assumed to contain paired-end
##        reads. For any library that contains paired-end reads, the
##        'countReadPairs' parameter controls if read pairs or reads should be counted.
##   -t <string>    Specify feature type(s) in a GTF annotation. If multiple
##                  types are provided, they should be separated by ',' with
##                  no space in between. 'exon' by default. Rows in the
##                  annotation with a matched feature will be extracted and used for read mapping. 
##   -s <int or string>  Perform strand-specific read counting. A single integer
##                    value (applied to all input files) or a string of comma-
##                    separated values (applied to each corresponding input
##                    file) should be provided. Possible values include:
##                    0 (unstranded), 1 (stranded) and 2 (reversely stranded).
##                    Default value is 0 (ie. unstranded read counting carried
##                    out for all input files). 
##  -g <string>         Specify attribute type in GTF annotation. 'gene_id' by 
##                      default. Meta-features used for read counting will be 
##                      extracted from annotation using the provided value.