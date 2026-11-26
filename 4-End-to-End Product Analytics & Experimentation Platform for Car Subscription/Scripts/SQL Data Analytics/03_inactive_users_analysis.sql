/*******************************************************************************
* File: 03_inactive_users_analysis.sql
* Description: Detailed analysis isolating registered users who performed zero sessions,
*              including date ranges, channel breakdown, and recommendations.
*******************************************************************************/

-- Divide Users into 2 groups:
-- Extract inactive users (creating temporary table for inactive users)
/*
SELECT * 
INTO #user_without_sessions
FROM #user_sessions
WHERE user_id NOT IN (SELECT user_id FROM sessions);
*/

-- 1. Explore inactive users
SELECT TOP 5 * FROM #user_without_sessions;

-- Total number of inactive users
SELECT COUNT(DISTINCT user_id) AS inactive_users 
FROM #user_without_sessions;

-- Date range during which inactive users signed up
SELECT 
    MIN(FORMAT(signup_ts, 'yyyy-MM-dd')) AS start_inactive_date,
    MAX(FORMAT(signup_ts, 'yyyy-MM-dd')) AS end_inactive_date,
    DATEDIFF(month, MIN(signup_ts), MAX(signup_ts)) AS total_months
FROM #user_without_sessions;

-- Distribution of inactive users by country
SELECT 
    country,
    COUNT(DISTINCT user_id) AS total_inactive_users 
FROM #user_without_sessions
GROUP BY country;

/*
QAT 826
KSA 4375
UAE 4799
Note: Most inactive users are in KSA and UAE. Targeted campaigns should focus on these regions.
*/

-- Acquisition channels generating inactive users
SELECT 
    acquisition_channel, 
    COUNT(DISTINCT user_id) AS total_inactive_customer
FROM #user_without_sessions
GROUP BY acquisition_channel
ORDER BY COUNT(DISTINCT user_id) DESC;

-- Distribution of inactive users by device type
SELECT 
    device_type, 
    COUNT(DISTINCT user_id) AS total_inactive_customer
FROM #user_without_sessions
GROUP BY device_type;

/*
Strategic Business Recommendations:
1. Target KSA & UAE with Re-engagement Campaigns:
   - Lifecycle marketing campaigns (automated push notifications, personalized emails).
   - Initial subscription incentives to motivate app re-opening and first booking.

2. Audit & Optimize Paid Acquisition Channels (Paid Social & Google Search):
   - Audit audience targeting, keyword intent, and ad copy.
   - Optimize acquisition budgets for high-intent long-term subscription users.
*/
