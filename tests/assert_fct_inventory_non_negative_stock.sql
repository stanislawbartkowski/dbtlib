select *
from {{ ref('fct_inventory') }}
where stock_on_hand < 0
