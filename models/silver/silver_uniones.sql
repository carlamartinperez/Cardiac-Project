{{ config(
    materialized='incremental',
    incremental_strategy='append',
    database='DEV_SILVER_DB',
    schema='SILVER',
    on_schema_change='fail'
) }}

with onset as (
    select
        {{ dbt_utils.generate_surrogate_key(['patient_number', "'onset'"]) }} as symptom_id,
        cast(patient_number as integer)         as patient_id,
        {{ dbt_utils.generate_surrogate_key(['group_p', 'acm_phenotype_classical_rv_lv_or_biv']) }}  as disease_id,
        coalesce(
            case
                when gene is null                   then null
                when trim(upper(gene)) = 'NEGATIVE' then null
                when trim(gene) = ''                then null
                else {{ dbt_utils.generate_surrogate_key(["trim(upper(gene))"]) }}
            end,
            {{ dbt_utils.generate_surrogate_key(["'no_identificado'"]) }}
        )                                                                           as gene_id,
        'onset'                                 as moment,
        onset_date                              as recorded_at,
        try_to_number(symptoms_at_onset)        as symptom_code,
        case try_to_number(symptoms_at_onset)
            when 1 then 'Palpitations'
            when 2 then 'Ventricular tachycardia'
            when 3 then 'Heart failure'
            when 4 then 'Syncope'
            when 5 then 'Myopathy'
            when 6 then 'Asymptomatic'
            when 7 then 'Myocarditis-like'
        end                                     as symptom_label

    from {{ ref('stg_bronze__resultados') }}
    where symptoms_at_onset is not null
),

follow_up as (
    select
        {{ dbt_utils.generate_surrogate_key(['patient_number', "'follow up'"]) }}
                                                as symptom_id,
        cast(patient_number as integer)         as patient_id,
        {{ dbt_utils.generate_surrogate_key(['group_p', 'acm_phenotype_classical_rv_lv_or_biv']) }}  as disease_id,
        coalesce(
            case
                when gene is null                   then null
                when trim(upper(gene)) = 'NEGATIVE' then null
                when trim(gene) = ''                then null
                else {{ dbt_utils.generate_surrogate_key(["trim(upper(gene))"]) }}
            end,
            {{ dbt_utils.generate_surrogate_key(["'no_identificado'"]) }}
        )                                                                           as gene_id,
        'follow_up'                             as moment,
        follow_up_date                          as recorded_at,
        try_to_number(main_symptomatology_during_follow_up)
                                                as symptom_code,
        case try_to_number(main_symptomatology_during_follow_up)
            when 1 then 'Palpitations'
            when 2 then 'Ventricular tachycardia'
            when 3 then 'Heart failure'
            when 4 then 'Syncope'
            when 5 then 'Myopathy'
            when 6 then 'Asymptomatic'
            when 7 then 'Myocarditis-like'
        end                                     as symptom_label

    from {{ ref('stg_bronze__resultados') }}
    where main_symptomatology_during_follow_up is not null
),

unioned as (
    select * from onset
    union all
    select * from follow_up
)

select * from unioned

{% if is_incremental() %}
    where recorded_at > (select max(recorded_at) from {{ this }})
{% endif %}