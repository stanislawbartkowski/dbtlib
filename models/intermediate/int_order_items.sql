with order_items as (
    select * from {{ ref('stg_order_items') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

priced as (
    select
        order_items.order_item_id,
        order_items.order_id,
        orders.customer_id,
        orders.order_status,
        orders.ordered_at,
        order_items.product_id,
        products.product_name,
        products.category,
        order_items.quantity,
        order_items.unit_price,
        products.unit_cost,
        order_items.quantity * order_items.unit_price as line_amount,
        order_items.quantity * (order_items.unit_price - products.unit_cost) as line_margin
    from order_items
    inner join products on order_items.product_id = products.product_id
    inner join orders on order_items.order_id = orders.order_id
)

select * from priced
