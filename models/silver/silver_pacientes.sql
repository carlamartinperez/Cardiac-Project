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
        cast(patient_number as integer)                             as patient_id,

        -- FK a diseases
        {{ dbt_utils.generate_surrogate_key(['group_p', 'acm_phenotype_classical_rv_lv_or_biv']) }}
                                                                    as disease_id,

        -- FK a genes (con corrección del typo)
        case 
            when gene is null then null
            when trim(upper(gene)) = 'NEGATIVE' then null
            when trim(gene) = '' then null
            else {{ dbt_utils.generate_surrogate_key(["trim(upper(gene))"]) }}
        end as gene_id,

        -- Demografía
        round(datediff('day',
            try_to_date(date_of_birth, 'MM/DD/YYYY'),
            current_date
        ) / 365.25     )                                             as age,
        try_to_number(age_at_diagnosis)  as age_at_diagnosis,

        cast(sex as integer)                                        as sex,
        case when cast(treatment as integer) = 1 then true else false end   as has_treatment,

        -- Clínica
        try_to_number(nyha)                                         as nyha_class,

        -- Outcomes
        case when cast(scd as integer)      = 1 then true else false end    as scd,
        case when cast(cv_death as integer) = 1 then true else false end    as cv_death,
        case when cast(death as integer)    = 1 then true else false end    as death,

        -- Tratamiento
        case when cast(icd as integer)      = 1 then true else false end    as has_icd,

        -- Historia familiar
        case when cast(family_history_of_scd as integer) = 1
             then true else false end                               as family_scd

    from source
    where patient_number is not null
)

select * from patients