/*******************************************************************************
* File: 02_session_and_user_activity_breakdown.sql
* Description: Comprehensive exploration of active vs inactive user sessions,
*              segmented by country, acquisition channel, and device type.
*******************************************************************************/

-- Stage 2: Dive into users with Sessions

-- Create temporary table containing information about user sessions
/*
SELECT 
    u.user_id,
    s.session_id,
    u.signup_ts,
    u.country,
    u.acquisition_channel,
    u.device_type,
    s.session_start_ts,
    s.session_end_ts,
    s.events_count,
    s.behavior_type
INTO #user_sessions
FROM users u 
LEFT JOIN sessions s ON u.user_id = s.user_id;
*/

-- 1. Explore users with sessions and events with respect to country
SELECT 
    country,
    COUNT(DISTINCT user_id) AS total_users,
    COUNT(DISTINCT CASE WHEN session_id IS NOT NULL THEN user_id END) AS active_users,
    CONCAT(COUNT(DISTINCT CASE WHEN session_id IS NOT NULL THEN user_id END) * 100 / COUNT(DISTINCT user_id), '%') AS active_users_pct,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE WHEN behavior_type = 'completed_booking' THEN session_id END) AS complete_booking_sessions,
    SUM(CASE WHEN behavior_type = 'completed_booking' THEN events_count END) AS total_events_for_complete_sessions,
    CONCAT(COUNT(DISTINCT CASE WHEN behavior_type = 'completed_booking' THEN session_id END) * 100 / COUNT(DISTINCT session_id), '%') AS pct_complete_booking_sessions_respect_to_total_sessions,
    COUNT(DISTINCT CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN session_id END) AS dropped_booking_sessions,
    SUM(CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN events_count END) AS total_events_for_incomplete_sessions,
    CONCAT(COUNT(DISTINCT CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN session_id END) * 100 / COUNT(DISTINCT session_id), '%') AS pct_dropped_booking_sessions_repspect_to_total_sessions,
    COUNT(DISTINCT CASE WHEN session_id IS NULL THEN user_id END) AS inactive_users,
    CONCAT(COUNT(DISTINCT CASE WHEN session_id IS NULL THEN user_id END) * 100 / COUNT(DISTINCT user_id), '%') AS inactive_users_pct
FROM #user_sessions
GROUP BY country
ORDER BY COUNT(DISTINCT user_id) DESC;

-- 2. Explore users with sessions and events with respect to acquisition_channel
SELECT 
    acquisition_channel,
    COUNT(DISTINCT user_id) AS total_users,
    COUNT(DISTINCT CASE WHEN session_id IS NOT NULL THEN user_id END) AS active_users,
    CONCAT(COUNT(DISTINCT CASE WHEN session_id IS NOT NULL THEN user_id END) * 100 / COUNT(DISTINCT user_id), '%') AS active_users_pct,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE WHEN behavior_type = 'completed_booking' THEN session_id END) AS complete_booking_sessions,
    SUM(CASE WHEN behavior_type = 'completed_booking' THEN events_count END) AS total_events_for_complete_sessions,
    CONCAT(COUNT(DISTINCT CASE WHEN behavior_type = 'completed_booking' THEN session_id END) * 100 / COUNT(DISTINCT session_id), '%') AS pct_complete_booking_sessions_respect_to_total_sessions,
    COUNT(DISTINCT CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN session_id END) AS dropped_booking_sessions,
    SUM(CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN events_count END) AS total_events_for_incomplete_sessions,
    CONCAT(COUNT(DISTINCT CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN session_id END) * 100 / COUNT(DISTINCT session_id), '%') AS pct_dropped_booking_sessions_repspect_to_total_sessions,
    COUNT(DISTINCT CASE WHEN session_id IS NULL THEN user_id END) AS inactive_users,
    CONCAT(COUNT(DISTINCT CASE WHEN session_id IS NULL THEN user_id END) * 100 / COUNT(DISTINCT user_id), '%') AS inactive_users_pct
FROM #user_sessions
GROUP BY acquisition_channel
ORDER BY COUNT(DISTINCT user_id) DESC;

-- 3. Explore users with sessions and events with respect to device_type
SELECT 
    device_type,
    COUNT(DISTINCT user_id) AS total_users,
    COUNT(DISTINCT CASE WHEN session_id IS NOT NULL THEN user_id END) AS active_users,
    CONCAT(COUNT(DISTINCT CASE WHEN session_id IS NOT NULL THEN user_id END) * 100 / COUNT(DISTINCT user_id), '%') AS active_users_pct,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE WHEN behavior_type = 'completed_booking' THEN session_id END) AS complete_booking_sessions,
    SUM(CASE WHEN behavior_type = 'completed_booking' THEN events_count END) AS total_events_for_complete_sessions,
    CONCAT(COUNT(DISTINCT CASE WHEN behavior_type = 'completed_booking' THEN session_id END) * 100 / COUNT(DISTINCT session_id), '%') AS pct_complete_booking_sessions_respect_to_total_sessions,
    COUNT(DISTINCT CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN session_id END) AS dropped_booking_sessions,
    SUM(CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN events_count END) AS total_events_for_incomplete_sessions,
    CONCAT(COUNT(DISTINCT CASE WHEN behavior_type = 'booking_dropped_at_payment' THEN session_id END) * 100 / COUNT(DISTINCT session_id), '%') AS pct_dropped_booking_sessions_repspect_to_total_sessions,
    COUNT(DISTINCT CASE WHEN session_id IS NULL THEN user_id END) AS inactive_users,
    CONCAT(COUNT(DISTINCT CASE WHEN session_id IS NULL THEN user_id END) * 100 / COUNT(DISTINCT user_id), '%') AS inactive_users_pct
FROM #user_sessions
GROUP BY device_type
ORDER BY COUNT(DISTINCT user_id) DESC;
