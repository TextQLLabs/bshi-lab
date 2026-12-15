with ledger as (
    select count(*) as payment_count, coalesce(sum(amount), 0) as amount
    from {{ ref('slv_claim_payments') }}
),

fact as (
    select coalesce(sum(payment_count), 0) as payment_count, coalesce(sum(payment_ledger_amount), 0) as amount
    from {{ ref('fct_claims') }}
)

select ledger.*, fact.payment_count as fact_payment_count, fact.amount as fact_amount
from ledger cross join fact
where ledger.payment_count != fact.payment_count or ledger.amount != fact.amount
