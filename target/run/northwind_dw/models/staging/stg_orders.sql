
  
  create view "northwind_dw"."main_staging"."stg_orders__dbt_tmp" as (
    SELECT
    * EXCLUDE (
        id,
        status_id,
        order_date,
        shipped_date,
        paid_date
    ),

    'current' AS source_system,

    id AS order_id,

    TRY_STRPTIME(
        NULLIF(TRIM(CAST(order_date AS VARCHAR)), ''),
        '%m/%d/%Y'
    )::DATE AS order_date,

    TRY_STRPTIME(
        NULLIF(TRIM(CAST(shipped_date AS VARCHAR)), ''),
        '%m/%d/%Y'
    )::DATE AS shipped_date,

    TRY_STRPTIME(
        NULLIF(TRIM(CAST(paid_date AS VARCHAR)), ''),
        '%m/%d/%Y'
    )::DATE AS paid_date,

    status_id AS order_status_id

FROM "northwind_dw"."raw"."orders"
  );
