-- =====================================================================
-- 01 - KPI mensili
-- Domanda: come vanno le vendite mese per mese?
-- KPI: ordini, clienti unici, fatturato prodotti, scontrino medio (AOV),
--      incidenza della spedizione, crescita % rispetto al mese precedente
-- Tecniche: CTE, JOIN, aggregazioni, funzione finestra LAG()
-- =====================================================================
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.purchased_at) AS month,
        COUNT(*)                            AS orders,
        COUNT(DISTINCT o.customer_unique_id) AS customers,
        SUM(v.items_value)                  AS revenue,
        SUM(v.freight_value)                AS freight
    FROM v_orders o
    JOIN v_order_value v USING (order_id)
    GROUP BY 1
)
SELECT
    month,
    orders,
    customers,
    ROUND(revenue, 0)                    AS revenue,
    ROUND(revenue / orders, 2)           AS aov,
    ROUND(freight / revenue * 100, 1)    AS freight_pct,
    ROUND((revenue / LAG(revenue) OVER (ORDER BY month) - 1) * 100, 1) AS revenue_mom_pct
FROM monthly
ORDER BY month;
