select
    date_trunc(loss_date, month) as loss_month,
    line_of_business,
    state_code,
    count(*) as claim_count,
    countif(claim_status in ('closed', 'closed_without_payment')) as closed_claim_count,
    countif(is_catastrophe) as catastrophe_claim_count,
    sum(paid_loss) as reported_paid_loss,
    sum(paid_alae) as reported_paid_alae,
    sum(incurred_loss) as reported_incurred_loss,
    sum(incurred_loss_and_alae) as reported_incurred_loss_and_alae,
    sum(payment_count) as payment_count,
    sum(payment_ledger_amount) as payment_ledger_amount
from {{ ref('fct_claims') }}
group by loss_month, line_of_business, state_code
