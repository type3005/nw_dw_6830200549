WITH employees AS (
    SELECT *
    FROM {{ ref('stg_employees') }}
)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY employee_id
    ) AS employee_key,

    employee_id,
    company ,                                     
    last_name ,                                   
    first_name ,                                  
    email_address ,                               
    job_title   ,                                 
    business_phone ,                              
    home_phone   ,                                
    mobile_phone  ,                               
    fax_number  ,                                 
    address   ,                                   
    city    ,                                     
    state_province ,                              
    zip_postal_code ,                              
    country_region   ,                            
    web_page    ,                           
    notes    ,                      
    attachments ,
    CURRENT_TIMESTAMP AS load_dttm

FROM employees