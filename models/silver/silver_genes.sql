{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

with source as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(["trim(upper(gene))"]) }} as gene_id,
        trim(upper(gene)) as gene_name,
        case
            when trim(upper(gene)) in ('DSP', 'PKP2', 'DSG2', 'DSC2') then 'desmosomal'
            when trim(upper(gene)) in ('LMNA')                         then 'laminopatia'
            when trim(upper(gene)) in ('TTN', 'MYH7', 'MYBPC3')        then 'sarcomerica'
            when trim(upper(gene)) in ('TMEM43')                       then 'tmem43'
            when trim(upper(gene)) in ('RBM20', 'FLNC', 'DES')         then 'otras'
            else                                                             'no_identificado'
        end as gene_family
    from {{ ref('stg_bronze__resultados') }}
    where gene is not null
        and trim(upper(gene)) != 'NEGATIVE'
),

no_gene as (
    select
        {{ dbt_utils.generate_surrogate_key(["'no_identificado'"]) }} as gene_id,
        'no_identificado'                                              as gene_name,
        'no_identificado'                                              as gene_family
)

select * from source
union all
select * from no_gene