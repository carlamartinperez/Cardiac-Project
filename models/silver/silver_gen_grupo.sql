{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

select distinct
    {{ dbt_utils.generate_surrogate_key([
        "trim(upper(gene))",
        'group_p',
        'acm_phenotype_classical_rv_lv_or_biv'
    ]) }}                                                          as gene_group_id,

    coalesce(
        case
            when gene is null                   then null
            when trim(upper(gene)) = 'NEGATIVE' then null
            when trim(gene) = ''                then null
            else {{ dbt_utils.generate_surrogate_key(["trim(upper(gene))"]) }}
        end,
        {{ dbt_utils.generate_surrogate_key(["'no_identificado'"]) }}
    )                                                              as gene_id,

    {{ dbt_utils.generate_surrogate_key([
        'group_p',
        'acm_phenotype_classical_rv_lv_or_biv'
    ]) }}                                                          as disease_id

from {{ ref('stg_bronze__resultados') }}
where group_p is not null