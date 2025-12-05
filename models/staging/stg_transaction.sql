{{ config(
    materialized='view',
    tags=['staging','transaction']
) }}

WITH source AS (
    SELECT * FROM {{ ref('transactions') }}
),

cleaned AS (
    SELECT
        transaction_id::integer                             as transaction_id,
        account_id::integer                                 as account_id,
        transaction_date::date                              as transaction_date,
        transaction_time::time                              as transaction_time,
        upper(transaction_type)                             as transaction_type,
        amount::double                                      as amount,
        balance_after::double                               as balance_after,
        upper(merchant_name)                                as merchant_name,
        upper(merchant_category)                            as merchant_category,
        upper(channel)                                      as channel,
        upper(location)                                     as location,
        upper(description)                                  as description,
        upper(status)                                       as status
    FROM source
)

SELECT * FROM cleaned
