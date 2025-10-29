#!/usr/bin/env nextflow

process PARSE_GTF {
    container 'ghcr.io/bf528/pandas:latest'
    publishDir params.outdir, mode: "copy"

    input:
    path genome

    output:
    path 'gene_name.tsv', emit: gene_list

    script:
    """
    ${projectDir}/modules/gtf_parse/extract_gtf_genes.py -i $genome > gene_name.tsv
    """


}