
with source as (
    select * from {{ source('hmda', 'HMDA_WA_2025') }}
)

select
    activity_year,
    lei,
    county_code::varchar                                  as county_code,
    derived_msa_md                                        as msa_md,
    action_taken,
    case action_taken
        when 1 then 'Originated'
        when 2 then 'Approved, not accepted'
        when 3 then 'Denied'
        when 4 then 'Withdrawn'
        when 5 then 'Incomplete'
        when 6 then 'Purchased'
        when 7 then 'Preapproval denied'
        when 8 then 'Preapproval approved, not accepted'
    end                                                   as action_taken_desc,
    loan_type,
    case loan_type
        when 1 then 'Conventional'
        when 2 then 'FHA'
        when 3 then 'VA'
        when 4 then 'USDA'
    end                                                   as loan_type_desc,
    try_to_number(loan_amount::varchar)                   as loan_amount,
    try_to_number(property_value::varchar)                as property_value,
    try_to_number(income::varchar) * 1000                 as income,
    try_to_decimal(interest_rate::varchar, 10, 3)         as interest_rate,
    try_to_decimal(loan_to_value_ratio::varchar, 10, 3)   as ltv,
    debt_to_income_ratio                                  as dti_band,
    try_to_number(loan_term::varchar)                     as loan_term_months,
    denial_reason_1
from source