# RNA-Seq Pipeline: Differential Isoform Expression & Functional Annotation

This repository contains a comprehensive bioinformatics workflow for processing **RNA-Seq paired-end data**. The pipeline is designed to transition from raw FASTQ files to differential expression analysis and the functional characterization of alternative splicing events.

## 🧬 Project Context
This workflow is a component of my ongoing **PhD research** at the **Universidad Nacional de Luján (UNLu)** within the GIBAIB group. The analysis focuses on identifying systemic biomarkers and exploring isoform switches in the context of **Celiac Disease**.

> **Note on Data and Results:** To comply with academic publication requirements and data confidentiality, final biological results are not included in this repository. However, the pipeline is fully reproducible using the provided scripts and publicly available dataset from GEO ([GSE159495](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE159495)).

---

## 🛠️ Bioinformatics Stack
* **Preprocessing:** `Trim Galore!` (Cutadapt + FastQC).
* **Alignment:** `STAR` (Splice-aware aligner).
* **Assembly & Quantification:** `StringTie`, `Ballgown`.
* **Differential Expression:** `DESeq2` (Gene level), `Ballgown` (Transcript level) and `IsoformSwitchAnalyzeR` (Isoform level).
* **Functional Annotation:** `CPAT`, `Pfam-Scan`, `DeepTMHMM`, `IsoformSwitchAnalyzeR`.
* **Quality Control:** `BUSCO` (Transcriptome completeness).

---

## 🚀 Workflow Stages

### 1. Quality Control & Trimming
Raw reads (from `./data`) were processed to remove adapters and low-quality bases. We applied specific clipping (14bp from 5' and 2bp from 3') to address sequencing biases identified in preliminary reports.

```bash
# Trimming loop for paired-end data
for file in *_1.fastq; do
    base=$(basename ${file} _1.fastq)
    trim_galore --clip_R1 14 --clip_R2 14 --three_prime_clip_R1 2 --three_prime_clip_R2 2 --paired -o ./data/trimmed_reads/ ${base}_1.fastq ${base}_2.fastq
done
```
### 2. Splice-aware Alignment (STAR)
Validated reads were mapped to the human reference genome (GRCh38 [GTF](https://ftp.ensembl.org/pub/release-112/gtf/homo_sapiens/Homo_sapiens.GRCh38.112.chr.gtf.gz ) and [fasta](https://ftp.ensembl.org/pub/release-112/fasta/homo_sapiens/dna/Homo_sapiens.GRCh38.dna.primary_assembly.fa.gz)) using `run_star_alignment.sh` (see scripts). Index for STAR must to be in `/refs/genomeDir`. We utilized the `--outSAMstrandField intronMotif` parameter to generate the XS tag, which is critical for downstream transcript assembly by StringTie. 

### 3. Transcript Assembly & Abundance
 1. Transcripts were assembled for each sample (`run_stringtie_assembly.sh`) and then merged into a master transcriptome to ensure consistency across the study.

 2. Individual assemblies are consolidated into a unified master transcriptome to ensure consistent isoform identification across all experimental conditions. 

```bash
# Generate manifest and merge assemblies
ls ./results/stringtie/assembly/*.gtf > ./results/stringtie/gtf_list.txt

stringtie --merge -v -G ./refs/Homo_sapiens.GRCh38.112.chr.gtf -o ./results/stringtie/merged/combined_transcriptome.gtf ./results/stringtie/gtf_list.txt
```
 3. Calculation of abundance values for differential analysis (`run_stringtie_abundance.sh`).
### 4. Differential Expression & Functional Impact
Analysis is performed at both gene (DESeq2), transcript levels (Ballgown) and isoform levels (IsoformSwitchAnalyzeR). Significant isoform switches are further evaluated.