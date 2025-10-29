#!/usr/bin/env nextflow

process STAR_INDEX {
    label 'process_high'
    container 'ghcr.io/bf528/star:latest'
    publishDir params.outdir, mode: "copy" 

    input:
    path fasta
    path gtf

    output:
    path "index", emit:index

    script:
    """
    mkdir index
    STAR --runThreadN $task.cpus \
         --runMode genomeGenerate \
         --genomeDir index \
         --genomeFastaFiles $fasta \
         --sjdbGTFfile $gtf \
         --sjdbOverhang 100
    """
}

process STAR_ALIGN {
    label 'process_high'
    container 'ghcr.io/bf528/star:latest'
    publishDir params.outdir, mode: "copy" 

    input:
    path index
    tuple val(sample_id), path(read1), path(read2)

    output:
    tuple val(sample_id), path("alignment/${sample_id}Aligned.sortedByCoord.out.bam"), emit: bam
    path ("alignment/${sample_id}Log.final.out"), emit : log_final
    path ("alignment/${sample_id}.out"), emit : stdout_log
    path ("alignment/${sample_id}.err"), emit : stderr_log


    script:
    """
    mkdir -p alignment

    STAR --genomeDir $index \
         --readFilesIn $read1 $read2 \
         --readFilesCommand zcat \
         --runThreadN $task.cpus \
         --outFileNamePrefix alignment/${sample_id} \
         --outSAMtype BAM SortedByCoordinate \
         > alignment/${sample_id}.out 2> alignment/${sample_id}.err
    """
}
