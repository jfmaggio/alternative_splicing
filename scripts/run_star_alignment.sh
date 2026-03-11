#!/bin/bash

# Relative paths configuration
FASTQ_DIR="./data/fastq/trimmed"
GENOME_DIR="./refs/genomeDir"
OUTPUT_DIR="./results/mapping"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# List of samples from the GEO dataset
SAMPLES=("SRR12820505_" "SRR12820514_" "SRR12820523_" "SRR12820532_" "SRR12820541_" "SRR12820506_" "SRR12820515_" "SRR12820524_" "SRR12820533_" "SRR12820542_" "SRR12820507_" "SRR12820516_" "SRR12820525_" "SRR12820534_" "SRR12820543_" "SRR12820508_" "SRR12820517_" "SRR12820526_" "SRR12820535_" "SRR12820544_" "SRR12820509_" "SRR12820518_" "SRR12820527_" "SRR12820536_" "SRR12820545_" "SRR12820510_" "SRR12820519_" "SRR12820528_" "SRR12820537_" "SRR12820511_" "SRR12820520_" "SRR12820529_" "SRR12820538_" "SRR12820512_" "SRR12820521_" "SRR12820530_" "SRR12820539_" "SRR12820513_" "SRR12820522_" "SRR12820531_" "SRR12820540_")

echo "Starting STAR Alignment..."

for SAMPLE in "${SAMPLES[@]}"
do
    echo "Processing: ${SAMPLE}"
    
    # Input validated paired-end files
    FASTQ1="${FASTQ_DIR}/${SAMPLE}1_val_1.fq"
    FASTQ2="${FASTQ_DIR}/${SAMPLE}2_val_2.fq"

    # STAR Execution
    STAR --genomeDir $GENOME_DIR \
         --readFilesIn $FASTQ1 $FASTQ2 \
         --outFileNamePrefix $OUT_PREFIX \
         --outSAMtype BAM SortedByCoordinate \
         --outSAMstrandField intronMotif

# Imprimir mensaje de finalización
    echo "Alignment completed for sample: ${SAMPLE}"
done

echo "Alignment completed for all samples."