# Olist E-Commerce Sales & RFM Customer Segmentation (SQL + Tableau)

End-to-end analytics project on the Brazilian **Olist** e-commerce dataset (**100k+ orders**). I built this project to practice working with a real multi-table relational database in **MySQL 8.0**, segment customers with **RFM analysis**, and translate the findings into an interactive **Tableau Public** dashboard.

## Live Dashboard
**[Explore the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/darja.aksyuchyts/viz/OlistE-commerceSalesDeliveryDashboard/OlistE-commerceDashboard)**

![Olist E-Commerce Dashboard](Dashboard.png)

## Business Problem
In e-commerce, acquiring new customers is expensive. The goal of this analysis was to answer three practical questions:
1. How are revenue and order volume trending over time?
2. Which customer segments drive the majority of revenue?
3. Which customers are at risk of churning and should be targeted by retention campaigns?

## What I Built
- **Data Cleaning & Relational Modeling (MySQL 8.0):** Joined transactional tables (orders, customers, payments, order items), filtered out canceled/unavailable orders, and checked for duplicates and missing values to avoid double-counting revenue.
- **Exploratory Data Analysis (SQL):** Analyzed monthly sales trends, order volumes, and revenue distribution across the marketplace.
- **RFM Segmentation (SQL):** Built a **Recency, Frequency, Monetary** scoring model using **CTEs** and window functions (`NTILE`) to classify customers into actionable tiers (*Champions*, *Loyal*, *At Risk*, *Hibernating*).
- **Interactive Dashboard (Tableau Public):** Visualized KPIs, sales seasonality, and RFM segment breakdowns with interactive filters for non-technical stakeholders.

## Key Insights & Recommendations
- **Focus on high-value segments:** A relatively small group of *Champions* and *Loyal* customers generates a disproportionate share of total revenue — keeping them engaged with loyalty perks gives the highest ROI.
- **Win-back opportunity:** Targeting *At Risk* customers (high past spend, long time since last purchase) with personalized discounts is more cost-effective than broad acquisition ads.

## Tech Stack
- **SQL:** MySQL 8.0, MySQL Workbench (JOINs, CTEs, Window Functions, Aggregations)
- **BI & Visualization:** Tableau Public (KPI cards, interactive filters, segment charts)
