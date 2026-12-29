# maven-fuzzy-factory-powerbi
## Project Summary

**The Maven Fuzzy Factory — E-Commerce Sales, Traffic & QA Portfolio** analyzes multi-year performance from **March 2012 – March 2015** using SQL Server queries, an Excel reconciliation workbook (`muven_fuzzy_workbook.xlsx`), and a 3-page Power BI report (`rio project 2.pdf` + `.pbix` backup). Because native Power BI Service publishing requires a work or school account, this repository pairs static visual exports with auditable source files and data-quality notes.

- **Headline Metrics:** $1.94M total revenue, $1.22M gross profit (62.74% margin), 32,313 orders (40,025 units sold), 472,871 sessions, 6.83% conversion rate, and $59.99 AOV.
- **Core Pages Covered:** Executive Summary (seasonality, sessions vs. orders, device mix), Traffic & Conversion (UTM channels, funnel stages, tracking-gap alert), and Sales Performance (product revenue, profit, units vs. orders, monthly AOV).
- **Key Data-Quality Finding:** Order tables record 32,313 orders versus 27,972 completed funnel orders (4,341 untracked, ~13.4%, likely from thank-you page tags, redirects, or ad blockers)—so transactional tables serve as the source of truth for revenue and order totals, while funnel completion is treated as a lower bound.
- **Channel Takeaway:** `organic` leads UTM conversion (7.34%, $4.46 revenue/session), whereas `socialbook` trails (3.21%, $2.08 revenue/session).
## Business Questions Answered
- **Growth & Profitability:** How did revenue ($1.94M), gross profit ($1.22M, 62.74% margin), order volume (32,313), and AOV ($59.99) trend across March 2012 – March 2015, including seasonality?
- **Traffic Quality & Channels:** Which UTM sources and devices drive the highest conversion rates and revenue per session (for example, `organic` at 7.34% / $4.46 vs. `socialbook` at 3.21% / $2.08)?
- **Checkout Friction:** Where do visitors drop off in the web funnel, and how much of the gap between orders (32,313) and funnel completions (27,972) is tracking loss rather than lost sales?
- **Product Mix & Basket Size:** Which products carry the revenue and profit load, and how do multi-item orders affect units sold (40,025) relative to order counts?
- **Repeat Behavior:** How much of the business relies on repeat customers versus first-time buyers?
## Dashboard Previews
1. **Executive Summary**
   ![Executive Summary](01-executive-summary.png.png)
2. **Traffic & Conversion**
   ![Traffic and Conversion](02-traffic-and-conversion.png.png)
3. **Sales Performance**
   ![Sales Performance](03-sales-performance.png.png)

## Project Files & Downloads
- **Final PDF Export:** `rio project 2.pdf`
- **SQL Queries:** Uploaded `.sql` files (server names, credentials, and PII removed)
- **Excel QA Workbook:** `muven_fuzzy_workbook.xlsx` 
- **Power BI File (`.pbix`):** [Google Drive / OneDrive link](https://drive.google.com/file/d/19GGqMUM8RXi0W0BvDS0TwjOnRKL-fpEI/view?usp=drive_link) (too large for direct GitHub upload)

## Methodology & QA Notes
- Verified SQL Server exports in Excel (`README`, `Data_Quality`, query tabs,`KPI_Summary`).
- Standardised AOV labels to `AOV` ($59.99) and documented the order-to-funnel tracking gap rather than altering transactional totals.
