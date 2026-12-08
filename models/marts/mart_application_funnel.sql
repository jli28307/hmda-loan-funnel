with apps as (
    select * from {{ ref('stg_hmda__applications') }}
    where action_taken between 1 and 5   -- real applications only; excludes purchased loans and preapprovals
),

counties as (
    select * from {{ ref('wa_counties') }}
)

select
    apps.county_code,
    coalesce(counties.county_name, 'Unknown')             as county_name,
    apps.loan_type_desc,
    count(*)                                              as applications,
    count_if(apps.action_taken = 1)                       as originated,
    count_if(apps.action_taken = 2)                       as approved_not_accepted,
    count_if(apps.action_taken = 3)                       as denied,
    count_if(apps.action_taken = 4)                       as withdrawn,
    count_if(apps.action_taken = 5)                       as incomplete,
    round(originated / nullif(applications, 0), 4)        as origination_rate,
    round(withdrawn  / nullif(applications, 0), 4)        as withdrawal_rate,
    round(denied     / nullif(applications, 0), 4)        as denial_rate,
    median(case when apps.action_taken = 1 then apps.loan_amount end) as median_funded_amount
from apps
left join counties
    on apps.county_code = counties.county_code
group by 1, 2, 3