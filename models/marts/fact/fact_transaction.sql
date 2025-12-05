{{ config(
    materialized='table',
    tags=['marts', 'transaction']
) }}

WITH tx AS (
    SELECT * FROM {{ ref('stg_transaction') }}
),

account AS (
    SELECT
        account_id,
        customer_id,
        account_type,
        account_status,
        branch_id,
        branch_name,
        currency
    FROM {{ ref('stg_account') }}
),

customer AS (
    SELECT
        customer_id,
        full_name,
        gender,
        city,
        province,
        occupation,
        income_level,
        risk_rating
    FROM {{ ref('stg_customer') }}
),

enriched AS (
    SELECT
        /* Transaction grain */
        t.transaction_id,
        t.account_id,
        t.transaction_date,
        t.transaction_time,
        t.transaction_type,
        t.amount,
        t.balance_after,
        t.merchant_name,
        t.merchant_category,
        t.channel,
        t.location,
        t.status,

        /* Account attributes */
        a.customer_id,
        a.account_type,
        a.account_status,
        a.branch_id,
        a.branch_name,
        a.currency,

        /* Customer attributes */
        c.full_name,
        c.gender,
        c.city,
        c.province,
        c.occupation,
        c.income_level,
        c.risk_rating
    FROM tx t
    LEFT JOIN account a ON t.account_id = a.account_id
    LEFT JOIN customer c ON a.customer_id = c.customer_id
)

SELECT *
FROM enriched
