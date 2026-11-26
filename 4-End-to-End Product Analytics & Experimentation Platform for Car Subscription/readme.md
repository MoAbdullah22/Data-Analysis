# Car Subscription Analytics: SQL + Power BI

An end-to-end analytics project on a **fully synthetic** dataset that simulates how a car subscription company works. No real company, customer or transaction is involved.

The project covers the full path: data cleaning, SQL analysis, a star-schema data model, DAX measures, a 3-page Power BI dashboard, and a written business report.

## Business questions

- Who are the users, and how many of them are active?
- How do users move from browsing to booking to payment?
- Where is revenue lost, and why?
- Which countries, channels, devices and cars drive revenue?

## Tools

SQL Server (T-SQL) | Power BI | DAX | Excel / CSV

## Data model

A star schema with fact and dimension tables:

| Table | Role |
|---|---|
| `dim_users` | User, country, device, acquisition channel, active status |
| `dim_cars` | Car make and model |
| `dim_payment_status` | Transaction lifecycle status |
| `fact_booking` | One row per booking, with subscription start and end |
| `fact_payments` | One row per payment attempt, with amount in USD and failure reason |
| `fact_sessions` | One row per session, with start time, end time and behavior type |

A booking counts as **successful** when its payment status is `subscription_concluded_successfully` or `subscription_active_ongoing`.

## Dashboard (3 pages)

Same visual style on every page: dark green header, white cards, vertical charts, slicers and KPI cards.

### 1. User Behavior & Payments Performance
Sessions, the conversion funnel and payment outcomes. Includes users by country and device, active vs inactive users, average session duration, the funnel by country (100% stacked), and failed payments by reason.

![User Behavior & Payments Performance](images/user-behavior-payments.jpg)

### 2. Booking Cars Analysis
Bookings by status, demand and revenue by car make and model, rental days, and a revenue-by-car matrix.

![Booking Cars Analysis](images/booking-cars.jpg)

### 3. Car Subscriptions Overview
Revenue by country, acquisition channel, device type and month.

![Car Subscriptions Overview](images/subscriptions-overview.jpg)

## Key numbers

| Metric | Value |
|---|---|
| Registered users | 25,000 |
| Active users | 15,000 (60%) |
| Bookings | 25,070 |
| Booking success rate | 88.1% |
| Potential revenue | $15.01M |
| Collected revenue | $13.23M |
| Revenue lost to failed payments | $1.79M |
| Average revenue per booking | $598.8 |
| Failed payment attempts | 6,220 of 28,306 |
| Average session duration | 5.76 min |


## Main insights

1. **The funnel is healthy until payment.** The main drop happens at checkout, where about 93% of users still complete.
2. **One bug causes most payment failures.** A checkout timeout bug accounts for about 52% of failed payments.
3. **Country gaps are about volume, not conversion.** UAE and KSA lead revenue. QAT converts at a similar rate but has far fewer users.
4. **Two channels carry the revenue.** Paid Social and Google Search bring in about 65%. Influencer is the weakest.
5. **The product is mobile-first.** Over 95% of users are on iOS or Android.
6. **Revenue peaked in July, then flattened.**
7. **A few car models lead demand.** Camry, 420i and Territory.
8. **The path to booking is slow,** about 31.75 days on average.

## Recommendations

1. Fix the checkout timeout bug first.
2. Add a payment retry and reminder flow.
3. Run a diagnostic on the QAT market.
4. Rebalance acquisition spend toward stronger channels.
5. Prioritize the mobile experience.
6. Investigate the revenue plateau.
7. Win back the 10,000 inactive users.
8. Shorten the time from signup to first booking.

## How to use this repository

1. Run the scripts in `sql/` against the cleaned data to reproduce the analysis.
2. Open the `.pbix` file in Power BI Desktop and point the data source to the CSV files in `data/`.
3. Read the full report in `report/` for the detailed findings.

## Disclaimer

All data is synthetic and created for learning and portfolio purposes. Any resemblance to a real company is coincidental.
