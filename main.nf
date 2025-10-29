#!/usr/bin/env nextflow
include {PARSE_GTF} from './modules/gtf_parse'
include {FASTQC} from './modules/fastqc'
include {MULTIQC} from './modules/multiqc'
include {STAR_INDEX} from './modules/star'
include {STAR_ALIGN} from './modules/star'
include {VERSE} from './modules/verse'
include {CONCAT} from './modules/concat'

workflow {
    Channel.fromFilePairs(params.reads, flat: true)
    | set { align_ch }

    Channel.fromFilePairs(params.reads)
    | transpose()
    | set { fastqc_ch }

    PARSE_GTF(params.gtf)

    FASTQC(fastqc_ch)

    STAR_INDEX(params.genome, params.gtf)
    
    STAR_ALIGN(STAR_INDEX.out, align_ch)

    //VERSE(STAR_ALIGN.out.bam, params.gtf)

    counts = VERSE(STAR_ALIGN.out.bam, params.gtf)

    counts.map {meta, file -> file }.collect().set { df_list }

    CONCAT(df_list)

    df_list.view()

    multiqc_ch = Channel.empty()
                 .mix(FASTQC.out.zip)
                 .mix(STAR_ALIGN.out.log_final)
                 .collect()
    
    multiqc_ch.view()

                 
    MULTIQC(multiqc_ch)

}
