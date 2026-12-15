with fact as (
    select count(*) as claim_count, coalesce(sum(incurred_loss_and_alae), 0) as incurred_amount
    from {{ ref('fct_claims') }}
),

mart as (
    select coalesce(sum(claim_count), 0) as claim_count,
        coalesce(sum(reported_incurred_loss_and_alae), 0) as incurred_amount
    from {{ ref('mart_claims_monthly') }}
)

select fact.*, mart.claim_count as mart_claim_count, mart.incurred_amount as mart_incurred_amount
from fact cross join mart
where fact.claim_count != mart.claim_count or fact.incurred_amount != mart.incurred_amount
