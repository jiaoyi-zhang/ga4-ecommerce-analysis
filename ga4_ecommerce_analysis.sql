-- ============================================================
-- GA4 sample e-commerce analysis (Google Merchandise Store)
-- Dataset: bigquery-public-data.ga4_obfuscated_sample_ecommerce
-- Date range: 2020-11-01 to 2021-01-31 (the full sample)
-- Run each query separately in BigQuery.
-- Each one scans well under the BigQuery sandbox's free 1 TB/month.
-- ============================================================


-- ------------------------------------------------------------
-- Query 1: Purchase funnel + drop-off at each step
-- Counts unique users who did each step at least once.
-- ------------------------------------------------------------
WITH funnel AS (
  SELECT
    COUNT(DISTINCT IF(event_name = 'view_item',      user_pseudo_id, NULL)) AS view_item,
    COUNT(DISTINCT IF(event_name = 'add_to_cart',    user_pseudo_id, NULL)) AS add_to_cart,
    COUNT(DISTINCT IF(event_name = 'begin_checkout', user_pseudo_id, NULL)) AS begin_checkout,
    COUNT(DISTINCT IF(event_name = 'purchase',       user_pseudo_id, NULL)) AS purchase
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)
SELECT
  view_item,
  add_to_cart,
  begin_checkout,
  purchase,
  ROUND(100 * (1 - add_to_cart / view_item), 1)      AS drop_view_to_cart_pct,
  ROUND(100 * (1 - begin_checkout / add_to_cart), 1) AS drop_cart_to_checkout_pct,
  ROUND(100 * (1 - purchase / begin_checkout), 1)    AS drop_checkout_to_purchase_pct,
  ROUND(100 * purchase / view_item, 2)               AS overall_view_to_purchase_pct
FROM funnel;


-- ------------------------------------------------------------
-- Query 2: Conversion rate and revenue by traffic source (medium)
-- traffic_source = the channel that first brought the user.
-- ------------------------------------------------------------
WITH users AS (
  SELECT
    user_pseudo_id,
    ANY_VALUE(traffic_source.medium) AS medium,
    MAX(IF(event_name = 'purchase', 1, 0)) AS purchased,
    SUM(IF(event_name = 'purchase', ecommerce.purchase_revenue, 0)) AS revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  GROUP BY user_pseudo_id
)
SELECT
  medium,
  COUNT(*)                                  AS users,
  SUM(purchased)                            AS buyers,
  ROUND(100 * SUM(purchased) / COUNT(*), 2) AS conversion_rate_pct,
  ROUND(SUM(revenue), 0)                    AS revenue_usd
FROM users
GROUP BY medium
ORDER BY users DESC;


-- ------------------------------------------------------------
-- Query 3: Top 10 products by purchase revenue
-- ------------------------------------------------------------
SELECT
  item.item_name,
  item.item_category,
  SUM(item.quantity)               AS units_sold,
  ROUND(SUM(item.item_revenue), 0) AS revenue_usd
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
  UNNEST(items) AS item
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase'
GROUP BY item.item_name, item.item_category
ORDER BY revenue_usd DESC
LIMIT 10;
