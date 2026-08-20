with ledger as (
    select
        product_id,
        moved_at,
        cast(moved_at as date) as moved_date,
        balance
    from {{ ref('int_stock_ledger') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

date_bounds as (
    select
        min(moved_date) as min_date,
        max(moved_date) as max_date
    from ledger
),

date_spine as (
    select unnest(generate_series(min_date, max_date, interval 1 day))::date as snapshot_date
    from date_bounds
),

product_days as (
    select
        date_spine.snapshot_date,
        products.product_id,
        products.product_name
    from date_spine
    cross join products
),

stock_snapshot as (
    select
        product_days.snapshot_date,
        product_days.product_id,
        product_days.product_name,
        ledger.balance as stock_on_hand
    from product_days
    asof left join ledger
        on product_days.product_id = ledger.product_id
        and product_days.snapshot_date >= ledger.moved_date
)

select
    snapshot_date,
    product_id,
    product_name,
    coalesce(stock_on_hand, 0) as stock_on_hand
from stock_snapshot
order by snapshot_date, product_id
