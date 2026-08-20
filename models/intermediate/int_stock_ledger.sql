with stock_moves as (
    select * from {{ ref('stg_stock_moves') }}
),

ledger as (
    select
        stock_move_id,
        product_id,
        moved_at,
        reason,
        quantity_delta,
        sum(quantity_delta) over (
            partition by product_id
            order by moved_at, stock_move_id
            rows between unbounded preceding and current row
        ) as balance
    from stock_moves
)

select * from ledger
