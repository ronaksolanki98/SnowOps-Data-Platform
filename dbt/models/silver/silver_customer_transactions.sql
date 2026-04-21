select
    transaction_id,
    customer_id,
    transaction_date,
    amount,
    currency,
    source_file_name,
    ingested_at as loaded_at
from {{ ref('bronze_customer_transactions') }}
where transaction_id is not null
  and customer_id is not null
