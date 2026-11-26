/*******************************************************************************
* File: 05_cohort_retention_and_frequency.sql
* Description: Cohort retention matrix combining signup month performance (M0-M5+)
*              along with session frequency distribution analysis.
*******************************************************************************/

-- Combined Cohort Retention & Funnel Matrix
WITH user_cohorts AS (
    SELECT 
        user_id,
        DATEFROMPARTS(YEAR(signup_ts), MONTH(signup_ts), 1) AS signup_month
    FROM users
),
user_activity AS (
    SELECT DISTINCT
        s.user_id,
        DATEFROMPARTS(YEAR(s.session_start_ts), MONTH(s.session_start_ts), 1) AS activity_month
    FROM sessions s
),
cohort_indexed AS (
    SELECT 
        c.signup_month,
        a.activity_month,
        DATEDIFF(month, c.signup_month, a.activity_month) AS month_index,
        c.user_id
    FROM user_cohorts c
    JOIN user_activity a ON c.user_id = a.user_id
),
m0_sessions_analysis AS (
    SELECT 
        c.signup_month,
        s.user_id,
        s.session_id,
        MAX(CASE WHEN e.event_name = 'payment_succeeded' THEN 1 ELSE 0 END) AS is_completed_payment
    FROM user_cohorts c
    JOIN sessions s ON c.user_id = s.user_id
    LEFT JOIN events e ON s.session_id = e.session_id
    WHERE DATEFROMPARTS(YEAR(s.session_start_ts), MONTH(s.session_start_ts), 1) = c.signup_month
    GROUP BY c.signup_month, s.user_id, s.session_id
),
cohort_sizes AS (
    SELECT 
        signup_month,
        COUNT(DISTINCT user_id) AS total_signups
    FROM user_cohorts
    GROUP BY signup_month
),
m0_aggregates AS (
    SELECT 
        cs.signup_month,
        cs.total_signups,
        COUNT(DISTINCT m0.user_id) AS m0_active_users,
        COUNT(m0.session_id) AS m0_total_sessions,
        ISNULL(SUM(m0.is_completed_payment), 0) AS m0_completed_sessions
    FROM cohort_sizes cs
    LEFT JOIN m0_sessions_analysis m0 ON cs.signup_month = m0.signup_month
    GROUP BY cs.signup_month, cs.total_signups
)
SELECT 
    m0.signup_month,
    m0.total_signups,
    CONCAT(ROUND(m0.m0_active_users * 100.0 / m0.total_signups, 2), '%') AS m0_active_pct,
    m0.m0_total_sessions,
    m0.m0_completed_sessions,
    CONCAT(ROUND(m0.m0_completed_sessions * 100.0 / NULLIF(m0.m0_total_sessions, 0), 2), '%') AS m0_completed_funnel_pct,
    CONCAT(ROUND(SUM(CASE WHEN ci.month_index = 1 THEN 1 ELSE 0 END) * 100.0 / m0.total_signups, 2), '%') AS m1_retention_pct,
    CONCAT(ROUND(SUM(CASE WHEN ci.month_index = 2 THEN 1 ELSE 0 END) * 100.0 / m0.total_signups, 2), '%') AS m2_retention_pct,
    CONCAT(ROUND(SUM(CASE WHEN ci.month_index = 3 THEN 1 ELSE 0 END) * 100.0 / m0.total_signups, 2), '%') AS m3_retention_pct,
    CONCAT(ROUND(SUM(CASE WHEN ci.month_index = 4 THEN 1 ELSE 0 END) * 100.0 / m0.total_signups, 2), '%') AS m4_retention_pct,
    CONCAT(ROUND(SUM(CASE WHEN ci.month_index >= 5 THEN 1 ELSE 0 END) * 100.0 / m0.total_signups, 2), '%') AS m5_plus_retention_pct
FROM m0_aggregates m0
LEFT JOIN cohort_indexed ci ON m0.signup_month = ci.signup_month
GROUP BY 
    m0.signup_month, 
    m0.total_signups, 
    m0.m0_active_users, 
    m0.m0_total_sessions, 
    m0.m0_completed_sessions
ORDER BY m0.signup_month;

-- Session Frequency Analysis
WITH user_session_counts AS (
    SELECT 
        user_id,
        COUNT(session_id) AS total_sessions
    FROM sessions
    GROUP BY user_id
),
frequency_buckets AS (
    SELECT 
        user_id,
        total_sessions,
        CASE 
            WHEN total_sessions = 1 THEN 'Only 1 Session'
            WHEN total_sessions = 2 THEN 'Doing 2 Sessions'
            WHEN total_sessions = 3 THEN 'Doing 3 Sessions'
            WHEN total_sessions = 4 THEN 'Doing 4 Sessions'
            ELSE 'Doing 5+ Sessions'
        END AS session_bucket,
        CASE 
            WHEN total_sessions = 1 THEN 1
            WHEN total_sessions = 2 THEN 2
            WHEN total_sessions = 3 THEN 3
            WHEN total_sessions = 4 THEN 4
            ELSE 5
        END AS bucket_order
    FROM user_session_counts
)
SELECT 
    session_bucket,
    COUNT(user_id) AS total_users,
    CONCAT(ROUND(COUNT(user_id) * 100.0 / SUM(COUNT(user_id)) OVER(), 2), '%') AS users_percentage
FROM frequency_buckets
GROUP BY session_bucket, bucket_order
ORDER BY bucket_order;
