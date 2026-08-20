with source as (
    select * from {{ source('dbtlib_inventory', 'raw_products') }}
),

renamed as (
    select
        product_id,
        product_name,
        category,
        cast(unit_cost as decimal(10, 2)) as unit_cost,
        cast(unit_price as decimal(10, 2)) as unit_price
    from source
)

select * from renamed
