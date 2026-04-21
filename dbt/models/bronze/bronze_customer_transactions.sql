select
    raw_record:transaction_id::string as transaction_id,
    raw_record:customer_id::string as customer_id,
    raw_record:transaction_date::date as transaction_date,
    raw_record:amount::number(18,2) as amount,
    raw_record:currency::string as currency,
    source_file_name,
    ingested_at
from {{ source('bronze', 'raw_customer_transactions') }}
