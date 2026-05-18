{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

with dates as (
    select
        dateadd('day', seq4(), '2020-01-01'::date) as date
    from table(generator(rowcount => 10958)) -- 2020 a 2050
)

select
    date                            as time_key,
    date                            as date,
    year(date)                      as year,
    quarter(date)                   as quarter,
    month(date)                     as month,
    monthname(date)                 as month_name,
    dayofweek(date)                 as day_of_week,
    dayname(date)                   as day_name,
    dayofyear(date)                 as day_of_year,
    case when dayofweek(date) in (0, 6)
        then false else true
    end                             as is_weekday
from dates