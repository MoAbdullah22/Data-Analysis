/*******************************************************************************
* FILE 2: LIFECYCLE CLASSIFICATION & TIMEOUT BUG RETRY ANALYSIS
* Description: Defines transaction_lifecycle_status, applies table updates, 
*              audits booking duplications, and evaluates retry recovery behavior.
*******************************************************************************/

--------------------------------------------------------------------------------
-- ENHANCED LIFECYCLE CLASSIFICATION QUERY
--------------------------------------------------------------------------------

SELECT 
    booking_status, 
    status, 
    failure_reason,
    -- New column describing the true event and accurately classifying the transaction lifecycle
    CASE 
        -- First two cases: System bug where a payment timeout occurred at checkout, but the system incorrectly recorded the booking as active or completed
        WHEN status = 'failed' AND failure_reason = 'timeout' AND booking_status IN ('active', 'completed') 
            THEN 'payment_timeout_at_checkout_bug'
            
        -- Healthy timeout case: Attempted payment resulted in a timeout, and the booking correctly transitioned to cancelled
        WHEN status = 'failed' AND failure_reason = 'timeout' AND booking_status = 'cancelled' 
            THEN 'payment_timeout_cancelled'
            
        -- Payment failed due to insufficient funds on the card
        WHEN status = 'failed' AND failure_reason = 'insufficient_funds' 
            THEN 'payment_declined_insufficient_funds'
            
        -- Payment declined by the bank or payment gateway
        WHEN status = 'failed' AND failure_reason = 'card_declined' 
            THEN 'payment_declined_by_bank'
            
        -- Subscription initiated, paid successfully, and has fully concluded
        WHEN status = 'succeeded' AND booking_status = 'completed' 
            THEN 'subscription_concluded_successfully'
            
        -- Subscription paid successfully and remains active and ongoing
        WHEN status = 'succeeded' AND booking_status = 'active' 
            THEN 'subscription_active_ongoing'
            
        ELSE 'other_unclassified_state'
    END AS transaction_lifecycle_status
FROM #user_transactions;

-- How many bookings succeeded and failed 
SELECT 
    transaction_lifecycle_status, 
    COUNT(booking_id) AS total_bookings
FROM (
    SELECT
        booking_id,
        CASE 
            WHEN status = 'failed' AND failure_reason = 'timeout' AND booking_status IN ('active', 'completed') 
                THEN 'payment_timeout_at_checkout_bug'
            WHEN status = 'failed' AND failure_reason = 'timeout' AND booking_status = 'cancelled' 
                THEN 'payment_timeout_cancelled'
            WHEN status = 'failed' AND failure_reason = 'insufficient_funds' 
                THEN 'payment_declined_insufficient_funds'
            WHEN status = 'failed' AND failure_reason = 'card_declined' 
                THEN 'payment_declined_by_bank'
            WHEN status = 'succeeded' AND booking_status = 'completed' 
                THEN 'subscription_concluded_successfully'
            WHEN status = 'succeeded' AND booking_status = 'active' 
                THEN 'subscription_active_ongoing'
            ELSE 'other_unclassified_state'
        END AS transaction_lifecycle_status
    FROM #user_transactions
) t
GROUP BY transaction_lifecycle_status;

/*******************************************************************************
* Description: Drops redundant raw columns used in feature engineering and 
*              adds the refined 'transaction_lifecycle_status' column.
*******************************************************************************/

-- Adding the new column of transaction_lifecycle_status
/*
ALTER TABLE #user_transactions
ADD transaction_lifecycle_status VARCHAR(50);
*/

-- 2. Update and add the new column
/*
UPDATE #user_transactions
SET transaction_lifecycle_status = CASE 
    -- Bug Cases: Timeout at checkout resulted in incorrect active or complete booking status
    WHEN status = 'failed' AND failure_reason = 'timeout' AND booking_status IN ('active', 'completed') 
        THEN 'payment_timeout_at_checkout_bug'
        
    -- Healthy Timeout Case: Timeout led to a proper cancellation
    WHEN status = 'failed' AND failure_reason = 'timeout' AND booking_status = 'cancelled' 
        THEN 'payment_timeout_cancelled'
        
    -- Financial Decline: Insufficient funds
    WHEN status = 'failed' AND failure_reason = 'insufficient_funds' 
        THEN 'payment_declined_insufficient_funds'
        
    -- Financial Decline: Card declined by the bank
    WHEN status = 'failed' AND failure_reason = 'card_declined' 
        THEN 'payment_declined_by_bank'
        
    -- Successful Concluded Subscriptions
    WHEN status = 'succeeded' AND booking_status = 'completed' 
        THEN 'subscription_concluded_successfully'
        
    -- Successful Active Ongoing Subscriptions
    WHEN status = 'succeeded' AND booking_status = 'active' 
        THEN 'subscription_active_ongoing'
        
    ELSE 'other_unclassified_state'
END;
*/

-- Drop unneeded columns
/*
ALTER TABLE #user_transactions
DROP COLUMN failure_reason; 

ALTER TABLE #user_transactions
DROP COLUMN booking_status;

ALTER TABLE #user_transactions
DROP COLUMN status;
*/

-- Check the updated record
SELECT * FROM #user_transactions WHERE booking_id = 88078;

-- Lifecycle breakdown summary
SELECT 
    transaction_lifecycle_status, 
    COUNT(booking_id) AS total_bookings 
FROM #user_transactions
GROUP BY transaction_lifecycle_status;

/*
payment_timeout_at_checkout_bug        3236
payment_declined_insufficient_funds    1026
payment_declined_by_bank            945
subscription_active_ongoing            7019
subscription_concluded_successfully    15067
payment_timeout_cancelled            1013
---------
If we sum all these values we will get 28,306 transactions, but in the 
bookings table there are only 25,070 real transactions. Why is it 28,306? 
A user may try different times to pay, and when the process fails, they 
try again, so the booking_id repeats here.
------------------------------------
total_bookings: 28,306
total_duplicated_bookings: 3,236 (3,236 people tried to pay, faced a problem at payment, and repeated to pay) taking the same id
real booking transactions: 25,070
total_success: 15,067 + 7,019 = 22,086
total_cancelled: 945 + 1,026 + 1,013 = 2,984
*/

SELECT 
    booking_id, 
    COUNT(booking_id) AS total_bookings 
FROM #user_transactions
GROUP BY booking_id
HAVING COUNT(booking_id) > 1;

-- Checks for users who have duplicates at booking_id
SELECT * FROM #user_transactions WHERE booking_id = 88078;
SELECT * FROM #user_transactions WHERE booking_id = 105058;
SELECT * FROM #user_transactions WHERE booking_id = 100790;
SELECT * FROM #user_transactions WHERE booking_id = 82459;
SELECT * FROM #user_transactions WHERE booking_id = 103538;
SELECT * FROM #user_transactions WHERE booking_id = 103369;
SELECT * FROM #user_transactions WHERE booking_id = 91072;
SELECT * FROM #user_transactions WHERE booking_id = 99562;
SELECT * FROM #user_transactions WHERE booking_id = 83933;
SELECT * FROM #user_transactions WHERE booking_id = 84915;
SELECT * FROM #user_transactions WHERE booking_id = 88968;

/*
1. Total Timeout Bug Initial Attempts                     3232
2. Successfully Recovered on Retry (Active or Concluded)   3232
3. Failed Again on Retry (Persistent Failure)             0
*/
/*
Based on our retry behavior query results (3,232 initial timeout bugs, 3,232 successfully recovered, and 0 persistent failures), 
we can draw the following strategic conclusions:

1. 100% User Recovery Rate on Retries
The Insight: Every single customer (all 3,232 users) who encountered the checkout timeout bug 
successfully completed their subscription on their subsequent attempt.

Business Impact: Despite the technical friction, user intent was resilient enough 
that zero revenue was permanently lost due to this specific bug.

2. High User Intent vs. Technical Friction
The Insight: Customers experienced an unnecessary glitch during their first checkout attempt, forcing them to retry.

Actionable Takeaway: While revenue was saved by user persistence, 
this friction degrades the user experience and strains our payment gateway logs.
Engineering must investigate and optimize the checkout timeout threshold to ensure seamless first-time completions.
*/

WITH TimeoutLogAnalysis AS (
    SELECT 
        -- 1. Total timeout logs in the payment gateway (both initial and retry attempts)
        SUM(CASE WHEN transaction_lifecycle_status = 'payment_timeout_at_checkout_bug' THEN 1 ELSE 0 END) AS total_timeout_logs,
        
        -- 2. Number of unique bookings affected by timeouts
        COUNT(DISTINCT CASE WHEN transaction_lifecycle_status = 'payment_timeout_at_checkout_bug' THEN booking_id END) AS unique_bookings_faced_timeout,
        
        -- 3. Number of timeouts that occurred on the first attempt
        SUM(CASE WHEN retry_sequence = 1 AND transaction_lifecycle_status = 'payment_timeout_at_checkout_bug' THEN 1 ELSE 0 END) AS first_attempt_timeouts,
        
        -- 4. Number of timeouts that repeated on second or subsequent attempts (Multi-Timeout Retries)
        SUM(CASE WHEN retry_sequence > 1 AND transaction_lifecycle_status = 'payment_timeout_at_checkout_bug' THEN 1 ELSE 0 END) AS retry_attempt_timeouts
    FROM (
        SELECT 
            booking_id,
            transaction_lifecycle_status,
            ROW_NUMBER() OVER (PARTITION BY booking_id ORDER BY created_at ASC) AS retry_sequence
        FROM #user_transactions
    ) t
)
SELECT '1. Total Timeout Gateway Logs (All Incidents)' AS metric_description, CAST(total_timeout_logs AS VARCHAR(50)) AS metric_value FROM TimeoutLogAnalysis
UNION ALL
SELECT '2. Unique Bookings Affected by Timeout Bug', CAST(unique_bookings_faced_timeout AS VARCHAR(50)) FROM TimeoutLogAnalysis
UNION ALL
SELECT '3. Initial Checkout Timeouts (First Attempt)', CAST(first_attempt_timeouts AS VARCHAR(50)) FROM TimeoutLogAnalysis
UNION ALL
SELECT '4. Repeated Timeouts on Retry Attempts', CAST(retry_attempt_timeouts AS VARCHAR(50)) FROM TimeoutLogAnalysis;