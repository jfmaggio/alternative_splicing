#!/bin/bash

# Variables
GTF_MERGED="./results/stringtie/gtf_combined/combined_transcriptome.gtf"
BAM_DIR="./results/mapping"
OUTPUT_BASE_DIR="./results/stringtie/abundance"
LOG_FILE="./results/stringtie/abundance_execution.log"

mkdir -p "$OUTPUT_BASE_DIR"
> "$LOG_FILE"

echo "Starting Abundance Calculation..."

for BAM_FILE in "$BAM_DIR"/*Aligned.sortedByCoord.out.bam
do
  SAMPLE=$(basename "$BAM_FILE" _Aligned.sortedByCoord.out.bam)
  SAMPLE_DIR="${OUTPUT_BASE_DIR}/${SAMPLE}"
  mkdir -p "$SAMPLE_DIR"
  
  OUTPUT_FILE="${SAMPLE_DIR}/${SAMPLE}_abundance.gtf"
  
  echo "Processing $SAMPLE..."
  START_TIME=$(date +%s)
  
  # StringTie Abundance Execution
  # -e: limits to reference transcripts; -B: output for Ballgown
  stringtie "$BAM_FILE" -e -B -G "$GTF_MERGED" -o "$OUTPUT_FILE" -p 8
  
  if [ $? -eq 0 ]; then
    END_TIME=$(date +%s)
    echo "Sample $SAMPLE: Success ($((END_TIME - START_TIME)) sec)" >> "$LOG_FILE"
  else
    echo "Sample $SAMPLE: ERROR" >> "$LOG_FILE"
  fi
done

echo "Abundance calculation finished."