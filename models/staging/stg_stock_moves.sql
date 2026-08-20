with source as (
    select * from {{ source('dbtlib_inventory', 'raw_stock_moves') }}
),

renamed as (
    select
        stock_move_id,
        product_id,
        cast(moved_at as timestamp) as moved_at,
        cast(quantity_delta as integer) as quantity_delta,
        lower(trim(reason)) as reason
    from source
)

select * from renamed
