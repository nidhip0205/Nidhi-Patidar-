-- ============================================================================
-- Project 2: UPI & Digital Payment Fraud Anomaly Detection (SQL Rule Audit)
-- Author: Nidhi Patidar
-- ============================================================================

-- 1. Deduplicate & Standardize Transaction Amounts and Timestamps
WITH cleaned_tx AS (
    SELECT DISTINCT ON (tx_id)
        tx_id,
        user_id,
        TO_TIMESTAMP(
            CASE
                WHEN tx_timestamp LIKE '%/%' THEN TO_CHAR(TO_TIMESTAMP(tx_timestamp, 'DD/MM/YYYY HH24:MI'), 'YYYY-MM-DD HH24:MI:SS')
                WHEN tx_timestamp ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}' THEN TO_CHAR(TO_TIMESTAMP(tx_timestamp, 'DD-MM-YYYY HH24:MI'), 'YYYY-MM-DD HH24:MI:SS')
                ELSE tx_timestamp
            END,
            'YYYY-MM-DD HH24:MI:SS'
        ) AS tx_dt,
        merchant_category,
        payment_channel,
        INITCAP(TRIM(city)) AS city_clean,
        CAST(REPLACE(REPLACE(amount_raw, 'INR ', ''), ',', '') AS NUMERIC(12,2)) AS amount_inr,
        COALESCE(NULLIF(device_id, ''), 'UNKNOWN_DEVICE') AS device_id,
        is_new_device,
        tx_count_1h,
        is_fraud
    FROM upi_transactions_raw
    ORDER BY tx_id
),

-- 2. Compute User Baseline Spend & Flag Multi-Signal Anomalies
scored_tx AS (
    SELECT
        *,
        EXTRACT(HOUR FROM tx_dt) AS tx_hour,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amount_inr) OVER (PARTITION BY user_id) AS user_median_amt,
        CASE
            WHEN (tx_count_1h >= 4 AND amount_inr >= 10000)
              OR (is_new_device = 1 AND amount_inr >= 15000)
              OR (EXTRACT(HOUR FROM tx_dt) < 5 AND amount_inr >= 12000 AND (tx_count_1h >= 3 OR is_new_device = 1))
            THEN 1 ELSE 0
        END AS alert_flagged
    FROM cleaned_tx
)

-- 3. Fraud Capture & False Positive Summary by Payment Channel
SELECT
    payment_channel,
    COUNT(*) AS total_tx,
    SUM(is_fraud) AS actual_fraud_tx,
    SUM(alert_flagged) AS alerted_tx,
    SUM(CASE WHEN alert_flagged = 1 AND is_fraud = 1 THEN 1 ELSE 0 END) AS true_positives,
    ROUND(
        SUM(CASE WHEN alert_flagged = 1 AND is_fraud = 1 THEN 1 ELSE 0 END) * 100.0
        / NULLIF(SUM(is_fraud), 0),
        1
    ) AS fraud_recall_pct,
    ROUND(
        SUM(CASE WHEN alert_flagged = 1 AND is_fraud = 1 THEN amount_inr ELSE 0 END) * 100.0
        / NULLIF(SUM(CASE WHEN is_fraud = 1 THEN amount_inr ELSE 0 END), 0),
        1
    ) AS fraud_value_captured_pct
FROM scored_tx
GROUP BY payment_channel
ORDER BY actual_fraud_tx DESC;
