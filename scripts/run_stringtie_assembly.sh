#!/bin/bash

# Directory setup
BAM_DIR="./results/mapping"
OUTPUT_DIR="./results/stringtie/assembly"
GTF_REF="./refs/Homo_sapiens.GRCh38.112.chr.gtf"
LOG_FILE="./results/stringtie/assembly_execution.log"

mkdir -p "$OUTPUT_DIR"

echo "StringTie Assembly Execution - $(date)" > "$LOG_FILE"
echo "----------------------------------" >> "$LOG_FILE"

# Iterate over BAM files
for bam_file in "$BAM_DIR"/*.bam; do
    # Extract sample name
    sample_name=$(basename "$bam_file" .bam | sed 's/_Aligned.sortedByCoord.out//')
    output_file="$OUTPUT_DIR/stringtie_out_${sample_name}.gtf"

    echo "Assembling sample: $sample_name"
    start_time=$(date +%s)

    # StringTie Execution
    stringtie "$bam_file" -G "$GTF_REF" -o "$output_file" -p 8

    end_time=$(date +%s)
    duration=$((end_time - start_time))

    # Logging
    echo "Sample: $sample_name | Duration: $duration sec" >> "$LOG_FILE"
done

echo "Assembly completed. Check $LOG_FILE for details."