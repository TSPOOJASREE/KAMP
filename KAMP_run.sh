#!/bin/bash

# Define the file containing the list of SRR IDs
SRR_FILE="/home/srr_ids.txt"

# Define the existing output directory
OUTPUT_DIR="/home/paired_fastq"

# Define the path to the sratoolkit
SRATOOLKIT_DIR="/home/sratoolkit.3.1.1-ubuntu64/bin"

# Define Kraken2 parameters
kraken_db="/home/Kraken/"  # Path to the Kraken database
threads=32  # Number of threads to use

# Check if the SRR file exists
if [ ! -f "$SRR_FILE" ]; then
  echo "File $SRR_FILE not found!"
  exit 1
fi

# Check if the output directory exists and create it if it does not
if [ ! -d "$OUTPUT_DIR" ]; then
  echo "Directory $OUTPUT_DIR does not exist. Creating it."
  mkdir -p "$OUTPUT_DIR"
fi

# Read the SRR file line by line
while IFS= read -r SRR_ID; do
  # Remove any trailing carriage return characters
  SRR_ID=$(echo "$SRR_ID" | tr -d '\r')

  echo "Downloading and processing files for SRR ID: $SRR_ID"

  # Ensure the SRR ID directory does not exist before downloading
  SRR_DIR="$OUTPUT_DIR/$SRR_ID"
  if [ -d "$SRR_DIR" ]; then
    echo "Directory $SRR_DIR already exists. Skipping download."
    continue
  fi

  # Download the SRR file using prefetch
  $SRATOOLKIT_DIR/prefetch "$SRR_ID" -O "$OUTPUT_DIR"

  if [ $? -ne 0 ]; then
    echo "Failed to download $SRR_ID"
    continue
  fi

  # Move the downloaded .sra files to the specified directory
  find . -type f -name "*.sra" -exec mv {} "$OUTPUT_DIR" \;

  # Check if the .sra file exists before attempting to convert
  SRA_FILE="$OUTPUT_DIR/$SRR_ID.sra"
  if [ ! -f "$SRA_FILE" ]; then
    echo "SRA file $SRA_FILE not found!"
    continue
  fi

  # Convert .sra files to paired .fastq files
  $SRATOOLKIT_DIR/fasterq-dump --split-files "$SRA_FILE" -O "$OUTPUT_DIR"
  if [ $? -ne 0 ]; then
    echo "Failed to convert $SRA_FILE to FASTQ"
    continue
  fi

done < "$SRR_FILE"

# Step 3: Process each sample pair with Kraken2
for sample1 in "$OUTPUT_DIR"/*_1.fastq.gz; do
    # Determine the corresponding sample2 file
    sample2="${sample1/_1.fastq.gz/_2.fastq.gz}"
    
    # Get the sample name without the path and extension
    sample_name=$(basename "$sample1" _1.fastq.gz)

    # Create a separate output directory for the sample
    output_dir="$OUTPUT_DIR/$sample_name"
    mkdir -p "$output_dir"

    # Define output file paths
    report_file="$output_dir/${sample_name}.report"
    kraken_output_file="$output_dir/${sample_name}.kraken"

    # Run Kraken2 on the sample pair
    kraken2 --use-names --db "$kraken_db" --threads "$threads" --report "$report_file" --paired "$sample1" "$sample2" > "$kraken_output_file"

    echo "Processing of $sample_name completed."
done

echo "All samples have been processed."
