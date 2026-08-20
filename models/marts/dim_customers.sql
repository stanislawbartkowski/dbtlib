with customers as (
    select * from {{ ref('stg_customers') }}
),

order_items as (
    select * from {{ ref('int_order_items') }}
),

customer_orders as (
    select
        customer_id,
        min(ordered_at) as first_order_at,
        max(ordered_at) as most_recent_order_at,
        count(distinct order_id) as number_of_orders
    from order_items
    where order_status != 'cancelled'
    group by customer_id
),

customer_spend as (
    select
        customer_id,
        sum(line_amount) as lifetime_value
    from order_items
    where order_status != 'cancelled'
    group by customer_id
),

final as (
    select
        customers.customer_id,
        customers.first_name,
        customers.last_name,
        customers.email,
        customer_orders.first_order_at,
        customer_orders.most_recent_order_at,
        coalesce(customer_orders.number_of_orders, 0) as number_of_orders,
        coalesce(customer_spend.lifetime_value, 0) as lifetime_value
    from customers
    left join customer_orders on customers.customer_id = customer_orders.customer_id
    left join customer_spend on customers.customer_id = customer_spend.customer_id
)

select * from final
