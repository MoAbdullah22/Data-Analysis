# data cleaning and transforming

Car Subscriptions dataset - what was wrong, what I changed, and why.

I went through both of my SQL exploration scripts line by line (including the commented-out blocks) and moved every real cleaning/transformation I did out of the temp tables and into the original tables. The result: 6 cleaned CSVs in one zip, same table names, same row counts - nothing invented, nothing lost.

## The one place my edits lived: `#user_transactions`

```
users INNER JOIN bookings LEFT JOIN cars LEFT JOIN payments
-> one row per payment attempt (28,306 rows = every payment, every booking covered)
```

| Change in the temp table | Where it landed in the originals |
|---|---|
| ADDED `transaction_lifecycle_status` | now in `payments.csv` |
| DROPPED `status` + `failure_reason` | dropped from `payments.csv` |
| DROPPED `booking_status` | dropped from `bookings.csv` |

## Table by table

| Table | Verdict |
|---|---|
| payments | CHANGED - new lifecycle column in, `status` + `failure_reason` out |
| bookings | CHANGED - `booking_status` dropped (kept alive inside the new column) |
| users | as-is - only read for analysis - never modified |
| sessions | as-is - only read for analysis - never modified |
| events | as-is - only read for analysis - never modified |
| cars | as-is - only read for analysis - never modified |

Zero rows added, filtered or deleted anywhere. My scripts never remove rows from the original tables - the temp tables were joins and subsets for analysis only.

---

## 1) payments - the table with the real problems

**The error I found:** payment status and booking status contradicted each other. A failed payment could sit next to an "active" or even "completed" booking - impossible states caused by a checkout-timeout bug.

The broken combos (data bug):

- `failed` + booking `active` -> payment timed out, booking stayed open anyway
- `failed` + booking `completed` -> booking closed with no money collected
- raw `status` alone could not tell a bug apart from a healthy drop-off

### The fix: `transaction_lifecycle_status` (NEW column)

**Why I added it:** one column that reads payment status + failure_reason + the booking status together and states what actually happened per payment attempt - my exact CASE logic, moved from the temp table into payments.

| `transaction_lifecycle_status` | Count | Meaning |
|---|---:|---|
| `subscription_concluded_successfully` | 15,067 | paid, rental cycle finished |
| `subscription_active_ongoing` | 7,019 | paid, subscription running now |
| `payment_timeout_at_checkout_bug` | 3,236 | system bug - timeout, booking left open |
| `payment_timeout_cancelled` | 1,013 | timeout, booking correctly cancelled |
| `payment_declined_insufficient_funds` | 1,026 | card had no funds |
| `payment_declined_by_bank` | 945 | bank/gateway declined the card |

Counts match my own audit numbers exactly - 28,306 rows, 0 unclassified.

### Dropped: `status`, `failure_reason`

**Why:** my script calls them "redundant raw columns used in feature engineering". Everything they said is captured inside the new column, so keeping both would store the same fact twice and risk the two disagreeing again.

**Benefit of the new column:** bugs (3,236 timeout glitches) are no longer counted as real customer drop-offs. KPIs become honest: 22,086 successful conversions out of 25,070 net bookings = my 88.10% conversion rate.

## 2) The "duplicate" bookings that were not duplicates

I noticed 28,306 payment rows vs 25,070 bookings and asked why. The answer my own retry analysis gave: 3,236 bookings hit the timeout bug on the first attempt, the customer simply tried again, and every single retry succeeded (100% recovery, 0 permanent failures).

- Those rows are retry attempts, not duplicates -> nothing was deleted.
- Each attempt keeps its own lifecycle label, so the bug stays visible in the data.

## 3) bookings - one column dropped

Dropped `booking_status`, exactly as my DROP COLUMN list says. No information dies: every booking has at least one payment row, and the succeeded rows inside `transaction_lifecycle_status` still tell me which bookings ended active vs completed (cancelled bookings show through the failure labels).

- **Faithfulness note:** the drop happened on my joined temp table; applied back to the originals, `booking_status` physically lives in bookings, so it was dropped there.
- If I ever want a status on bookings again, it can be derived straight back from payments.

### What payments.csv looks like now

```
before: payment_id, user_id, booking_id, payment_ts, amount,
        currency, status, provider, failure_reason

after:  payment_id, user_id, booking_id, payment_ts, amount,
        currency, provider, transaction_lifecycle_status
```

Row counts after cleaning: payments 28,306 | bookings 25,070 - identical to the raw files.

## 4) users, sessions, events, cars - left as-is

My scripts only ever read these tables: joining them into temp tables (`#user_sessions`, `#funnel_analysis`) and aggregating on top. No ALTER, UPDATE, DELETE or DROP touches them - so the clean files are exact copies.

- Splitting users into `#user_with_sessions` / `#user_without_sessions` was an analysis subset, not a cleaning step - removing 10,000 "inactive" users from the real table would have destroyed data I still analyze.
- Same for the funnel and cohort temp tables: they are views for questions, not edits to the data.

## Things my scripts compute but do NOT change

These appear in the SQL but live only inside analysis queries, so they were not written into the cleaned tables:

- `amount_in_usd` (SAR/3.75, AED/3.6725, QAR/3.64) - currency conversion used inside the revenue KPI queries only.
- `retry_sequence` - ROW_NUMBER used once inside the timeout analysis.
- RFM segments, session-frequency buckets, cohort months - SELECT-list calculations for reporting.

## Final check - everything reconciles

- Lifecycle counts == the group counts recorded in my own script, exactly
- 28,306 payments = 22,086 succeeded + 6,220 failed, all classified, 0 "other"
- 25,070 bookings, every one reachable from payments - no orphan rows
- zip: users / sessions / events / bookings / payments / cars + CHANGELOG.md

**Cleaned data is analysis-ready: same tables, same rows, bugs labelled, redundancy gone.**
