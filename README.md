KAMP: Kraken Analysis: Automated Metagenomes Pipeline



README:

Input Requirements
Data Source: NCBI SRA (Metagenomics).
Library Layout: Supports both Paired-End (PE) and Single-End (SE).
Sequencing Platform: Illumina (NovaSeq X, HiSeq, MiSeq).

Computational Requirements
Storage: Minimum 5GB per sample (temporary storage).
Memory Management: Sequential processing via accession lists is used to prevent RAM spikes.
Efficiency: Uses fasterq-dump for high-speed extraction and automated purging of .fastq and .sra cache files post-classification.



Installation \& Setup

1. Environment Setup
   We recommend using conda to manage dependencies. Run the following commands to create and activate the environment:

Bash



Add necessary channels

conda config --add channels bioconda
conda config --add channels conda-forge



Create and install dependencies

conda create -n metagenomics kraken2 trimmomatic sra-tools -y



Verify installation

conda env list



Activate environment

conda activate metagenomics



2. Database Preparation
   Download and extract the standard Kraken2 database:

Bash

Download the database

wget https://genome-idx.s3.amazonaws.com/kraken/k2\_standard\_eupath\_20201202.tar.gz



Extract the files

tar -xfvz k2\_standard\_eupath\_20201202.tar.gz



Set the database path variable

export krakendb="/path/to/extracted\_database\_folder"



Usage Guide
The pipeline is automated for Paired-End (PE) data by default. If you are processing Single-End (SE) data, please modify the execution script using the syntax below.



Analysis Parameters
K-mer Length: 35 (Kraken2 Default).

Confidence Threshold: 0.05 (Adjust as needed to reduce false positives).



Execution Commands:


For Paired-End (PE)
Bash
kraken 2 --use-names --db $krakendb --threads 8 --report lib3.report --paired --gzip-compressed sample1.fastq.gz sample2.fastq.gz > lib3.kraken



For Single-End (SE)
Bash
kraken 2 --use-names --db $krakendb --threads 8 --report lib3.report --single --gzip-compressed sample.fastq.gz > lib3.kraken





⚠️ Disclaimer \& Notes
Directory Paths: Always define absolute directory paths for the database and input files to avoid "file not found" errors.

SRA Cleanup: The automated script is configured to delete intermediate FASTQ files immediately after Kraken2 processing to conserve disk space.

SE Modification: If running the automated script for Single-End data, ensure the --paired flag is removed from the internal loop or replace the code as given above.

