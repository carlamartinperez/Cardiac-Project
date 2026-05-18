{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

select
    gene_id      as gen_key,
    gene_name,
    gene_family
from {{ ref('silver_genes') }}