-- 1.1.1 Count unique products
SELECT orders_id, products_id,
       COUNT(DISTINCT products_id) OVER (PARTITION BY orders_id) AS nb_products
FROM `course17.gwz_sales_17`
ORDER BY orders_id, products_id;

-- 1.1.2 Preview orders_type
SELECT *,
       CASE WHEN nb_products = 1 THEN 'single_product'
            WHEN nb_products > 1 THEN 'multi_product'
       END AS orders_type
FROM (
  SELECT *,
         COUNT(DISTINCT products_id) OVER (PARTITION BY orders_id) AS nb_products
  FROM `course17.gwz_sales_17`
) AS sales
ORDER BY orders_id, products_id;

-- 1.1.3 Save the orders_type view
CREATE OR REPLACE VIEW `course17.gwz_sales_17_orders_type` AS
SELECT *,
       CASE WHEN nb_products = 1 THEN 'single_product'
            WHEN nb_products > 1 THEN 'multi_product'
       END AS orders_type
FROM (
  SELECT *,
         COUNT(DISTINCT products_id) OVER (PARTITION BY orders_id) AS nb_products
  FROM `course17.gwz_sales_17`
) AS sales;

-- 1.2.1 Calculate order revenue
SELECT orders_id, products_id, turnover,
       SUM(turnover) OVER (PARTITION BY orders_id) AS orders_turnover
FROM `course17.gwz_sales_17`
ORDER BY orders_id, products_id;

-- 1.2.2 Preview turnover_percent
WITH enriched AS (
  SELECT *,
         SUM(turnover) OVER (PARTITION BY orders_id) AS orders_turnover
  FROM `course17.gwz_sales_17`
)
SELECT orders_id, products_id, turnover, orders_turnover,
       ROUND(SAFE_DIVIDE(turnover, orders_turnover) * 100, 2) AS percent_turnover
FROM enriched
ORDER BY orders_id, products_id;

-- 1.2.3 Save the turnover_percent view
CREATE OR REPLACE VIEW `course17.gwz_sales_17_turnover_percent` AS
WITH enriched AS (
  SELECT *,
         SUM(turnover) OVER (PARTITION BY orders_id) AS orders_turnover
  FROM `course17.gwz_sales_17`
)
SELECT *,
       ROUND(SAFE_DIVIDE(turnover, orders_turnover) * 100, 2) AS percent_turnover
FROM enriched;

-- 1.3.1 Count distinct top-level categories
SELECT orders_id, products_id, category_1,
       COUNT(DISTINCT category_1) OVER (PARTITION BY orders_id) AS nb_cat_1
FROM `course17.gwz_sales_17`
ORDER BY orders_id, products_id;

-- 1.3.2 Preview cat1
WITH enriched AS (
  SELECT *,
         COUNT(DISTINCT category_1) OVER (PARTITION BY orders_id) AS nb_cat_1
  FROM `course17.gwz_sales_17`
)
SELECT orders_id, products_id, category_1, nb_cat_1,
       CASE WHEN nb_cat_1 = 1 THEN 'mono-category'
            WHEN nb_cat_1 > 1 THEN 'multi-category'
       END AS orders_cat_type
FROM enriched
ORDER BY orders_id, products_id;

-- 1.3.3 Save the cat1 view
CREATE OR REPLACE VIEW `course17.gwz_sales_17_cat1` AS
WITH enriched AS (
  SELECT *,
         COUNT(DISTINCT category_1) OVER (PARTITION BY orders_id) AS nb_cat_1
  FROM `course17.gwz_sales_17`
)
SELECT *,
       CASE WHEN nb_cat_1 = 1 THEN 'mono-category'
            WHEN nb_cat_1 > 1 THEN 'multi-category'
       END AS orders_cat_type
FROM enriched;

-- 2.1.1 One row per order
SELECT orders_id, SUM(turnover) AS orders_turnover
FROM `course17.gwz_sales_17`
GROUP BY orders_id
ORDER BY orders_id;

-- 2.1.2 Attach total revenue to each line
SELECT s.*, t.orders_turnover
FROM `course17.gwz_sales_17` AS s
LEFT JOIN (
  SELECT orders_id, SUM(turnover) AS orders_turnover
  FROM `course17.gwz_sales_17`
  GROUP BY orders_id
) AS t ON s.orders_id = t.orders_id
ORDER BY s.orders_id, s.products_id;

-- 2.2 Attach distinct category count to each line
SELECT s.*, t.nb_cat_1
FROM `course17.gwz_sales_17` AS s
LEFT JOIN (
  SELECT orders_id, COUNT(DISTINCT category_1) AS nb_cat_1
  FROM `course17.gwz_sales_17`
  GROUP BY orders_id
) AS t ON s.orders_id = t.orders_id
ORDER BY s.orders_id, s.products_id;
