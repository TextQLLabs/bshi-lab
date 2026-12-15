select loss_month, line_of_business, state_code, count(*) as row_count
from {{ ref('mart_claims_monthly') }}
group by loss_month, line_of_business, state_code
having count(*) > 1
