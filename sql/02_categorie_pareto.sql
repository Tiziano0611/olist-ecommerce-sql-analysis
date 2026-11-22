-- =====================================================================
-- 02 - Categorie e analisi di Pareto
-- Domanda: quali categorie fanno il fatturato? Vale la regola 80/20?
-- Tecniche: LEFT JOIN, COALESCE, SUM() OVER () e somma cumulata,
--           RANK()
-- =====================================================================
WITH by_category AS (
    SELECT
        COALESCE(t.product_category_name_english,
                 p.product_category_name, 'unknown') AS category,
        COUNT(DISTINCT oi.order_id)                  AS orders,
        SUM(oi.price)                                AS revenue,
        AVG(oi.price)                                AS avg_price
    FROM order_items oi
    JOIN v_orders o        ON o.order_id = oi.order_id
    LEFT JOIN products p   ON p.product_id = oi.product_id
    LEFT JOIN category_translation t
                           ON t.product_category_name = p.product_category_name
    GROUP BY 1
)
SELECT
    RANK() OVER (ORDER BY revenue DESC)              AS rank,
    category,
    orders,
    ROUND(revenue, 0)                                AS revenue,
    ROUND(avg_price, 2)                              AS avg_price,
    ROUND(revenue / SUM(revenue) OVER () * 100, 2)   AS revenue_share_pct,
    ROUND(SUM(revenue) OVER (ORDER BY revenue DESC
                             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
          / SUM(revenue) OVER () * 100, 1)           AS cumulative_share_pct
FROM by_category
ORDER BY revenue DESC;
