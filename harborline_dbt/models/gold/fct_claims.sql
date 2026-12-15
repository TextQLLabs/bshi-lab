with payments_by_claim as (
    select
        claim_id,
        count(*) as payment_count,
        sum(amount) as payment_ledger_amount,
        min(payment_date) as first_payment_date,
        max(payment_date) as latest_payment_date
    from {{ ref('slv_claim_payments') }}
    group by claim_id
)

select
    claims.*,
    coalesce(payments.payment_count, 0) as payment_count,
    case
        when payments.claim_id is null then cast(0 as numeric)
        else payments.payment_ledger_amount
    end as payment_ledger_amount,
    payments.first_payment_date,
    payments.latest_payment_date,
    claims.paid_loss + claims.paid_alae as reported_paid_loss_and_alae
from {{ ref('slv_claims') }} as claims
left join payments_by_claim as payments
    on claims.claim_id = payments.claim_id
