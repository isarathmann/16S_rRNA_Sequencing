#!/bin/bash
# -----------------------------Name of the job-------------------------
#SBATCH --job-name=Ana_Amplicon
#-----------------------------Output files-----------------------------
#SBATCH --output=logs/Ana_Amplicon_%j.txt
#SBATCH --error=logs/Ana_AMplicon_err_%j.txt
#-----------------------------Required resources-----------------------
#SBATCH --time=1:30:00   # Adjust the time limit accordingly
#SBATCH --cpus-per-task=2  # Adjust this based on your system's configuration
#SBATCH --mem=20G  # Adjust this based on your memory requirements
#SBATCH --array=1-34%1   #adjust to amount samples!  

# Activate the conda environment
source ~/.bashrc 	# this is needed so that conda is initialized inside the compute node
conda activate nanoplot 

# only define variable after, otherwise problem with the ~.bashrc command
i=$SLURM_ARRAY_TASK_ID

#############################
#############################

## this script was inspired by Nina: https://ndombrowski.github.io/MicEco2025/source/applied_workflow.html
## goal of the script:
# -- Make dot plot of raw data --> quality check (3.)
# -- Perform quality filtering by choosing appropriate cutoffs based on our quality assessment we did in the prior section
# -- Align the quality filtered reads to a reference database
# -- Generate a count matrix

############################
############################

## Before running this script:
# 0. Set the name of your project:

ProjectName="XYZtest"

### 1. These paths should be correct, but check it first:
rawData="/zfs/omics/projects/cevolution/4_16SAmpliconSeq/0_RawData/$ProjectName"
compiledData="$rawData/compiled"
results="/zfs/omics/projects/cevolution/4_16SAmpliconSeq/1_Projects/$ProjectName/results"
chopPath="$results/chopper"
plotOut="$results/plots"

dicPath="/zfs/omics/projects/cevolution/4_16SAmpliconSeq/dictionaries"
dictName="CeMbio_OP50_16S_singleRefs"

#in order to loop, automatically get the file names following some rules
ID=$(ls -1 $rawPath | grep "barcode" | sed -n ''$i'p'| cut -d"." -f1)
echo $ID

### 2. The script will automatically create all the folders it needs:
mkdir -p $compiledData
mkdir -p $results/QC
mkdir -p $plotOut/raw
mkdir -p $plotOut/cleaned
mkdir -p $chopPath
mkdir -p $results/minimap2

### 3. Create dotplots with nanoplot -- for the RAW data
	# fill in {...} for the barcodes used here
	
if [ "$SLURM_ARRAY_TASK_ID" -eq 1 ]; then
    echo "Task 1 is processing the global dataset..."
    # Your global data processing command goes here
    cd $plotOut/raw
	for i in {33..56}; do mkdir barcode${i}; NanoPlot --fastq $rawData/barcode${i}.fastq.gz -t 2 --tsv_stats --plots dot -o $plotOut/raw/barcode${i}; done

	NanoPlot --fastq $rawdata/unclassified.fastq.gz -t 2 --tsv_stats --plots dot -o $plotOut/raw/unclassified
else
    echo "Task $SLURM_ARRAY_TASK_ID is skipping the global setup."
fi


### 4. Quality cleaning with chopper

# Activate the chopper conda environment
conda activate chopper_0.11.0

# Run chopper
chopper -i $compiledData/$ID.fastq.gz \
    -q 12 \
    --minlength 1200 --maxlength 1600 \
    --threads 2 | gzip \
    > $chopPath/$ID"_filtered".fastq.gz

# Deactivate the conda environment 
conda deactivate

### 5a. Create dotplots with nanoplot -- for the CHOPPED data
conda activate nanoplot

NanoPlot \
    --fastq $chopPath/$ID"_filtered".fastq.gz \
    -t 2 \
    --tsv_stats \
    --plots dot \
    -o $plotOut/cleaned

conda deactivate

### 5b. Explore the quality of the CHOPPED data a bit -- Run seqkit 
seqkit stats $chopPath/barcode*_filtered.fastq.gz  \
    -Tao $results/QC/FilteredData_stats.tsv --threads 1

### 6. Map the reads with minimap2 to the custom made dictionary of only the CeMbio species
 
minimap2 \
        -cx map-ont -t 2 \
        $dicPath/$dictName.fasta\
        $chopPath/$ID"_filtered".fastq.gz \
        > $results/minimap2/$ID.paf

