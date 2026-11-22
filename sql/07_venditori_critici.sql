-- =====================================================================
-- 07 - Venditori critici
-- Domanda: quali venditori causano più ritardi e recensioni negative?
--          (lista operativa per il team che gestisce i venditori)
-- Solo venditori con almeno 50 ordini consegnati, per avere tassi
-- affidabili.
-- Tecniche: DISTINCT per non contare due volte un ordine con più righe,
--           NTILE() per i decili
-- =====================================================================
WITH seller_orders AS (
    SELECT DISTINCT
        oi.seller_id,
        o.order_id,
        o.days_late,
        r.review_score
    FROM order_items oi
    JOIN v_orders o       USING (order_id)
    LEFT JOIN v_reviews r USING (order_id)
    WHERE o.order_status = 'delivered'
      AND o.delivered_at IS NOT NULL
),
stats AS (
    SELECT
        seller_id,
        COUNT(*)                                        AS orders,
        SUM(CASE WHEN days_late > 0 THEN 1 ELSE 0 END)  AS late_orders,
        AVG(CASE WHEN days_late > 0 THEN 1 ELSE 0 END)  AS late_rate,
        AVG(review_score)                               AS avg_score
    FROM seller_orders
    GROUP BY seller_id
    HAVING COUNT(*) >= 50
)
SELECT
    s.seller_id,
    se.seller_state,
    s.orders,
    s.late_orders,
    ROUND(s.late_rate * 100, 1)                 AS late_pct,
    ROUND(s.avg_score, 2)                       AS avg_score,
    NTILE(10) OVER (ORDER BY s.late_rate DESC)  AS late_decile
FROM stats s
JOIN sellers se USING (seller_id)
ORDER BY s.late_rate DESC;
