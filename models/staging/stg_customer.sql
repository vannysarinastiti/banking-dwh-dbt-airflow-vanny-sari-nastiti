{{ config(
    materialized='view',
    tags=['staging', 'customer']
) }}

WITH source AS (
    SELECT * FROM {{ ref('customers') }}
),

cleaned AS (
    SELECT
        customer_id::integer                               as customer_id,
        upper(first_name)                                  as first_name,
        upper(last_name)                                   as last_name,
        upper(first_name || ' ' || last_name)              as full_name,
        date_of_birth::date                                as date_of_birth,
        upper(gender)                                      as gender,
        upper(email)                                       as email,
        upper(phone)                                       as phone,
        upper(address)                                     as address,
        upper(city)                                        as city,
        upper(province)                                    as province,
        upper(postal_code)                                 as postal_code,
        upper(occupation)                                  as occupation,
        upper(income_level)                                as income_level,
        upper(risk_rating)                                 as risk_rating,
        registration_date::timestamp                       as registration_date,
        last_updated::timestamp                            as last_updated
    FROM source
)

SELECT * FROM cleaned