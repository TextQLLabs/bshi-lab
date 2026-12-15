with claims as (
    select count(*) as claim_count, coalesce(sum(incurred_loss_and_alae), 0) as incurred_amount
    from {{ ref('slv_claims') }}
),

fact as (
    select count(*) as claim_count, coalesce(sum(incurred_loss_and_alae), 0) as incurred_amount
    from {{ ref('fct_claims') }}
)

select claims.*, fact.claim_count as fact_claim_count, fact.incurred_amount as fact_incurred_amount
from claims cross join fact
where claims.claim_count != fact.claim_count
    or claims.incurred_amount != fact.incurred_amount
