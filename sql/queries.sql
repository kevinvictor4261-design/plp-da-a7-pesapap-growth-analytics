-- Validation Query: Identify and quantify transactions occurring before a user's signup_date
SELECT
    COUNT(*) AS total_txns,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS invalid_pre_signup_txns,
    ROUND(
        100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS invalid_pct,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date THEN t.user_id END) AS affected_users,
    COALESCE(SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount END), 0) AS invalid_volume
FROM transactions t
JOIN users u ON t.user_id = u.user_id;

-- Question a: How many users signed up per month, and what is each county's share of signups?
SELECT
    strftime('%Y-%m', u.signup_date) AS signup_month,
    u.county,
    COUNT(*) AS signups,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY strftime('%Y-%m', u.signup_date)),
        2
    ) AS pct_of_month_signups
FROM users u
GROUP BY strftime('%Y-%m', u.signup_date), u.county
ORDER BY signup_month, signups DESC;

-- Question b: Which acquisition channels bring the most valid transactions and highest total volume?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS signed_up_users,
    COUNT(t.txn_id) AS valid_txns,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_volume,
    ROUND(COALESCE(AVG(t.amount), 0), 2) AS avg_txn_amount
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
   AND t.txn_date >= u.signup_date
GROUP BY u.acquisition_channel
ORDER BY total_volume DESC;

-- Question c: How do transaction counts, total volume, and average ticket size vary by product?
SELECT
    t.product,
    COUNT(*) AS valid_txns,
    COUNT(DISTINCT t.user_id) AS active_users,
    ROUND(SUM(t.amount), 2) AS total_volume,
    ROUND(AVG(t.amount), 2) AS avg_txn_amount
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY total_volume DESC;

-- Question d: Which counties generate the highest valid transaction volume and active user counts?
SELECT
    u.county,
    COUNT(DISTINCT t.user_id) AS transacting_users,
    COUNT(t.txn_id) AS valid_txns,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_volume
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
   AND t.txn_date >= u.signup_date
GROUP BY u.county
ORDER BY total_volume DESC;

-- Question e: What percentage of registered users complete at least one valid transaction (activation rate)?
SELECT
    COUNT(*) AS total_users,
    COUNT(DISTINCT t.user_id) AS activated_users,
    ROUND(100.0 * COUNT(DISTINCT t.user_id) / COUNT(*), 2) AS activation_rate_pct
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
   AND t.txn_date >= u.signup_date;

-- Question f: How do users distribute across transaction frequency tiers (0, 1, 2-4, 5+ valid transactions)?
SELECT
    CASE
        WHEN txn_cnt = 0 THEN '0 txns (Inactive)'
        WHEN txn_cnt = 1 THEN '1 txn (One-time)'
        WHEN txn_cnt BETWEEN 2 AND 4 THEN '2-4 txns (Occasional)'
        ELSE '5+ txns (Power)'
    END AS frequency_tier,
    COUNT(*) AS user_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_users
FROM (
    SELECT
        u.user_id,
        COUNT(t.txn_id) AS txn_cnt
    FROM users u
    LEFT JOIN transactions t
        ON u.user_id = t.user_id
       AND t.txn_date >= u.signup_date
    GROUP BY u.user_id
) user_txns
GROUP BY frequency_tier
ORDER BY user_count DESC;

-- Question g: How does monthly valid transaction volume change month-over-month, classified by growth status?
WITH monthly_vol AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        ROUND(SUM(t.amount), 2) AS monthly_volume,
        COUNT(DISTINCT t.user_id) AS active_users
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY strftime('%Y-%m', t.txn_date)
),
mom_calc AS (
    SELECT
        txn_month,
        active_users,
        monthly_volume,
        LAG(monthly_volume) OVER (ORDER BY txn_month) AS prev_month_volume
    FROM monthly_vol
)
SELECT
    txn_month,
    active_users,
    monthly_volume,
    prev_month_volume,
    ROUND(100.0 * (monthly_volume - prev_month_volume) / NULLIF(prev_month_volume, 0), 2) AS mom_growth_pct,
    CASE
        WHEN prev_month_volume IS NULL THEN 'Baseline Month'
        WHEN monthly_volume > prev_month_volume THEN 'Growing'
        WHEN monthly_volume < prev_month_volume THEN 'Contracting'
        ELSE 'Flat'
    END AS mom_status
FROM mom_calc
ORDER BY txn_month;

-- Question h: How does monthly active user (MAU) count shift month-over-month, categorized by momentum?
WITH monthly_mau AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        COUNT(DISTINCT t.user_id) AS mau
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY strftime('%Y-%m', t.txn_date)
),
mau_lag AS (
    SELECT
        txn_month,
        mau,
        LAG(mau) OVER (ORDER BY txn_month) AS prev_mau
    FROM monthly_mau
)
SELECT
    txn_month,
    mau,
    prev_mau,
    (mau - prev_mau) AS mau_delta,
    CASE
        WHEN prev_mau IS NULL THEN 'Initial Period'
        WHEN mau > prev_mau THEN 'Expanding MAU'
        WHEN mau < prev_mau THEN 'Shrinking MAU'
        ELSE 'Unchanged MAU'
    END AS mau_momentum
FROM mau_lag
ORDER BY txn_month;
