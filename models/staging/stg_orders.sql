with source as (
    select * from {{ source('dbtlib_ecommerce', 'raw_orders') }}
),

renamed as (
    select
        order_id,
        customer_id,
        lower(trim(status)) as order_status,
        cast(ordered_at as timestamp) as ordered_at
    from source
)

select * from renamed
