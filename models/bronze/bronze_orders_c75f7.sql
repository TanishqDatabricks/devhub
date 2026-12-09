{{ config(materialized='table') }}

with generated as (
    select
        cast(id as bigint) as source_sequence,
        rand() as customer_random,
        rand() as amount_random,
        rand() as date_random,
        rand() as status_random
    from range(5000)
)

select
    concat('src-', lpad(cast(source_sequence as string), 6, '0')) as source_record_id,
    cast(
        case
            when pmod(source_sequence, 997) = 0 then source_sequence - 1
            else source_sequence
        end as string
    ) as order_id,
    case
        when pmod(source_sequence, 809) = 0 then null
        else cast(cast(floor(customer_random * 800) + 1 as bigint) as string)
    end as customer_id,
    date_format(
        dateadd(day, -cast(floor(date_random * 90) as int), current_timestamp()),
        'yyyy-MM-dd HH:mm:ss'
    ) as order_timestamp,
    cast(
        case
            when pmod(source_sequence, 773) = 0 then cast(-1.00 as decimal(12, 2))
            else cast(round(amount_random * 500 + 5, 2) as decimal(12, 2))
        end as string
    ) as amount,
    case
        when pmod(source_sequence, 719) = 0 then 'unknown'
        else element_at(
            array('placed', 'paid', 'shipped', 'cancelled'),
            cast(floor(status_random * 4) + 1 as int)
        )
    end as status,
    current_timestamp() as ingested_at
from generated

