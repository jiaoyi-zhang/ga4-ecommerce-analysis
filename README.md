# GA4 E-commerce Analysis in BigQuery

Analyzing Google Merchandise Store data with SQL to find where shoppers drop off, which traffic sources convert best, and which products drive revenue.

**Tools:** Google BigQuery (SQL), Google Analytics 4 data

## Data

- **Source:** [`bigquery-public-data.ga4_obfuscated_sample_ecommerce`](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset), Google's public GA4 sample from the Google Merchandise Store
- **Period:** November 1, 2020 to January 31, 2021
- **Structure:** one row per event, one table per day (`events_YYYYMMDD`); product details are stored in the nested `items` field

## Questions

1. Where in the purchase funnel do shoppers drop off the most?
2. Which traffic sources convert visitors into buyers best?
3. Which products bring in the most revenue?

## Results

### 1. Purchase funnel

| Step | Users | Drop-off from previous step |
|---|---:|---:|
| View item | 61,252 | – |
| Add to cart | 12,545 | 79.5% |
| Begin checkout | 9,715 | 22.6% |
| Purchase | 4,419 | 54.5% |

- 7.21% of users who viewed a product went on to buy.
- The biggest drop in user count is from viewing to adding to cart (79.5%).
- More than half of the users who started checkout (54.5%) did not finish. These shoppers had already shown strong intent to buy, so the checkout step would be a good candidate for an A/B test.

### 2. Traffic sources

| Medium | Users | Buyers | Conversion rate | Revenue (USD) |
|---|---:|---:|---:|---:|
| organic | 98,639 | 1,292 | 1.31% | 98,365 |
| (none) | 63,542 | 944 | 1.49% | 72,580 |
| \<Other\> | 44,648 | 497 | 1.11% | 35,208 |
| referral | 42,572 | 995 | 2.34% | 88,078 |
| cpc | 13,446 | 157 | 1.17% | 11,391 |

- Referral traffic converts at 2.34%, nearly twice the rate of organic search (1.31%).
- Revenue per user follows the same pattern: about $2.07 for referral vs. $1.00 for organic.
- The `(data deleted)` row was excluded, because Google obfuscated this sample and that row is not reliable.

### 3. Top products by revenue

| Product | Category | Units sold | Revenue (USD) |
|---|---|---:|---:|
| Google Zip Hoodie F/C | Apparel | 271 | 13,692 |
| Google Men's Tech Fleece Grey | Apparel | 134 | 9,965 |
| Google Badge Heavyweight Pullover Black | Apparel | 198 | 9,573 |
| Super G Unisex Joggers | Shop by Brand | 289 | 8,947 |
| Google Crewneck Sweatshirt Green | Apparel | 178 | 8,118 |
| Google Crewneck Sweatshirt Navy | Uncategorized Items | 136 | 6,204 |
| Google Men's Puff Jacket Black | Apparel | 64 | 6,187 |
| Google Sherpa Zip Hoodie Charcoal | Apparel | 107 | 5,956 |
| Google Men's Tech Fleece Vest Charcoal | Apparel | 84 | 5,549 |
| Google Women's Puff Jacket Black | Apparel | 57 | 5,313 |

- Apparel leads revenue, mostly hoodies, fleece, and jackets.

## Limitations

- **Funnel method:** each step counts unique users who did that event at least once. It does not track each user through the steps in order. A next step is to build a sequential funnel per user.
- **Seasonality:** the data covers only November to January, so winter apparel is likely boosted by the season.
- **Obfuscated data:** Google altered parts of this sample to protect privacy, so the numbers describe patterns, not exact real-world business results.

## How to run

1. Open [BigQuery](https://console.cloud.google.com/bigquery). A free BigQuery sandbox works; no credit card is needed.
2. Open [`ga4_ecommerce_analysis.sql`](ga4_ecommerce_analysis.sql) and run each query separately.
