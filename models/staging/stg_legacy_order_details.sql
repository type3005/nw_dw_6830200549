
SELECT
    * EXCLUDE (
        id,
        discount,
        date_allocated
    ),

    'legacy' AS source_system,

    id AS order_detail_id,

    TRY_CAST(discount AS DECIMAL(10, 4)) AS discount,

    TRY_CAST(
        NULLIF(TRIM(CAST(date_allocated AS VARCHAR)), '')
        AS DATE
    ) AS date_allocated

FROM {{ source('raw', 'legacy_order_details') }}
