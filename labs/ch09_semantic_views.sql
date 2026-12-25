-- Snowflake Cortex AI & Agents · Lab for Chapter 9: Semantic views
-- Listings: 9.2, Example 9.1, 9.3, 9.4, 9.5, Example 9.2, Example 9.3
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- The semantic view names a Cortex Search service for product names, which the
-- book does not print. ADDED (ERRATA.md, item 8).
ALTER TABLE RETAIL_DB.GOLD.DIM_PRODUCT SET CHANGE_TRACKING = TRUE;
CREATE OR REPLACE CORTEX SEARCH SERVICE AI_DB.SEARCH.PRODUCT_NAME_SEARCH
  ON product_name
  WAREHOUSE = AI_WH
  TARGET_LAG = '1 day'
  AS (SELECT DISTINCT product_name FROM RETAIL_DB.GOLD.DIM_PRODUCT);

-- 9.2 Meridian's sales semantic view
CREATE OR REPLACE SEMANTIC VIEW AI_DB.SEMANTIC.RETAIL_SALES

  TABLES (
    sales    AS RETAIL_DB.GOLD.FACT_SALES_LINE
      PRIMARY KEY (sale_line_id)
      WITH SYNONYMS ('transactions', 'orders')
      COMMENT = 'One row per item sold, in stores and online, net of cancellations',
    stores   AS RETAIL_DB.GOLD.DIM_STORE
      PRIMARY KEY (store_id)
      COMMENT = 'All 420 stores plus the online channel as store_id 0',
    products AS RETAIL_DB.GOLD.DIM_PRODUCT
      PRIMARY KEY (product_id),
    stock    AS RETAIL_DB.GOLD.FACT_STOCK_DAILY
      PRIMARY KEY (store_id, product_id, snapshot_date)
      COMMENT = 'End-of-day stock on hand per store and product'
  )

  RELATIONSHIPS (
    sales_to_stores    AS sales (store_id)   REFERENCES stores,
    sales_to_products  AS sales (product_id) REFERENCES products,
    stock_to_stores    AS stock (store_id)   REFERENCES stores,
    stock_to_products  AS stock (product_id) REFERENCES products
  )

  FACTS (
    sales.net_line_amount AS line_amount_inr - discount_inr - tax_inr
      COMMENT = 'Revenue excluding GST and after all discounts, in INR',
    sales.line_cost       AS unit_cost_inr * quantity
  )

  DIMENSIONS (
    stores.region          AS region
      WITH SYNONYMS = ('zone', 'territory'),
    stores.store_name      AS store_name,
    stores.country         AS country_code,
    products.category      AS category,
    products.product_name  AS product_name
      WITH CORTEX SEARCH SERVICE AI_DB.SEARCH.PRODUCT_NAME_SEARCH,
    sales.sale_date        AS sale_date,
    sales.sale_month       AS DATE_TRUNC('month', sale_date),
    stock.snapshot_date    AS snapshot_date
  )

  METRICS (
    sales.net_sales        AS SUM(sales.net_line_amount)
      WITH SYNONYMS = ('revenue', 'turnover', 'sales')
      COMMENT = 'Net sales in INR excluding GST, after discounts and returns',
    sales.gross_margin     AS SUM(sales.net_line_amount) - SUM(sales.line_cost),
    sales.gross_margin_pct AS DIV0(sales.gross_margin, sales.net_sales) * 100,
    sales.units_sold       AS SUM(quantity),
    stock.stock_on_hand    NON ADDITIVE BY (stock.snapshot_date)
                           AS SUM(quantity_on_hand)
      COMMENT = 'Units in stock at the end of the latest day in the period'
  )

  COMMENT = 'Meridian sales, margin and stock for store and regional managers'

  AI_SQL_GENERATION 'All money is INR excluding GST unless the user asks otherwise. Weeks start on Monday. "This year" means the Indian financial year starting 1 April. Exclude store_id 0 (online) when the user asks about stores.';

-- Example 9.1: Inspect a deployed view.
-- @check rows>=1
DESCRIBE SEMANTIC VIEW AI_DB.SEMANTIC.RETAIL_SALES;

-- @optional
SHOW SEMANTIC METRICS    IN AI_DB.SEMANTIC.RETAIL_SALES;
-- @optional
SHOW SEMANTIC DIMENSIONS IN AI_DB.SEMANTIC.RETAIL_SALES;

-- 9.3 Composable semantic views (Preview). The listing imports two shared views,
-- SV_STORES and SV_SALES, that the book describes but does not print, and it puts them
-- in RETAIL_DB.SEMANTIC rather than AI_DB.SEMANTIC (ERRATA.md, item 9).
-- Build your shared views first, then run it yourself:
-- @manual
CREATE OR REPLACE SEMANTIC VIEW RETAIL_DB.SEMANTIC.SV_STORE_SALES
  IMPORTS (
    RETAIL_DB.SEMANTIC.SV_STORES,
    RETAIL_DB.SEMANTIC.SV_SALES METRICS (sales.net_sales)
  );

-- 9.4 Verified queries are a clause inside CREATE SEMANTIC VIEW (a fragment in the
-- book; see chapters/ch09-semantic-views/9.4-verified-queries.sql). Add it to the
-- statement above when you have expert-checked SQL.

-- 9.5 Querying a semantic view directly
-- @check rows>=1
SELECT * FROM SEMANTIC_VIEW(
  AI_DB.SEMANTIC.RETAIL_SALES
  METRICS (sales.net_sales, sales.gross_margin_pct)
  DIMENSIONS (stores.region, sales.sale_month)
)
WHERE sale_month >= '2026-04-01';

-- Example 9.2: A filtered, ranked question in SQL.
-- @check rows>=1
SELECT *
FROM SEMANTIC_VIEW(
  AI_DB.SEMANTIC.RETAIL_SALES
  METRICS    (sales.net_sales, sales.gross_margin_pct)
  DIMENSIONS (products.category)
  WHERE stores.region = 'West'
)
ORDER BY net_sales DESC
LIMIT 10;

-- Example 9.3: Prove the stock fix. With the sample data the plain sum is about 31 times
-- the last-day stock, as the book says.
-- @check rows=1
SELECT SUM(quantity_on_hand) AS wrong_stock_oct
FROM RETAIL_DB.GOLD.FACT_STOCK_DAILY
WHERE snapshot_date BETWEEN '2026-10-01' AND '2026-10-31';

-- @check rows=1
SELECT *
FROM SEMANTIC_VIEW(
  AI_DB.SEMANTIC.RETAIL_SALES
  METRICS (stock.stock_on_hand)
  WHERE stock.snapshot_date BETWEEN '2026-10-01' AND '2026-10-31'
);
