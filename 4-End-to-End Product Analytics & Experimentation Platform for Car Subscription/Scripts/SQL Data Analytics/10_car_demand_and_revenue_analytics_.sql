/*******************************************************************************
* FILE 4: CAR DEMAND & REVENUE GENERATION ANALYTICS
* Description: Analyzes demand trends across car makes and models, and computes 
*              consolidated revenue in USD for active/concluded subscriptions.
*******************************************************************************/

/*******************************************************************************
* COMBINED CAR & REVENUE ANALYSIS (SUCCESSFUL SUBSCRIPTIONS ONLY)
* Description: Consolidates Make, Model, Total Subscriptions, and Revenue in USD.
*******************************************************************************/

WITH ConvertedSuccessfulBookings AS (
    SELECT 
        booking_id,
        make AS car_make,
        model AS car_model,
        CASE 
            WHEN UPPER(currency) = 'SAR' THEN amount / 3.75
            WHEN UPPER(currency) = 'AED' THEN amount / 3.6725
            WHEN UPPER(currency) = 'QAR' THEN amount / 3.64
            ELSE amount 
        END AS amount_in_usd
    FROM #user_transactions
    WHERE transaction_lifecycle_status IN ('subscription_active_ongoing', 'subscription_concluded_successfully')
),
UniqueBookingValues AS (
    SELECT 
        booking_id,
        MAX(car_make) AS car_make,
        MAX(car_model) AS car_model,
        MAX(amount_in_usd) AS booking_amount_usd
    FROM ConvertedSuccessfulBookings
    GROUP BY booking_id
)
SELECT 
    car_make AS [Car Make],
    car_model AS [Car Model],
    COUNT(booking_id) AS [Total Subscriptions],
    FORMAT(SUM(booking_amount_usd), 'N2') AS [Total Revenue (USD)]
FROM UniqueBookingValues
GROUP BY car_make, car_model
ORDER BY COUNT(booking_id) DESC, SUM(booking_amount_usd) DESC;

/*
Toyota      Camry       2790    1,663,105.97
BMW         420i        2761    1,650,208.35
Ford        Territory   2624    1,568,669.54
Hyundai     Elantra     2501    1,493,004.98
Kia         Sportage    2420    1,452,104.30
Mercedes    C200        2347    1,411,489.97
Nissan      Sunny       2318    1,388,493.74
MG          ZS          2211    1,315,281.99
Chevrolet   Captiva     2114    1,283,754.96
*/

-- Total Subscriptions for each car make
SELECT 
    make AS [Car Make],
    COUNT(DISTINCT booking_id) AS [Total Subscriptions]
FROM #user_transactions
WHERE transaction_lifecycle_status IN ('subscription_active_ongoing', 'subscription_concluded_successfully')
GROUP BY make
ORDER BY [Total Subscriptions] DESC;

/*
Toyota      2790
BMW         2761
Ford        2624
Hyundai     2501
Kia         2420
Mercedes    2347
Nissan      2318
MG          2211
Chevrolet   2114
*/