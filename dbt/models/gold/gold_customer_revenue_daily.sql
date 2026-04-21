select
    customer_id,
    transaction_date,
    sum(amount) as daily_revenue
from {{ ref('silver_customer_transactions') }}
group by customer_id, transaction_date
