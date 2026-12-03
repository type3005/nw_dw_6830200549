
-- grain: 1 แถว = สินค้า 1 รายการในใบสั่งซื้อ 1 ใบ

with order_details as (

    -- รวมรายการสินค้าจากระบบปัจจุบัน
    select
        order_id,
        product_id,
        quantity,
        unit_price,
        status_id,
        cast(purchase_order_id as varchar) as purchase_order_id,
        cast(inventory_id as varchar) as inventory_id,
        source_system,
        order_detail_id,
        discount,
        date_allocated
    from {{ ref('stg_order_details') }}

    union all

    -- รวมรายการสินค้าจากระบบเดิม
    select
        order_id,
        product_id,
        quantity,
        unit_price,
        status_id,
        cast(purchase_order_id as varchar) as purchase_order_id,
        cast(inventory_id as varchar) as inventory_id,
        source_system,
        order_detail_id,
        discount,
        date_allocated
    from {{ ref('stg_legacy_order_details') }}

),

orders as (

    -- รวมใบสั่งซื้อจากระบบปัจจุบัน
    select
        order_id,
        customer_id,
        employee_id,
        shipper_id,
        source_system,
        order_date,
        shipped_date,
        paid_date
    from {{ ref('stg_orders') }}

    union all

    -- รวมใบสั่งซื้อจากระบบเดิม
    select
        order_id,
        customer_id,
        employee_id,
        shipper_id,
        source_system,
        order_date,
        shipped_date,
        paid_date
    from {{ ref('stg_legacy_orders') }}

)

select

    -- Dimension keys
    cast(strftime(o.order_date, '%Y%m%d') as integer)
        as order_date_key,

    dc.customer_key,
    de.employee_key,
    dp.product_key,
    coalesce(ds.shipper_key, 0) as shipper_key,

    -- Degenerate dimensions
    od.source_system,
    od.order_id,

    -- Measures
    od.quantity,
    od.unit_price,
    od.discount,

    od.quantity * od.unit_price * (1 - od.discount)
        as net_amount,

    -- Other details
    od.status_id,
    od.date_allocated,
    od.purchase_order_id,
    od.inventory_id,
    o.shipped_date,
    o.paid_date,

    current_timestamp as insertion_timestamp

from order_details od

-- จับคู่รายการสินค้ากับใบสั่งซื้อ
join orders o
    on od.order_id = o.order_id
    and od.source_system = o.source_system

-- เชื่อม Dimension
join {{ ref('dim_customer') }} dc
    on o.customer_id = dc.customer_id

join {{ ref('dim_employee') }} de
    on o.employee_id = de.employee_id

join {{ ref('dim_product') }} dp
    on od.product_id = dp.product_id

-- ต้องใช้ LEFT JOIN เพื่อไม่ให้รายการที่ไม่มี shipper หายไป
left join {{ ref('dim_shipper') }} ds
    on o.shipper_id = ds.shipper_id

