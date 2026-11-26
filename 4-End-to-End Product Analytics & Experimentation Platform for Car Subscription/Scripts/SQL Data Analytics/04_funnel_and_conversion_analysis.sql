/*******************************************************************************
* File: 04_funnel_and_conversion_analysis.sql
* Description: Step-by-step conversion funnel analysis from car detail viewing to
*              payment completion, including overall drop-offs and segmentations.
*******************************************************************************/

-- Extract active users into temporary table
/*
SELECT * 
INTO #user_with_sessions
FROM #user_sessions
WHERE user_id IN (SELECT user_id FROM sessions);
*/

-- Create temporary table for funnel analysis (user, sessions, events)
/*
SELECT 
    s.user_id, s.session_id, s.signup_ts, s.country, s.acquisition_channel, s.device_type, s.session_start_ts, s.session_end_ts,
    e.event_id, e.event_ts, e.event_name, e.car_id
INTO #funnel_analysis
FROM #user_with_sessions s
LEFT JOIN events e ON e.session_id = s.session_id;
*/

-- Explore funnel analysis table
SELECT TOP 10 * FROM #funnel_analysis;

-- Total distinct users, sessions, and events
SELECT 
    COUNT(DISTINCT user_id) AS total_users,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(event_id) AS total_events 
FROM #funnel_analysis;

-- Signup date range of active users
SELECT 
    MIN(FORMAT(signup_ts, 'yyyy-MM-dd')) AS start_date,
    MAX(FORMAT(signup_ts, 'yyyy-MM-dd')) AS end_date,
    CONCAT(DATEDIFF(MONTH, MIN(FORMAT(signup_ts, 'yyyy-MM-dd')), MAX(FORMAT(signup_ts, 'yyyy-MM-dd'))), ' Month') AS range_date
FROM #funnel_analysis;

-- Sessions Funnel Analysis

-- Step 1: Viewed car details
SELECT 
    COUNT(DISTINCT CASE WHEN event_name = 'car_detail_viewed' THEN session_id END) AS total_car_view_sessions
FROM #funnel_analysis;

-- Step 2: Booking started
SELECT 
    COUNT(DISTINCT CASE WHEN event_name = 'car_detail_viewed' THEN session_id END) AS total_car_view_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'booking_started' THEN session_id END) AS total_booking_started_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'booking_started' THEN session_id END) * 100.0 /
    COUNT(DISTINCT CASE WHEN event_name = 'car_detail_viewed' THEN session_id END) AS coversion_rate_booking_to_view
FROM #funnel_analysis;

-- Step 3: Checkout started
SELECT 
    COUNT(DISTINCT CASE WHEN event_name = 'car_detail_viewed' THEN session_id END) AS total_car_view_sessions,
    COUNT(CASE WHEN event_name = 'booking_started' THEN session_id END) AS total_booking_started_sessions,
    COUNT(CASE WHEN event_name = 'checkout_started' THEN session_id END) AS total_checkout_started,
    CONCAT(ROUND(CAST(COUNT(CASE WHEN event_name = 'checkout_started' THEN session_id END) * 100.0 / 
    NULLIF(COUNT(CASE WHEN event_name = 'booking_started' THEN session_id END), 0) AS decimal), 2), '%')
    AS users_checkout_from_booking_started_conversion_pct
FROM #funnel_analysis;

-- Step 4: Payment succeeded
SELECT 
    COUNT(DISTINCT CASE WHEN event_name = 'car_detail_viewed' THEN session_id END) AS total_car_view_sessions,
    COUNT(CASE WHEN event_name = 'booking_started' THEN session_id END) AS total_booking_started_sessions,
    COUNT(CASE WHEN event_name = 'checkout_started' THEN session_id END) AS total_checkout_started,
    COUNT(CASE WHEN event_name = 'payment_succeeded' THEN session_id END) AS total_payment_succeeded,
    CONCAT(ROUND(CAST(COUNT(CASE WHEN event_name = 'payment_succeeded' THEN session_id END) * 100.0 / 
    NULLIF(COUNT(CASE WHEN event_name = 'checkout_started' THEN session_id END), 0) AS decimal), 2), '%')
    AS users_checkout_from_booking_started_conversion_pct,
    COUNT(DISTINCT CASE WHEN event_name = 'checkout_started' THEN session_id END) - 
    COUNT(DISTINCT CASE WHEN event_name = 'payment_succeeded' THEN session_id END) AS checkout_dropoff_sessions_count
FROM #funnel_analysis;

-- User-level Funnel Analysis
WITH funnel_base AS (
    SELECT 
        COUNT(DISTINCT CASE WHEN event_name = 'car_detail_viewed' THEN user_id END) AS view_users,
        COUNT(DISTINCT CASE WHEN event_name = 'booking_started' THEN user_id END) AS booking_users,
        COUNT(DISTINCT CASE WHEN event_name = 'checkout_started' THEN user_id END) AS checkout_users,
        COUNT(DISTINCT CASE WHEN event_name = 'payment_succeeded' THEN user_id END) AS payment_users
    FROM #funnel_analysis
)
SELECT 
    view_users,
    booking_users,
    checkout_users,
    payment_users,
    CONCAT(ROUND(booking_users * 100.0 / NULLIF(view_users, 0), 2), '%') AS view_to_booking_pct,
    CONCAT(ROUND(checkout_users * 100.0 / NULLIF(booking_users, 0), 2), '%') AS booking_to_checkout_pct,
    CONCAT(ROUND(payment_users * 100.0 / NULLIF(checkout_users, 0), 2), '%') AS checkout_to_payment_pct,
    CONCAT(ROUND(payment_users * 100.0 / NULLIF(view_users, 0), 2), '%') AS overall_conversion_pct,
    (view_users - booking_users) AS dropped_after_view,
    (booking_users - checkout_users) AS dropped_after_booking,
    (checkout_users - payment_users) AS dropped_at_payment
FROM funnel_base;

-- Funnel Segmentation by Country
WITH country_funnel AS (
    SELECT 
        country,
        COUNT(DISTINCT CASE WHEN event_name = 'car_detail_viewed' THEN user_id END) AS country_view_users,
        COUNT(DISTINCT CASE WHEN event_name = 'booking_started' THEN user_id END) AS booking_users,
        COUNT(DISTINCT CASE WHEN event_name = 'checkout_started' THEN user_id END) AS cekckout_users,
        COUNT(DISTINCT CASE WHEN event_name = 'payment_succeeded' THEN user_id END) AS payment_users
    FROM #funnel_analysis
    GROUP BY country
),
total_events AS (
    SELECT 
        SUM(country_view_users) AS overall_views,
        SUM(booking_users) AS total_booking_users,
        SUM(cekckout_users) AS total_cekckout_users,
        SUM(payment_users) AS total_payment_users
    FROM country_funnel
)
SELECT 
    cf.country,
    cf.country_view_users,
    cf.booking_users,
    cf.cekckout_users,
    cf.payment_users,
    CONCAT(ROUND(cf.booking_users * 100.0 / NULLIF(cf.country_view_users, 0), 2), '%') AS view_to_booking_pct,
    CONCAT(ROUND(cf.cekckout_users * 100.0 / NULLIF(cf.booking_users, 0), 2), '%') AS booking_to_checkout_pct,
    CONCAT(ROUND(cf.payment_users * 100.0 / NULLIF(cf.cekckout_users, 0), 2), '%') AS checkout_to_paymeny_pct,
    te.overall_views AS total_all_views,
    CONCAT(ROUND(cf.country_view_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS country_views_share_pct,
    CONCAT(ROUND(cf.booking_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS country_booking_share_pct,
    CONCAT(ROUND(cf.cekckout_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS country_cekckout_share_pct,
    CONCAT(ROUND(cf.payment_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS country_payment_share_pct
FROM country_funnel cf
CROSS JOIN total_events te
ORDER BY cf.country_view_users DESC;

-- Funnel Segmentation by Acquisition Channel
WITH acquisition_channel_funnel AS (
    SELECT 
        u.acquisition_channel,
        COUNT(DISTINCT CASE WHEN e.event_name = 'car_detail_viewed' THEN u.user_id END) AS acquisition_view_users,
        COUNT(DISTINCT CASE WHEN e.event_name = 'booking_started' THEN u.user_id END) AS booking_users,
        COUNT(DISTINCT CASE WHEN e.event_name = 'checkout_started' THEN u.user_id END) AS cekckout_users,
        COUNT(DISTINCT CASE WHEN e.event_name = 'payment_succeeded' THEN u.user_id END) AS payment_users
    FROM users u
    LEFT JOIN sessions s ON u.user_id = s.user_id
    LEFT JOIN events e ON s.session_id = e.session_id
    GROUP BY u.acquisition_channel
),
total_events AS (
    SELECT 
        SUM(acquisition_view_users) AS overall_views,
        SUM(booking_users) AS total_booking_users,
        SUM(cekckout_users) AS total_cekckout_users,
        SUM(payment_users) AS total_payment_users
    FROM acquisition_channel_funnel
)
SELECT 
    acf.acquisition_channel,
    acf.acquisition_view_users,
    acf.booking_users,
    acf.cekckout_users,
    acf.payment_users,
    CONCAT(ROUND(acf.booking_users * 100.0 / NULLIF(acf.acquisition_view_users, 0), 2), '%') AS view_to_booking_pct,
    CONCAT(ROUND(acf.cekckout_users * 100.0 / NULLIF(acf.booking_users, 0), 2), '%') AS booking_to_checkout_pct,
    CONCAT(ROUND(acf.payment_users * 100.0 / NULLIF(acf.cekckout_users, 0), 2), '%') AS checkout_to_paymeny_pct,
    te.overall_views AS total_all_views,
    CONCAT(ROUND(acf.acquisition_view_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS acquisition_views_share_pct,
    CONCAT(ROUND(acf.booking_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS acquisition_booking_share_pct,
    CONCAT(ROUND(acf.cekckout_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS acquisition_cekckout_share_pct,
    CONCAT(ROUND(acf.payment_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS acquisition_payment_share_pct
FROM acquisition_channel_funnel acf
CROSS JOIN total_events te
ORDER BY acf.acquisition_view_users DESC;

-- Funnel Segmentation by Device Type
WITH device_type_funnel AS (
    SELECT 
        u.device_type,
        COUNT(DISTINCT CASE WHEN e.event_name = 'car_detail_viewed' THEN u.user_id END) AS device_type_view_users,
        COUNT(DISTINCT CASE WHEN e.event_name = 'booking_started' THEN u.user_id END) AS booking_users,
        COUNT(DISTINCT CASE WHEN e.event_name = 'checkout_started' THEN u.user_id END) AS cekckout_users,
        COUNT(DISTINCT CASE WHEN e.event_name = 'payment_succeeded' THEN u.user_id END) AS payment_users
    FROM users u
    LEFT JOIN sessions s ON u.user_id = s.user_id
    LEFT JOIN events e ON s.session_id = e.session_id
    GROUP BY u.device_type
),
total_events AS (
    SELECT 
        SUM(device_type_view_users) AS overall_views,
        SUM(booking_users) AS total_booking_users,
        SUM(cekckout_users) AS total_cekckout_users,
        SUM(payment_users) AS total_payment_users
    FROM device_type_funnel
)
SELECT 
    dvf.device_type,
    dvf.device_type_view_users,
    dvf.booking_users,
    dvf.cekckout_users,
    dvf.payment_users,
    CONCAT(ROUND(dvf.booking_users * 100.0 / NULLIF(dvf.device_type_view_users, 0), 2), '%') AS view_to_booking_pct,
    CONCAT(ROUND(dvf.cekckout_users * 100.0 / NULLIF(dvf.booking_users, 0), 2), '%') AS booking_to_checkout_pct,
    CONCAT(ROUND(dvf.payment_users * 100.0 / NULLIF(dvf.cekckout_users, 0), 2), '%') AS checkout_to_paymeny_pct,
    te.overall_views AS total_all_views,
    CONCAT(ROUND(dvf.device_type_view_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS device_views_share_pct,
    CONCAT(ROUND(dvf.booking_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS device_booking_share_pct,
    CONCAT(ROUND(dvf.cekckout_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS device_cekckout_share_pct,
    CONCAT(ROUND(dvf.payment_users * 100.0 / NULLIF(te.overall_views, 0), 2), '%') AS device_payment_share_pct
FROM device_type_funnel dvf
CROSS JOIN total_events te
ORDER BY dvf.device_type_view_users DESC;
