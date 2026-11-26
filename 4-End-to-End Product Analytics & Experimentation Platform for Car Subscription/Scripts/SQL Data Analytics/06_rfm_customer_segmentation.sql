/*******************************************************************************
* File: 06_rfm_customer_segmentation.sql
* Description: Custom RFM Analysis calculating signup-to-booking Recency, 
*              completed booking Frequency, Monetary values, and segment categorization.
*******************************************************************************/

-- 1. Identify successful orders & payments for each customer
WITH successful_orders AS (
    SELECT 
        e.user_id,
        e.session_id,
        e.event_ts AS payment_ts,
        ISNULL(TRY_CAST(JSON_VALUE(e.properties, '$.amount') AS DECIMAL(10,2)), 1500.00) AS booking_amount
    FROM events e
    WHERE e.event_name = 'payment_succeeded'
),

-- 2. Summarize order frequency, monetary amount, and first payment timestamp per user
user_order_summary AS (
    SELECT 
        user_id,
        MIN(payment_ts) AS first_payment_ts,
        COUNT(DISTINCT session_id) AS frequency,
        SUM(booking_amount) AS monetary
    FROM successful_orders
    GROUP BY user_id
),

-- 3. Combine user signup details to calculate Recency (days from signup to first booking)
rfm_calculated AS (
    SELECT 
        u.user_id,
        u.country,
        u.signup_ts,
        uos.first_payment_ts,
        DATEDIFF(day, u.signup_ts, uos.first_payment_ts) AS recency_days_from_signup,
        ISNULL(uos.frequency, 0) AS frequency,
        ISNULL(uos.monetary, 0.00) AS monetary
    FROM users u
    LEFT JOIN user_order_summary uos ON u.user_id = uos.user_id
)

-- 4. Final Query & Customer Segmentation
SELECT 
    user_id,
    country,
    signup_ts,
    first_payment_ts,
    recency_days_from_signup,
    frequency,
    monetary,
    CASE 
        WHEN frequency >= 3 AND monetary >= 4500 THEN 'High Value VIP Customer'
        WHEN frequency BETWEEN 1 AND 2 AND recency_days_from_signup <= 7 THEN 'Fast Converting New User'
        WHEN frequency BETWEEN 1 AND 2 AND recency_days_from_signup > 7 THEN 'Slow Converting User'
        WHEN frequency = 0 THEN 'Registered Non-Converted User'
        ELSE 'Regular Customer'
    END AS customer_rfm_segment
FROM rfm_calculated
ORDER BY monetary DESC, frequency DESC;
