
SELECT
    * EXCLUDE (id, supplier_ids, discontinued, category),

    id AS product_id,

    TRY_CAST(
        SPLIT_PART(CAST(supplier_ids AS VARCHAR), ';', 1)
        AS INTEGER
    ) AS supplier_id,

    TRY_CAST(discontinued AS BOOLEAN) AS discontinued,

    CASE
        WHEN category = 'Dairy `dl_northwind`.`products`'
        THEN 'Dairy products'
        ELSE category
    END AS category

FROM {{ source('raw', 'products') }}
