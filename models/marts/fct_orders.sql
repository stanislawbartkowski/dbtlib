with orders as (
    select * from {{ ref('stg_orders') }}
),

order_items as (
    select * from {{ ref('int_order_items') }}
),

order_agg as (
    select
        order_id,
        count(*) as item_count,
        sum(quantity) as total_quantity,
        sum(line_amount) as order_amount,
        sum(line_margin) as order_margin
    from order_items
    group by order_id
),

final as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_status,
        orders.ordered_at,
        coalesce(order_agg.item_count, 0) as item_count,
        coalesce(order_agg.total_quantity, 0) as total_quantity,
        coalesce(order_agg.order_amount, 0) as order_amount,
        coalesce(order_agg.order_margin, 0) as order_margin
    from orders
    left join order_agg on orders.order_id = order_agg.order_id
)

select * from final
