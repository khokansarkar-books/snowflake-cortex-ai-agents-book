-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 9 · Section 9.2 Meridian's sales semantic view
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
