-- =====================================================================
-- 00 - Viste di base
-- Definiscono UNA volta il perimetro dell'analisi, così tutte le query
-- usano le stesse regole:
--   * periodo: ordini da gennaio 2017 ad agosto 2018 (mesi completi)
--   * esclusi gli ordini cancellati o "non disponibili"
-- =====================================================================

CREATE OR REPLACE VIEW v_orders AS
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,                     -- id del cliente "persona"
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp       AS purchased_at,
    o.order_delivered_customer_date  AS delivered_at,
    o.order_estimated_delivery_date  AS estimated_at,
    DATE_DIFF('day', o.order_purchase_timestamp,
                     o.order_delivered_customer_date)           AS delivery_days,
    -- giorni di ritardo rispetto alla data promessa (> 0 = in ritardo)
    DATE_DIFF('day', CAST(o.order_estimated_delivery_date AS DATE),
                     CAST(o.order_delivered_customer_date AS DATE)) AS days_late
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= TIMESTAMP '2017-01-01'
  AND o.order_purchase_timestamp <  TIMESTAMP '2018-09-01';

-- Valore di ogni ordine (somma delle righe d'ordine)
CREATE OR REPLACE VIEW v_order_value AS
SELECT
    order_id,
    COUNT(*)           AS n_items,
    SUM(price)         AS items_value,
    SUM(freight_value) AS freight_value
FROM order_items
GROUP BY order_id;

-- Una sola recensione per ordine: se ce ne sono di più tengo la più recente
CREATE OR REPLACE VIEW v_reviews AS
SELECT order_id, review_score
FROM (
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (PARTITION BY order_id
                           ORDER BY review_answer_timestamp DESC) AS rn
    FROM order_reviews
)
WHERE rn = 1;
