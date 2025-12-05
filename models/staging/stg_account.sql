{{ config(
    materialized='view',
    tags=['staging', 'account']
) }}

WITH source AS (
    SELECT * FROM {{ ref('accounts') }}
),

cleaned AS (
    SELECT
        account_id::integer                                as account_id,
        customer_id::integer                               as customer_id,
        upper(account_number)                              as account_number,
        upper(account_type)                                as account_type,
        upper(account_status)                              as account_status,
        open_date::date                                    as open_date,
        nullif(upper(close_date),'')::date                 as close_date,
        branch_id::integer                                 as branch_id,
        upper(branch_name)                                 as branch_name,
        interest_rate::double                              as interest_rate,
        minimum_balance::double                            as minimum_balance,
        current_balance::double                            as current_balance,
        upper(currency)                                    as currency,
        last_transaction_date::timestamp                   as last_transaction_date
    FROM source
)

SELECT * FROM cleaned