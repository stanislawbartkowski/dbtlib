with source as (
    select * from {{ source('dbtlib_crm', 'raw_customers') }}
),

renamed as (
    select
        customer_id,
        first_name,
        last_name,
        email,
        source_system,
        cast(created_at as timestamp) as created_at,
        cast(_loaded_at as timestamp) as loaded_at
    from source
),

deduped as (
    select *
    from renamed
    qualify row_number() over (
        partition by customer_id
        order by loaded_at desc
    ) = 1
)

select * from deduped
