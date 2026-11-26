/*******************************************************************************
* FILE 1: DATA INGESTION & PAYMENT INTEGRITY AUDIT MATRIX
* Description: Creates the baseline #user_transactions temp table and performs 
*              data integrity diagnostics across payment vs. booking statuses.
*******************************************************************************/

-- 1. Connecting important features to understand the grain of user transactions and analyzing it

/*
-- Creates table only for users with transactions on our website 
SELECT 
    u.user_id,
    b.booking_id,
    c.car_id,
    p.payment_id,
    u.signup_ts,
    u.country,
    u.acquisition_channel,
    u.device_type,
    b.created_at,
    b.subscription_start_date,
    b.subscription_end_date,
    b.booking_status,
    c.make,
    c.model,
    c.model_year,
    c.daily_inventory_count,
    c.active,
    p.payment_ts,
    p.amount,
    p.currency,
    p.status,
    p.failure_reason
INTO #user_transactions
FROM users u 
INNER JOIN bookings b ON u.user_id = b.user_id
LEFT JOIN cars c ON b.car_id = c.car_id
LEFT JOIN payments p ON b.booking_id = p.booking_id
*/

-- Analyzing Bookings and Payments with respect to successful payment sessions and total revenue

-- 1 - Explore booking status and payment status
SELECT DISTINCT status, booking_status 
FROM #user_transactions;

/*
status_payment      booking_status

failed      -->     active
failed      -->     completed
-----------------------------------
failed      -->     cancelled
-----------------------------------
succeeded   -->     active
succeeded   -->     completed
-----------------------------------
/*******************************************************************************
* DATA INTEGRITY CHECK: PAYMENT STATUS vs. BOOKING STATUS MATRIX
* 
* 1. [failed --> active] -> INVALID / DATA BUG
*    - Business Logic Issue: A user failed to complete payment (e.g., timeout, card decline), 
*      yet the booking status remains 'active'.
*    - Root Cause: Asynchronous payment processing or lack of transaction rollback when 
*      the payment gateway returns a failure/timeout response.
*    - System Action: Must be updated to 'pending' (or 'payment_pending'). If the payment 
*      times out, the booking should await retry/confirmation instead of locking inventory 
*      under an active state without revenue realization.
*
* 2. [failed --> completed] -> INVALID / CRITICAL BUG
*    - Severe Anomaly: Represents a completed booking cycle without payment confirmation. 
*      Requires immediate audit to prevent financial loss.
*
* 3. [failed --> cancelled] -> VALID
*    - Expected Behavior: Payment failure led to successful booking cancellation.
*
* 4. [succeeded --> active] -> VALID
*    - Expected Behavior: Payment received and subscription/booking is currently active.
*
* 5. [succeeded --> completed] -> VALID
*    - Expected Behavior: Payment received and full rental cycle has concluded successfully.
*******************************************************************************/
-----------------------------------
*/

/*******************************************************************************
 TRANSACTION & BOOKING STATUS AUDIT & LIFECYCLE CLASSIFICATION
* Description: Diagnostic queries and lifecycle classification logic for the 
*              #user_transactions temp table to isolate system bugs from healthy states.
*******************************************************************************/

--------------------------------------------------------------------------------
-- DIAGNOSTIC AUDIT CHECKS
--------------------------------------------------------------------------------

-- 1. Checking failed payment with active booking (CRITICAL SYSTEM BUG)
-- Note: Represents an anomaly/system bug where payment timed out or failed, 
-- but the booking status was incorrectly recorded as 'active' instead of 'pending'.
SELECT TOP 2 * 
FROM #user_transactions
WHERE status = 'failed' 
  AND booking_status = 'active';

-- 2. Checking failed payment with completed booking (CRITICAL SEVERE ANOMALY)
-- Note: Represents a severe system flaw where a booking is marked as 'completed' 
-- despite the payment failing (timeout). Requires immediate data correction.
SELECT TOP 2 * 
FROM #user_transactions
WHERE status = 'failed' 
  AND booking_status = 'completed';

-- 3. Checking failed payment with cancelled booking (VALID SYSTEM BEHAVIOR)
-- Note: Represents healthy system behavior where a payment failure or timeout 
-- correctly results in the booking being cancelled.
SELECT TOP 2 * 
FROM #user_transactions
WHERE status = 'failed' 
  AND booking_status = 'cancelled';

-- 4. Checking succeeded payment with completed booking (VALID HISTORICAL TRANSACTION)
-- Note: Represents a successfully paid subscription that has fully concluded its rental cycle.
SELECT TOP 2 * 
FROM #user_transactions
WHERE status = 'succeeded' 
  AND booking_status = 'completed';

-- 5. Checking succeeded payment with active booking (VALID ONGOING TRANSACTION)
-- Note: Represents a successfully paid subscription that is currently ongoing and active.
SELECT TOP 2 * 
FROM #user_transactions
WHERE status = 'succeeded' 
  AND booking_status = 'active';