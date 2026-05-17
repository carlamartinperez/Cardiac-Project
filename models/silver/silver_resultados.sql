{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

with source as (
    select * from {{ ref('stg_bronze__resultados') }}
)

select
    -- PK surrogate
    {{ dbt_utils.generate_surrogate_key(['patient_number', '2023-02-01']) }} as result_id,

    -- FK
    cast(patient_number as integer)                                 as patient_id,
    {{ dbt_utils.generate_surrogate_key(['group_p', 'acm_phenotype_classical_rv_lv_or_biv']) }}
                                                                            as disease_id,

    coalesce(
        case
            when gene is null                   then null
            when trim(upper(gene)) = 'NEGATIVE' then null
            when trim(gene) = ''                then null
            else {{ dbt_utils.generate_surrogate_key(["trim(upper(gene))"]) }}
        end,
        {{ dbt_utils.generate_surrogate_key(["'no_identificado'"]) }}
    )                                                                           as gene_id,

    try_to_number(pvc_n)                                            as pvc_count,
    try_to_double(pvc_pct)                                          as pvc_pct,
    case when cast(ev_brd as integer) = 1 then true else false end  as ev_brd,
    -- Derivada: suma de 4 factores de riesgo (0-4)
    (
        case when try_to_number(qtc_ms) > 440     then 1 else 0 end
      + case when try_to_number(qrs_ms) > 120     then 1 else 0 end
      + case when cast(epsilon as integer) = 1     then 1 else 0 end
      + case when cast(low_voltage as integer) = 1 then 1 else 0 end
    )                                                               as ecg_risk_score,
    try_to_double(lvef_1)                                           as cmr_lvef,
    case when cast(lge as integer) = 1 then true else false end     as cmr_lge,
    try_to_double(basal_hr)                                         as basal_hr,
    try_to_double(maximum_hr)                                       as max_hr,
    cast('2023-02-01' as date) as exploration_date,

from source
where patient_number is not null