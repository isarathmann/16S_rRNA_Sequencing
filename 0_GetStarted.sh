## Analysis script following Nina's notes:


## Before running this script:

# 0. Define the name of your project:

ProjectName="run1_EE_JZ_May26_test" #"XYZtest"

# 1. Deposit the raw data in a specific folder called like your sequencing run in the rawData path. Add the information on the sequencing run to the Readme.txt in the rawData folder.   

# 2. These paths should be correct, but check it first:
rawData="/zfs/omics/projects/cevolution/4_16SAmpliconSeq/0_RawData/$ProjectName"
compiledData="$rawData/compiled"
results="/zfs/omics/projects/cevolution/4_16SAmpliconSeq/1_Projects/$ProjectName"

# 3. The script will automatically create all the folders it needs:
mkdir -p $compiledData
mkdir -p $results/QC

#  4. Define the numbers of the barcodes depending on the folder names in {...}
cd $rawData
for i in {33..56}; do cat fastq_pass/barcode${i}/*.fastq.gz > $compiledData/barcode${i}.fastq.gz; done
cat fastq_pass/unclassified/*.fastq.gz > $compiledData/unclassified.fastq.gz

# 5. Explore the quality of the fastq data a bit -- Run seqkit with srun
srun --cpus-per-task=1 --mem=5G seqkit stats $compiledData/barcode*.fastq.gz -Tao $results/QC/RawData_stats.tsv --threads 1

## Set up your own software environment 
# to get NanoPlot

which conda # --> I think this is there 
which mamba # this is not 

### ##### Installing nanoplot
# Check if NanoPlot is already available
NanoPlot -h # --> nope is wasnt there yet

# If not installed, create a new environment called nanoplot and install it
# Press "Y" when prompted about confirming the installation
conda create -n nanoplot -c bioconda nanoplot

# Activate the new environment
conda activate nanoplot

# Check if the tool is installed
NanoPlot -h

### # Exit the environment
## conda deactivate

## install chopper
conda create -n chopper_0.11.0 -c bioconda chopper=0.11.0

## activate the chopper tool by entering the environment:
conda activate chopper_0.11.0 
## which cn be exited with:
## conda deactivate chopper_0.11.0 
