with source as (
    select * from {{ source('dbtlib_ecommerce', 'raw_order_items') }}
),

renamed as (
    select
        order_item_id,
        order_id,
        product_id,
        cast(quantity as integer) as quantity,
        cast(unit_price as decimal(10, 2)) as unit_price
    from source
)

select * from renamed
