{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

with source as (
    select * from {{ ref('stg_bronze__resultados') }}
),

patients as (
    select
        -- PK
        cast(patient_number as integer)                              as patient_id,

        -- FKs a catálogos
        try_to_number(nyha)                                          as nyha_id,

        {{ dbt_utils.generate_surrogate_key([
            "trim(upper(gene))",
            'group_p',
            'acm_phenotype_classical_rv_lv_or_biv'
        ]) }}                                                        as gene_group_id,

        {{ dbt_utils.generate_surrogate_key([
            'cast(icd as varchar)',
            'type_of_icd',
            'cast(bb as varchar)',
            'cast(ivabradine as varchar)',
            'cast(antiarrhythmics as varchar)',
            'cast(vt_ablation as varchar)',
            'cast(htx as varchar)',
            'cast(pm_trc as varchar)'
        ]) }}                                                        as treatment_id,

        -- Demografía
        round(datediff('day',
            try_to_date(date_of_birth, 'MM/DD/YYYY'),
            current_date
        ) / 365.25)                                                  as age,
        try_to_number(age_at_diagnosis)                              as age_at_diagnosis,
        cast(sex as integer)                                         as sex,

        -- Historia familiar
        case when cast(family_history_of_scd as integer) = 1
             then true else false end                                as family_scd,

        -- Outcomes
        case when cast(scd as integer)      = 1 then true else false end  as scd,
        case when cast(cv_death as integer) = 1 then true else false end  as cv_death,
        case when cast(death as integer)    = 1 then true else false end  as death

    from source
    where patient_number is not null
)

select * from patients