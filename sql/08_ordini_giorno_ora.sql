-- =====================================================================
-- 08 - Quando comprano i clienti?
-- Domanda: in quali giorni e ore arrivano gli ordini? (utile per
--          turni del customer service e orario delle campagne)
-- Nota: in DuckDB DAYOFWEEK restituisce 0 = domenica ... 6 = sabato
-- =====================================================================
SELECT
    DAYOFWEEK(purchased_at) AS day_of_week,
    HOUR(purchased_at)      AS hour,
    COUNT(*)                AS orders
FROM v_orders
GROUP BY 1, 2
ORDER BY 1, 2;
