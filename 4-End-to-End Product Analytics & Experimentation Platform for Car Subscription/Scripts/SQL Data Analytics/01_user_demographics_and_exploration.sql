/*******************************************************************************
* File: 01_user_demographics_and_exploration.sql
* Description: Initial exploratory analysis on overall customer distribution,
*              demographics (countries), acquisition channels, and device types.
*******************************************************************************/

-- Explore the first flow at the website user sessions
-- Stage 1: Basic understanding & exploration about the customer details

-- 1. How many total users we have
SELECT COUNT(DISTINCT user_id) AS total_users 
FROM users;

-- 2. Distribution of customers by country where our customers come from
SELECT 
    country, 
    COUNT(DISTINCT user_id) AS total_customers 
FROM users
GROUP BY country;

/*
QAT 2064
KSA 10924
UAE 12012
Note: Customers come from 3 different countries. The majority are from KSA and UAE.
*/

-- 3. Distribution of customers by acquisition channel (channels attracting most vs least customers)
SELECT 
    acquisition_channel, 
    COUNT(DISTINCT user_id) AS total_customers 
FROM users
GROUP BY acquisition_channel 
ORDER BY COUNT(DISTINCT user_id) DESC;

/*
Paid Social     7386
Google Search   7036
Organic         4421
Referral        2609
Note: The most attractive channels are Paid Social and Google Search.
*/

-- 4. Distribution of customers by device type used for visiting the site
SELECT 
    device_type, 
    COUNT(DISTINCT user_id) AS total_customers 
FROM users
GROUP BY device_type 
ORDER BY COUNT(DISTINCT user_id) DESC;

/*
iOS     14568
Android 9400
Web     1032
Note: The majority of traffic comes from iOS and Android devices.
*/
