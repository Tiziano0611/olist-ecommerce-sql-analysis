-- =====================================================================
-- 06 - Clienti ricorrenti
-- Domanda: quanti clienti fanno più di un ordine e quanto pesano
--          sul fatturato?
-- Tecniche: aggregazione a due livelli, percentuali con SUM() OVER ()
-- =====================================================================
WITH per_customer AS (
    SELECT
        o.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS n_orders,
        SUM(v.items_value)         AS revenue
    FROM v_orders o
    JOIN v_order_value v USING (order_id)
    GROUP BY o.customer_unique_id
)
SELECT
    CASE WHEN n_orders = 1 THEN '1 ordine'
         WHEN n_orders = 2 THEN '2 ordini'
         ELSE '3+ ordini' END                                  AS customer_type,
    COUNT(*)                                                   AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)         AS customers_pct,
    ROUND(SUM(revenue) * 100.0 / SUM(SUM(revenue)) OVER (), 2) AS revenue_pct,
    ROUND(AVG(revenue), 2)                                     AS avg_revenue_per_customer
FROM per_customer
GROUP BY 1
ORDER BY 1;
