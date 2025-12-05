{{ config(
    materialized='table',
    tags=['mart', 'dimension']
) }}

WITH src AS (
    SELECT *
    FROM {{ ref('stg_customer') }}
)

SELECT
    customer_id,
    full_name,
    email,
    phone,
    gender,
    date_of_birth,
    address,
    city,
    province,
    postal_code,
    occupation,
    income_level,
    risk_rating,
    registration_date,
    last_updated
FROM src
