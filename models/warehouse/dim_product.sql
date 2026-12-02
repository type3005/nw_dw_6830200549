with products as (
    select  * from{{ ref('stg_products')}}
),

suppliers as (
    select * from {{ ref('stg_suppliers')}}
),
select
    row_number() over (order by p.product_id) as product_key,
    p.product_id,
    p.product_code,
    p.product_name,
    p.description,
    p.supplier_id,
    coalesce(s.supplier_company, 'N/A') as supplier_company,
    p.category,
    p.standard_cost,
    p.list_price,
    p.quantity_per_unit,
    p.reorder_level,
    p.target_level,
    p.minimum_reorder_quantity,
    p.discontinued,
    current_timestamp() as load_dttm

from products p
left join suppliers s on s.supplier_id = p.supplier_id