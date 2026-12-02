WITH shippers AS (
    SELECT *
    FROM {{ ref('stg_shippers') }}
),

real_shippers AS (
    SELECT
        ROW_NUMBER() OVER (
            ORDER BY shipper_id
        ) AS shipper_key,

        shipper_id,
        shipper_company,
        last_name ,                                
        first_name ,                                  
        email_address ,                                
        job_title  ,                                  
        business_phone ,                              
        home_phone ,                                   
        mobile_phone ,                          
        fax_number ,                                 
        address ,                                    
        city  ,                                     
        state_province ,                             
        zip_postal_code ,                             
        country_region   ,                            
        web_page   ,                                  
        notes   ,                                     
        attachments ,
        CURRENT_TIMESTAMP AS load_dttm

    FROM shippers
),

unknown_shipper AS (
    SELECT
        0 AS shipper_key,
        CAST(NULL AS BIGINT) AS shipper_id,
        'Unknown' AS shipper_company,
        CAST(NULL AS VARCHAR) AS last_name,
        CAST(NULL AS VARCHAR) AS first_name,
        CAST(NULL AS VARCHAR) AS email_address,
        CAST(NULL AS VARCHAR) AS job_title,
        CAST(NULL AS VARCHAR) AS business_phone,
        CAST(NULL AS VARCHAR) AS home_phone,
        CAST(NULL AS VARCHAR) AS mobile_phone,
        CAST(NULL AS VARCHAR) AS fax_number,
        CAST(NULL AS VARCHAR) AS address,
        CAST(NULL AS VARCHAR) AS city,
        CAST(NULL AS VARCHAR) AS state_province,
        CAST(NULL AS BIGINT) AS zip_postal_code,
        CAST(NULL AS VARCHAR) AS country_region,
        CAST(NULL AS VARCHAR) AS web_page,
        CAST(NULL AS VARCHAR) AS notes,
        CAST(NULL AS VARCHAR) AS attachments,
        
        CURRENT_TIMESTAMP AS load_dttm
)

SELECT *
FROM unknown_shipper

UNION ALL

SELECT *
FROM real_shippers