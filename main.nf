#!/usr/bin/env nextflow

nextflow.enable.dsl=2

params.input = "${baseDir}/../data/raw/input.csv"
params.output = "${baseDir}/../data/imputed"
params.container = "${baseDir}/../imputations.sif"

process impute_data {
    container "${params.container}"
    publishDir "${params.output}", mode: 'copy'

    input:
    path input_file

    output:
    path "imputed_*"

    script:
    """
    Rscript /lbw/imputations.R \
        --input ${input_file} \
        --output . \
        --imputations 5
    """
}

workflow {
    take: input_file = file(params.input)
    impute_data(input_file)
}
