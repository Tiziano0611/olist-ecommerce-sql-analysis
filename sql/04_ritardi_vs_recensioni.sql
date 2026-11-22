-- =====================================================================
-- 04 - Ritardi di consegna e soddisfazione del cliente
-- Domanda: quanto pesa un ritardo sul voto della recensione?
-- Tecniche: CASE WHEN per creare fasce, medie condizionali
-- =====================================================================
WITH delivered AS (
    SELECT
        r.review_score,
        CASE
            WHEN o.days_late <= -7 THEN '1. In anticipo di 7+ gg'
            WHEN o.days_late <=  0 THEN '2. Puntuale (0-6 gg prima)'
            WHEN o.days_late <=  3 THEN '3. Ritardo 1-3 gg'
            WHEN o.days_late <=  7 THEN '4. Ritardo 4-7 gg'
            ELSE                        '5. Ritardo oltre 7 gg'
        END AS delivery_bucket
    FROM v_orders o
    JOIN v_reviews r USING (order_id)
    WHERE o.order_status = 'delivered'
      AND o.delivered_at IS NOT NULL
)
SELECT
    delivery_bucket,
    COUNT(*)                                                     AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)           AS orders_pct,
    ROUND(AVG(review_score), 2)                                  AS avg_score,
    ROUND(AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) * 100, 1) AS negative_pct,
    ROUND(AVG(CASE WHEN review_score  = 5 THEN 1 ELSE 0 END) * 100, 1) AS five_star_pct
FROM delivered
GROUP BY delivery_bucket
ORDER BY delivery_bucket;
