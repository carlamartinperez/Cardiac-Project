select distinct
    try_to_number(symptom_code)    as symptom_key,
    symptom_code,
    symptom_label
from {{ ref('snap_sintomas') }}
where symptom_code is not null
order by symptom_code