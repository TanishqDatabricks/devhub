{{ config(materialized='table') }}

with typed as (
    select
        source_record_id,
        try_cast(order_id as bigint) as order_id,
        try_cast(customer_id as bigint) as customer_id,
        try_cast(order_timestamp as timestamp) as order_timestamp,
        try_cast(amount as decimal(12, 2)) as amount,
        lower(trim(status)) as status,
        ingested_at
    from {{ ref('bronze_orders_c75f7') }}
),
valid as (
    select *
    from typed
    where order_id is not null
      and customer_id is not null
      and order_timestamp is not null
      and amount > 0
      and status in ('placed', 'paid', 'shipped', 'cancelled')
),
ranked as (
    select
        *,
        row_number() over (
            partition by order_id
            order by source_record_id desc
        ) as duplicate_rank
    from valid
)

select
    order_id,
    customer_id,
    order_timestamp,
    cast(order_timestamp as date) as order_date,
    amount,
    status,
    case
        when amount < 50 then 'small'
        when amount < 250 then 'medium'
        else 'large'
    end as order_size,
    source_record_id,
    ingested_at
from ranked
where duplicate_rank = 1

