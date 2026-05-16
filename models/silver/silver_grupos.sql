{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

with source as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['group_p', 'acm_phenotype_classical_rv_lv_or_biv']) }} as disease_id,
        group_p                         as group_code,
        case
            when group_p = 1 then 'MCAVI'
            when group_p = 2 then 'MCD'
            when group_p = 3 then 'Sano'
        end                             as disease_name,
        case
            when acm_phenotype_classical_rv_lv_or_biv = 1 then 'RV'
            when acm_phenotype_classical_rv_lv_or_biv = 2 then 'LV'
            when acm_phenotype_classical_rv_lv_or_biv = 3 then 'Biventricular'
            when acm_phenotype_classical_rv_lv_or_biv is null then 'Ninguno'
        end                             as phenotype_name
    from {{ ref('stg_bronze__resultados') }}
    where group_p is not null
)

select * from source