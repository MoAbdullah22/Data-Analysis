/*******************************************************************************
* FILE 3: EXECUTIVE KPIS & USD REVENUE FINANCIAL RECONCILIATION
* Description: Calculates transaction volume metrics, conversion/drop-off rates, 
*              and converts SAR/AED/QAR revenue to standardized USD amounts.
*******************************************************************************/

/*******************************************************************************
* CORE EXECUTIVE KPI REPORT
* Description: Computes core net transactions, successful conversions, 
*              overall conversion rate (88.10%), and drop-off rate (11.90%).
*******************************************************************************/

WITH CoreCalculations AS (
    SELECT 
        (SELECT COUNT(*) FROM #user_transactions) AS total_gateway_logs,
        COUNT(DISTINCT booking_id) AS total_net_transactions,
        SUM(CASE WHEN transaction_lifecycle_status IN ('subscription_active_ongoing', 'subscription_concluded_successfully') THEN 1 ELSE 0 END) AS total_successful_payments
    FROM #user_transactions
),
MetricsFormatted AS (
    SELECT 
        total_gateway_logs AS val_1,
        total_net_transactions AS val_2,
        total_successful_payments AS val_3,
        ROUND((CAST(total_successful_payments AS FLOAT) / total_net_transactions) * 100, 2) AS conversion_rate_val,
        ROUND(100 - (CAST(total_successful_payments AS FLOAT) / total_net_transactions) * 100, 2) AS drop_off_rate_val
    FROM CoreCalculations
)
SELECT 1 AS sort_order, '1. Total Payment Gateway Logs (All Payment Attempts)' AS metric_description, CAST(val_1 AS VARCHAR(50)) AS metric_value FROM MetricsFormatted
UNION ALL
SELECT 2, '2. Net Unique Booking Transactions', CAST(val_2 AS VARCHAR(50)) FROM MetricsFormatted
UNION ALL
SELECT 3, '3. Total Successful Payment Conversions', CAST(val_3 AS VARCHAR(50)) FROM MetricsFormatted
UNION ALL
SELECT 4, '4. Overall Conversion Rate (%)', CAST(conversion_rate_val AS VARCHAR(50)) + '%' FROM MetricsFormatted
UNION ALL
SELECT 5, '5. Overall Drop-off Rate (%)', CAST(drop_off_rate_val AS VARCHAR(50)) + '%' FROM MetricsFormatted
ORDER BY sort_order;


/*******************************************************************************
* NET REVENUE & COLLECTION KPI REPORT (BASED ON 25,070 BOOKINGS)
* Description: Calculates potential, collected, and lost revenue strictly based 
*              on net unique bookings (25,070) and approved successes (22,086).
*******************************************************************************/

WITH ConvertedTransactions AS (
    SELECT 
        booking_id,
        transaction_lifecycle_status,
        -- Standardize currencies by converting all values to USD
        CASE 
            WHEN UPPER(currency) = 'SAR' THEN amount / 3.75
            WHEN UPPER(currency) = 'AED' THEN amount / 3.6725
            WHEN UPPER(currency) = 'QAR' THEN amount / 3.64
            ELSE amount 
        END AS amount_in_usd
    FROM #user_transactions
),
BookingUniqueAmounts AS (
    -- Get net financial value per unique booking (out of 25,070 total net bookings)
    SELECT 
        booking_id,
        MAX(amount_in_usd) AS booking_amount_usd,
        -- Did the booking conclude successfully (Approved / Concluded or Active)?
        MAX(CASE WHEN transaction_lifecycle_status IN ('subscription_active_ongoing', 'subscription_concluded_successfully') THEN 1 ELSE 0 END) AS is_successful
    FROM ConvertedTransactions
    GROUP BY booking_id
),
FinancialSummary AS (
    SELECT 
        -- 1. Total potential revenue for all 25,070 net bookings
        SUM(booking_amount_usd) AS total_potential_revenue_usd,
        
        -- 2. Total collected revenue for the 22,086 approved bookings
        SUM(CASE WHEN is_successful = 1 THEN booking_amount_usd ELSE 0 END) AS total_collected_revenue_usd,
        
        -- 3. Total lost revenue for the remaining drop-offs
        SUM(CASE WHEN is_successful = 0 THEN booking_amount_usd ELSE 0 END) AS total_lost_revenue_usd
    FROM BookingUniqueAmounts
),
FormattedFinancials AS (
    SELECT 
        CAST(ROUND(total_potential_revenue_usd, 2) AS DECIMAL(18,2)) AS val_1,
        CAST(ROUND(total_collected_revenue_usd, 2) AS DECIMAL(18,2)) AS val_2,
        CAST(ROUND(total_lost_revenue_usd, 2) AS DECIMAL(18,2)) AS val_3
    FROM FinancialSummary
)
SELECT 1 AS sort_order, '1. Total Potential Revenue (25,070 Net Bookings) [USD]' AS financial_metric, FORMAT(val_1, 'N2') AS metric_value FROM FormattedFinancials
UNION ALL
SELECT 2, '2. Total Collected Revenue (22,086 Approved) [USD]', FORMAT(val_2, 'N2') FROM FormattedFinancials
UNION ALL
SELECT 3, '3. Total Lost Revenue / Drop-offs [USD]', FORMAT(val_3, 'N2') FROM FormattedFinancials
ORDER BY sort_order;