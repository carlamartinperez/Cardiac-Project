{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

select 1 as symptom_key, 'Palpitations'          as symptom_label, 1 as symptom_code
union all select 2, 'Ventricular tachycardia',   2
union all select 3, 'Heart failure',              3
union all select 4, 'Syncope',                    4
union all select 5, 'Myopathy',                   5
union all select 6, 'Asymptomatic',               6
union all select 7, 'Myocarditis-like',           7