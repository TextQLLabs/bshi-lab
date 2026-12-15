select
    nullif(trim(payment_id), '') as payment_id,
    nullif(trim(claim_id), '') as claim_id,
    safe_cast(payment_date as date) as payment_date,
    lower(nullif(trim(payment_type), '')) as payment_type,
    lower(nullif(trim(payee_type), '')) as payee_type,
    nullif(trim(vendor_id), '') as vendor_id,
    {{ harborline_money('amount') }} as amount,
    safe_cast(is_supplement as bool) as is_supplement,
    nullif(trim(approved_by_adjuster_id), '') as approved_by_adjuster_id,
    nullif(trim(invoice_number), '') as invoice_number,
    nullif(trim(payment_method), '') as payment_method,
    nullif(trim(second_approver_id), '') as second_approver_id,
    nullif(trim(payment_system), '') as payment_system,
    _source_relation
from {{ ref('brz_claim_payments') }}
