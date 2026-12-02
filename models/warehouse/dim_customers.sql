WITH customers AS (
    SELECT *
    FROM {{ ref('stg_customers') }}
)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY customer_id
    ) AS customer_key,

    customer_id,
    company ,
    last_name ,                
    first_name ,      
    email_address ,                        
    job_title    ,    
    business_phone ,                    
    home_phone    ,      
    mobile_phone ,                        
    fax_number,                             
    address ,        
    city  ,              
    state_province ,
    zip_postal_code ,                               
    country_region  ,                             
    web_page   ,                                 
    notes    ,                                    
    attachments ,

    CURRENT_TIMESTAMP AS load_dttm

FROM customers