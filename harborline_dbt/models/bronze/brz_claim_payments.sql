select
    *,
    '{{ source("harborline", "claim_payments") }}' as _source_relation
from {{ source('harborline', 'claim_payments') }}
