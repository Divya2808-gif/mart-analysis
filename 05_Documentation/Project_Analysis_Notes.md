# ABC Mart – SQL Analysis Notes

**Analysis period:** March 2022 – August 2022  
**Database:** PostgreSQL  
**Tables referenced:** `fact_order_aggregate`, `fact_order_lines`, `dim_products`

This document organises the analysis descriptions and findings supplied for the project. The results below are transcribed from the supplied notes and have not been independently re-run against the database in this preparation step.

## Analysis 01 – Monthly Order Trend

**Business question:** How does the number of customer orders change from month to month?

**Objective:** Analyse monthly order volumes, identify the highest- and lowest-order months, and understand demand patterns over the six-month period.

**Dataset:** `fact_order_aggregate`; date column `order_placement_date`; order identifier `order_id`.

| Month | Total orders |
|---|---:|
| March 2022 | 5,407 |
| April 2022 | 5,253 |
| May 2022 | 5,417 |
| June 2022 | 5,213 |
| July 2022 | 5,339 |
| August 2022 | 5,100 |
| **Total** | **31,729** |

**Key findings:** May had the highest order count (5,417), while August had the lowest (5,100). Order volume fluctuated without a consistent month-on-month increase.

**Business insight:** Monthly order trends can support inventory and procurement planning. August's lower volume may warrant further investigation.

## Analysis 02 – Month-over-Month Order Growth

**Business question:** Are monthly orders increasing or decreasing?

**Objective:** Identify monthly increases and decreases in order volume.

**Table:** `fact_order_aggregate`  
**SQL concepts:** CTE, `LAG()`, window functions, `DATE_TRUNC()`.

**Supplied findings:** May had the highest order count (5,417) and August the lowest (5,100). The notes report May as the highest growth (+3.12%) and August as the highest decline (-4.48%). August's decline is flagged for further investigation.

**Query note:** The supplied query uses `LAG()` to return the previous month's order count. It does not calculate month-over-month percentage growth; that calculation would need to be added before claiming the query produced the reported percentages.

## Analysis 03 – Customer-wise Order and Delivery Quantity

**Business question:** How much quantity does each customer order, and how much is actually delivered?

**Objective:** Compare ordered and delivered quantities for each customer.

**Table:** `fact_order_lines`  
**SQL concepts:** `SUM()`, `GROUP BY`, `ORDER BY`.

**Supplied findings:**
- The analysis covers 35 customers.
- Customer 789622 had the highest ordered quantity (403,244 units) and delivered quantity (392,961 units).
- Customer 789520 had the lowest ordered quantity (363,197 units) and delivered quantity (336,929 units).
- Each customer had a lower delivered quantity than ordered quantity in the supplied results.

**Limitation:** This compares quantities only. It does not calculate a fulfilment percentage or identify late deliveries.

## Analysis 04 – Month-on-Month Order Performance

This section repeats the monthly order trend query from Analysis 01.

**Supplied findings:** May had the highest orders (5,417), August the lowest (5,100), and order volume fluctuated over the six months with a slight decline towards August.

**Business insight:** Monthly demand patterns can inform inventory and supply-chain planning.

## Analysis 05 – Monthly Delivery Performance

**Objective:** Analyse monthly delivery quantities.

**Table:** `fact_order_lines`

**Supplied findings:**
- May 2022 had the highest delivery volume: 2,220,444 units.
- August 2022 had the lowest delivery volume: 2,089,200 units.
- Delivery quantities fluctuated across the period, without a consistent upward or downward trend.

**Business insight:** Monitoring monthly delivery volumes can support supply-chain planning, inventory management and delivery performance monitoring.

## Analysis 06 – Product-wise Demand Analysis

**Objective:** Identify high- and low-demand products using total order quantity.

**Tables:** `fact_order_lines`, `dim_products`  
**SQL concepts:** `INNER JOIN`, `SUM()`, `GROUP BY`, `ORDER BY`.

**Supplied findings:**
- Highest-demand product: AM Milk 250 – 1,279,132 units.
- Lowest-demand product: AM Ghee 100 – 186,186 units.
- Milk products recorded the highest overall demand.
- Curd and Butter also showed relatively strong demand; Tea and Ghee had comparatively lower demand.

**Business insight:** Demand patterns can guide stock levels, procurement, replenishment and stock allocation.

## Analysis 07 – Product-wise Delivery Performance

**Objective:** Compare ordered and delivered quantities by product and evaluate delivery fulfilment.

**Tables:** `fact_order_lines`, `dim_products`

**Supplied findings:**
- Highest fulfilment: AM Biscuits 750 – 96.85%.
- Lowest fulfilment: AM Butter 250 – 96.36%.
- All 18 products had fulfilment rates above 96%.
- Every product had a gap between ordered and delivered quantities.

**Business insight:** Monitor lower-fulfilment products and investigate delivery gaps to improve replenishment and fulfilment.

## Analysis 08 – Monthly Delivery Fulfilment Performance

**Objective:** Compare monthly ordered and delivered quantities and evaluate fulfilment consistency.

| Month | Fulfilment |
|---|---:|
| March | 96.60% |
| April | 96.58% |
| May | 96.59% |
| June | 96.51% |
| July | 96.60% |
| August | 96.66% |

**Supplied findings:** May had the highest ordered quantity (2,298,831) and delivered quantity (2,220,444). August had the highest fulfilment (96.66%), while June had the lowest (96.51%). The notes report an average of approximately 96.59%.

**Business insight:** Higher delivery volume does not necessarily mean higher fulfilment efficiency. Focus on reducing the remaining undelivered quantity.

## Analysis 09 – Monthly Delivery Gap Analysis

**Objective:** Measure the difference between ordered and delivered quantities and the percentage undelivered.

| Month | Undelivered quantity | Gap |
|---|---:|---:|
| March | 77,742 | 3.40% |
| April | 75,216 | 3.42% |
| May | 78,387 | 3.41% |
| June | 76,710 | 3.49% |
| July | 77,554 | 3.40% |
| August | 72,170 | 3.34% |

**Supplied findings:** May had the highest undelivered quantity (78,387); August had the lowest (72,170). June had the highest undelivered percentage (3.49%), and August the lowest (3.34%).

**Business insight:** Investigate delivery shortages, particularly where the undelivered percentage is higher.

## Analysis 10 – Monthly On-Time Delivery Performance

**Objective:** Evaluate whether orders are delivered on or before the agreed delivery date.

**Supplied findings:**
- July had the highest on-time percentage: 71.80%.
- May had the lowest: 70.54%.
- May had the highest late order lines (2,874); August had the lowest (2,678).
- The notes report an average on-time performance of approximately 71.11%.

**Business insight:** Better delivery scheduling, transportation coordination and logistics planning may help reduce late deliveries.

## Analysis 11 – Monthly In-Full Delivery Performance

**Objective:** Evaluate whether the complete quantity ordered is delivered.

**Supplied findings:**
- August had the highest in-full percentage: 66.31%.
- June had the lowest: 65.69%.
- May had the highest number of in-full order lines (6,467).
- August had the lowest number of incomplete order lines (3,069).
- The notes report an average in-full performance of approximately 65.96%.

**Business insight:** Inventory management, demand forecasting and replenishment can help reduce incomplete deliveries.

## Analysis 12 – Monthly OTIF Performance

**Objective:** Evaluate the percentage of order lines delivered both on time and in full.

**Supplied findings:**
- July had the highest OTIF performance: 48.63%.
- May had the lowest: 47.63%.
- July had the highest successful OTIF lines (4,710).
- August had the lowest successful OTIF lines (4,353).
- The notes report that approximately 48% of order lines met both conditions.

**Business insight:** Improve delivery scheduling, inventory planning, demand forecasting and stock replenishment. The supplied analysis indicates significant scope to improve order fulfilment reliability.

## Overall project takeaway

The supplied analyses examine order demand, customer and product quantities, delivery fulfilment, delivery gaps, on-time performance, in-full performance and OTIF. Together, these measures provide a starting point for investigating operational performance and identifying opportunities in supply-chain planning.
