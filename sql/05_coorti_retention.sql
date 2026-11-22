-- =====================================================================
-- 05 - Analisi per coorti (retention)
-- Domanda: i clienti tornano a comprare nei mesi successivi al primo
--          acquisto?
-- Coorte = mese del primo acquisto. month_number = mesi trascorsi.
-- Tecniche: CTE a catena, MIN() per il primo acquisto, DATE_DIFF
-- =====================================================================
WITH first_purchase AS (
    SELECT
        customer_unique_id,
        DATE_TRUNC('month', MIN(purchased_at)) AS cohort_month
    FROM v_orders
    GROUP BY customer_unique_id
),
activity AS (
    SELECT DISTINCT
        o.customer_unique_id,
        f.cohort_month,
        DATE_DIFF('month', f.cohort_month,
                  DATE_TRUNC('month', o.purchased_at)) AS month_number
    FROM v_orders o
    JOIN first_purchase f USING (customer_unique_id)
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS n_customers
    FROM first_purchase
    GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    s.n_customers,
    a.month_number,
    COUNT(*)                                         AS active_customers,
    ROUND(COUNT(*) * 100.0 / s.n_customers, 2)       AS retention_pct
FROM activity a
JOIN cohort_size s USING (cohort_month)
GROUP BY a.cohort_month, s.n_customers, a.month_number
ORDER BY a.cohort_month, a.month_number;
