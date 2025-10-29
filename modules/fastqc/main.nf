#!/usr/bin/bash nextflow
process FASTQC {

    container 'ghcr.io/bf528/fastqc:latest'
    label 'process_low'
    publishDir params.outdir, mode: "copy", pattern: '*.html'

    input:
    tuple val(sample), path(fastq)
    
    output:
    path "*_fastqc.html", emit: html
    path "*_fastqc.zip",  emit: zip
    //tuple val(name), path("*.zip"), emit: zip
    //tuple val(name), path("*.html"), emit: html

    script:
    """
    fastqc $fastq
    """
}

