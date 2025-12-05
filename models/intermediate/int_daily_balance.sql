{{ config(
    materialized='table',
    tags=['intermediate', 'daily_balance']
) }}

WITH tx AS (
    SELECT
        account_id,
        transaction_date,
        balance_after
    FROM {{ ref('stg_transaction') }}
),

last_tx_per_day AS (
    SELECT
        account_id,
        transaction_date,
        MAX(balance_after) AS end_of_day_balance
    FROM tx
    GROUP BY account_id, transaction_date
),

date_spine AS (
    SELECT 
        ds.unnest::date AS transaction_date
    FROM UNNEST(
        generate_series(
            (SELECT MIN(transaction_date) FROM tx),
            (SELECT MAX(transaction_date) FROM tx),
            INTERVAL 1 DAY
        )
    ) AS ds
),

account_calendar AS (
    SELECT
        a.account_id,
        d.transaction_date
    FROM {{ ref('stg_account') }} a
    CROSS JOIN date_spine d
),

joined AS (
    SELECT
        ac.account_id,
        ac.transaction_date,
        l.end_of_day_balance
    FROM account_calendar ac
    LEFT JOIN last_tx_per_day l
        ON ac.account_id = l.account_id
       AND ac.transaction_date = l.transaction_date
),

filled AS (
    SELECT
        account_id,
        transaction_date,
        COALESCE(
            end_of_day_balance,
            LAG(end_of_day_balance) OVER (
                PARTITION BY account_id ORDER BY transaction_date
            )
        ) AS daily_balance
    FROM joined
)

SELECT *
FROM filled
ORDER BY account_id, transaction_date
