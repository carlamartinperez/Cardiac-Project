{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

select
    1                                    as nyha_id,
    1                                    as nyha_code,
    'I'                                  as nyha_label,
    'Sin limitación de la actividad física' as description

union all select 2, 2, 'II',  'Ligera limitación de la actividad física'
union all select 3, 3, 'III', 'Marcada limitación de la actividad física'
union all select 4, 4, 'IV',  'Incapacidad para realizar actividad física sin síntomas'