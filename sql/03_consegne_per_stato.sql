-- =====================================================================
-- 03 - Performance di consegna per stato
-- Domanda (logistica): dove consegniamo peggio?
-- KPI: tempo medio di consegna, 90° percentile, % ordini in ritardo
-- Tecniche: QUANTILE_CONT (percentili), HAVING per escludere stati
--           con pochi ordini (percentuali poco affidabili)
-- =====================================================================
SELECT
    customer_state,
    COUNT(*)                                              AS delivered_orders,
    ROUND(AVG(delivery_days), 1)                          AS avg_delivery_days,
    ROUND(QUANTILE_CONT(delivery_days, 0.9), 0)           AS p90_delivery_days,
    ROUND(AVG(CASE WHEN days_late > 0 THEN 1 ELSE 0 END) * 100, 1) AS late_pct
FROM v_orders
WHERE order_status = 'delivered'
  AND delivered_at IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) >= 300
ORDER BY late_pct DESC;
