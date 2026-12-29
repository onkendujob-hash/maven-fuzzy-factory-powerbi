CREATE DATABASE maven_fazzy_fuctory;
USE maven_fazzy_fuctory;

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  created_at DATETIME,
  product_name VARCHAR(100)
);

CREATE TABLE website_sessions (
  website_session_id INT PRIMARY KEY,
  created_at DATETIME,
  user_id INT,
  is_repeat_session TINYINT,
  utm_source VARCHAR(50),
  utm_campaign VARCHAR(50),
  utm_content VARCHAR(50),
  device_type VARCHAR(20),
  http_referer VARCHAR(255)
);
SELECT * FROM website_pageviews;
CREATE TABLE website_pageviews (
  website_pageview_id INT PRIMARY KEY,
  created_at DATETIME,
  website_session_id INT,
  pageview_url VARCHAR(255)
);

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  created_at DATETIME,
  website_session_id INT,
  user_id INT,
  primary_product_id INT,
  items_purchased INT,
  price_usd DECIMAL(10,2),
  cogs_usd DECIMAL(10,2)
);

CREATE TABLE order_items (
  order_item_id INT PRIMARY KEY,
  created_at DATETIME,
  order_id INT,
  product_id INT,
  is_primary_item TINYINT,
  price_usd DECIMAL(10,2),
  cogs_usd DECIMAL(10,2)
);

CREATE TABLE order_item_refunds (
  order_item_refund_id INT PRIMARY KEY,
  created_at DATETIME,
  order_item_id INT,
  order_id INT,
  refund_amount_usd DECIMAL(10,2)
);
SELECT * FROM products;

DROP DATABASE IF EXISTS maven_fazzy_fuctory;

CREATE DATABASE IF NOT EXISTS maven_fazzy_fuctory;
USE maven_fazzy_fuctory;

LOAD DATA INFILE 'C:\ProgramData\MySQL\MySQL Server 8.0\Uploads'
INTO TABLE orders
FIELDS TERMINATED BY ','
IGNORE 1 LINES;
SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';

TRUNCATE TABLE orders;

LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(order_id, @raw_created_at, website_session_id, user_id, primary_product_id, items_purchased, price_usd, cogs_usd)
SET created_at = STR_TO_DATE(@raw_created_at, '%d/%m/%Y %H:%i');

TRUNCATE TABLE products;

LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(product_id, @raw_created_at, product_name)
SET created_at = STR_TO_DATE(@raw_created_at, '%d/%m/%Y %H:%i');

SELECT COUNT(*) FROM order_items;
LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(order_item_id, @raw_created_at, order_id, product_id, is_primary_item, price_usd, cogs_usd)
SET created_at = STR_TO_DATE(@raw_created_at, '%d/%m/%Y %H:%i');

LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_item_refunds.csv'
INTO TABLE order_item_refunds
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(order_item_refund_id, @raw_created_at, order_item_id, order_id, refund_amount_usd)
SET created_at = STR_TO_DATE(@raw_created_at, '%d/%m/%Y %H:%i');
SELECT COUNT(*) FROM website_pageviews;


LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/website_pageviews.csv'
INTO TABLE website_pageviews
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(website_pageview_id, @raw_created_at, website_session_id, pageview_url)
SET created_at = STR_TO_DATE(@raw_created_at, '%d/%m/%Y %H:%i');

--- question one 
WITH s AS (
SELECT DATE_FORMAT(created_at, '%Y-%M-01') AS month,website_session_id
FROM website_sessions ),
o AS ( SELECT DATE_FORMAT(created_at, '%Y-%M-01') AS MONTH, order_id, website_session_id, price_usd, cogs_usd FROM orders)
SELECT s.month,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)          AS orders,
       ROUND(COUNT(DISTINCT o.order_id) / COUNT(DISTINCT s.website_session_id), 3) AS conv_rate,
       ROUND(SUM(o.price_usd), 2)          AS revenue
FROM s
LEFT JOIN o USING (website_session_id)
GROUP BY s.month
ORDER BY s.month;

--- question 2 (Sessions & orders by UTM source)
SELECT s.utm_source,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)          AS orders,
       ROUND(COUNT(DISTINCT o.order_id) / COUNT(DISTINCT s.website_session_id), 3) AS conv_rate,
       ROUND(SUM(o.price_usd) / COUNT(DISTINCT s.website_session_id), 2) AS revenue_per_session
FROM website_sessions s
LEFT JOIN orders o USING (website_session_id)
GROUP BY s.utm_source
ORDER BY sessions DESC;

SELECT DATE_FORMAT(created_at,'%Y-%m-1') AS month, utm_source, COUNT(DISTINCT website_session_id) AS sessions
FROM website_sessions
GROUP BY utm_source,month
order by month


SELECT DATE_FORMAT(created_at, '%Y-%m-01') AS month,
    COUNT(DISTINCT CASE WHEN utm_source = 'gsearch' THEN website_session_id END) AS gsearch_sessions,
    COUNT(DISTINCT CASE WHEN utm_source = 'bsearch' THEN website_session_id END) AS bsearch_sessions,
    COUNT(DISTINCT CASE WHEN utm_source = 'socialbook' THEN website_session_id END) AS socialbook_sessions,
    COUNT(DISTINCT CASE WHEN utm_source IS NULL THEN website_session_id END) AS direct_or_organic_sessions,
    COUNT(DISTINCT website_session_id) AS total_sessions
FROM website_sessions
GROUP BY
    month
ORDER BY
    month;
    
SELECT w.device_type,COUNT(DISTINCT w.website_session_id) AS sessions,COUNT(DISTINCT o.order_id) AS orders,
ROUND(COUNT(DISTINCT o.order_id) / COUNT(DISTINCT w.website_session_id), 3) AS conv_rate
FROM website_sessions w LEFT JOIN orders o USING (website_session_id)
GROUP BY w.device_type

SELECT DATE_FORMAT(created_at, '%Y-%m-01') AS month,
       COUNT(*) AS orders,
       ROUND(SUM(price_usd), 2) AS revenue,
       ROUND(SUM(cogs_usd), 2)  AS cogs,
       ROUND(SUM(price_usd - cogs_usd), 2) AS gross_profit,
       ROUND(SUM(price_usd - cogs_usd) / SUM(price_usd), 3) AS margin_pct,
       ROUND(AVG(price_usd), 2) AS aov
FROM orders
GROUP BY month
ORDER BY month;

SELECT
    DATE_FORMAT(STR_TO_DATE(created_at, '%d/%m/%Y %H:%i'), '%Y-%m') AS revenue_month,
    COUNT(order_id) AS orders,
    SUM(items_purchased) AS items_sold,
    ROUND(SUM(price_usd), 2) AS revenue_usd,
    ROUND(SUM(cogs_usd), 2) AS cogs_usd,
    ROUND(SUM(price_usd - cogs_usd), 2) AS gross_profit_usd
FROM orders
GROUP BY revenue_month
ORDER BY revenue_month ASC;
    
    
SELECT p.product_name,
       COUNT(DISTINCT oi.order_item_id)  AS items_sold,
       COUNT(DISTINCT r.order_item_refund_id) AS items_refunded,
       ROUND(COUNT(DISTINCT r.order_item_refund_id) / COUNT(DISTINCT oi.order_item_id), 3) AS refund_rate,
       ROUND(SUM(r.refund_amount_usd), 2) AS refund_total
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN order_item_refunds r ON r.order_item_id = oi.order_item_id
GROUP BY p.product_name
ORDER BY refund_rate DESC;

SELECT p.product_name,
       SUM(oi.is_primary_item = 1) AS primary_units,
       SUM(oi.is_primary_item = 0) AS secondary_units,
       ROUND(SUM(oi.price_usd), 2) AS revenue,
       ROUND(SUM(oi.price_usd - oi.cogs_usd), 2) AS gross_profit,
       SUM(oi.is_primary_item = 1) + SUM(oi.is_primary_item = 0) AS total_units
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;


SELECT *
FROM orders
LIMIT 1000;
Total Sessions = DISTINCTCOUNT ( website_sessions[website_session_id] )

SELECT s.device_type,
       COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)          AS orders,
       ROUND(COUNT(DISTINCT o.order_id) / COUNT(DISTINCT s.website_session_id), 3) AS conv_rate
FROM website_sessions s
LEFT JOIN orders o USING (website_session_id)
GROUP BY s.device_type;

SELECT
    s.device_type,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM website_sessions AS s
LEFT JOIN Orders AS o
    ON o.website_session_id = s.website_session_id
WHERE s.device_type = 'mobile' 
OR s.device_type = 'desktop'
GROUP BY s.device_type;

SELECT w.pageview_url,COUNT(DISTINCT s.website_session_id) as TOTAL_SESSIONS
FROM website_pageviews as w LEFT JOIN website_sessions AS s
	ON w.website_session_id = s.website_session_id
GROUP BY w.pageview_url


SELECT COUNT(DISTINCT order_id) as total
FROM orders

SELECT
  s.device_type,
  COUNT(DISTINCT o.order_id) AS orders
FROM orders o
LEFT JOIN website_sessions s
  ON o.website_session_id = s.website_session_id
GROUP BY s.device_type;
 
 
 WITH order_complete_sessions AS (
  SELECT DISTINCT
    website_session_id,
    COUNT(*) AS order_complete_events
  FROM website_pageview
  WHERE pageview_url = '/thank-you' -- or your exact order_complete URL/step name
  GROUP BY website_session_id
)
SELECT
  COUNT(DISTINCT o.order_id) AS total_orders,
  COUNT(DISTINCT CASE
    WHEN p.website_session_id IS NOT NULL THEN o.order_id
  END) AS orders_with_pageview_match,
  COUNT(DISTINCT CASE
    WHEN p.website_session_id IS NULL THEN o.order_id
  END) AS orders_missing_pageview,
  COALESCE(SUM(p.order_complete_events), 0) AS total_order_complete_events
FROM orders o
LEFT JOIN order_complete_sessions p
  ON o.website_session_id = p.website_session_id;
  
  SHOW TABLES IN maven_fazzy_fuctory;
  
SELECT DISTINCT pageview_url
FROM website_pageviews
WHERE pageview_url LIKE '%thank%'
   OR pageview_url LIKE '%order%'
   OR pageview_url LIKE '%complete%';  
  
 WITH order_complete_sessions AS (
  SELECT
    website_session_id,
    COUNT(*) AS order_complete_events
  FROM website_pageviews
  WHERE pageview_url = '/thank-you-for-your-order' -- replace with the exact URL from step 1
  GROUP BY website_session_id
)
SELECT
  COUNT(DISTINCT o.order_id) AS total_orders,
  COUNT(DISTINCT CASE
    WHEN p.website_session_id IS NOT NULL THEN o.order_id
  END) AS orders_with_pageview_match,
  COUNT(DISTINCT CASE
    WHEN p.website_session_id IS NULL THEN o.order_id
  END) AS orders_missing_pageview,
  COALESCE(SUM(p.order_complete_events), 0) AS total_order_complete_events
FROM orders o
LEFT JOIN order_complete_sessions p
  ON o.website_session_id = p.website_session_id; 
  
  
  SELECT
  COUNT(DISTINCT o.order_id) AS missing_confirm_orders,
  COUNT(DISTINCT CASE WHEN wp.website_session_id IS NOT NULL THEN o.order_id END) AS has_other_pageviews
FROM orders o
LEFT JOIN (
  SELECT DISTINCT website_session_id
  FROM website_pageviews
  WHERE pageview_url = '/thank-you-for-your-order' -- same filter you used
) conf
  ON o.website_session_id = conf.website_session_id
LEFT JOIN website_pageviews wp
  ON o.website_session_id = wp.website_session_id
WHERE conf.website_session_id IS NULL;

SELECT  SUM(price_usd) as total_revenue
FROM orders

SELECT COUNT(DISTINCT order_id) as totol_orders
FROM order_items

  WITH refunds_by_item AS (
  SELECT
    order_item_id,
    SUM(refund_amount_usd) AS refund_usd
  FROM order_item_refunds
  GROUP BY order_item_id
)
SELECT
  p.product_id,
  p.product_name,
  DATE_FORMAT(o.created_at, '%Y-%m-01') AS month_start,
  COUNT(oi.order_item_id) AS units_sold,
  SUM(CASE WHEN oi.is_primary_item = 1 THEN 1 ELSE 0 END) AS primary_units,
  SUM(oi.price_usd) AS revenue_usd,
  SUM(oi.price_usd - oi.cogs_usd) AS gross_profit_usd,
  COALESCE(SUM(r.refund_usd), 0) / NULLIF(SUM(oi.price_usd), 0) AS refund_rate
FROM order_items oi
JOIN orders o
  ON oi.order_id = o.order_id
JOIN products p
  ON oi.product_id = p.product_id
LEFT JOIN refunds_by_item r
  ON oi.order_item_id = r.order_item_id
GROUP BY
  p.product_id,
  p.product_name,
  DATE_FORMAT(o.created_at, '%Y-%m-01')
ORDER BY
  p.product_id,
  month_start;
  
  SELECT COUNT(DISTINCT order_id) as total_orders
  FROM order_items
  
  
  
  
  
  



