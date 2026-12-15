select
    *,
    '{{ source("harborline", "claims") }}' as _source_relation
from {{ source('harborline', 'claims') }}
