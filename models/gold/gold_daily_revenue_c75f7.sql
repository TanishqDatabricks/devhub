{{ config(materialized='table') }}

select
    order_date,
    count(*) as total_orders,
    sum(case when status in ('paid', 'shipped') then 1 else 0 end) as revenue_orders,
    cast(
        sum(case when status in ('paid', 'shipped') then amount else 0 end)
        as decimal(18, 2)
    ) as daily_revenue,
    cast(avg(amount) as decimal(18, 2)) as average_order_amount,
    count(distinct customer_id) as distinct_customers,
    current_timestamp() as refreshed_at
from {{ ref('silver_orders_c75f7') }}
group by order_date

