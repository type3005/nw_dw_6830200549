
  
  create view "northwind_dw"."main_staging"."stg_legacy_orders__dbt_tmp" as (
    SELECT
    * EXCLUDE (
        id,
        status_id,
        order_date,
        shipped_date,
        paid_date
    ),

    'legacy' AS source_system,

    id AS order_id,

    TRY_CAST(
        NULLIF(TRIM(CAST(order_date AS VARCHAR)), '')
        AS DATE
    ) AS order_date,

    TRY_CAST(
        NULLIF(TRIM(CAST(shipped_date AS VARCHAR)), '')
        AS DATE
    ) AS shipped_date,

    TRY_CAST(
        NULLIF(TRIM(CAST(paid_date AS VARCHAR)), '')
        AS DATE
    ) AS paid_date,

    status_id AS order_status_id

FROM "northwind_dw"."raw"."legacy_orders"
  );
