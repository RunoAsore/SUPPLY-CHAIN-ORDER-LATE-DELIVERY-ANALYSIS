# SUPPLY CHAIN ORDER LATE DELIVERY ANALYSIS

> An end-to-end data analytics project covering Data Cleaning, Exploratory Analysis, SQL Queries and Power BI Visualization on a Supply Chain dataset.


<img width="673" height="377" alt="ACA Project" src="https://github.com/user-attachments/assets/9949e931-d0d9-40e8-8109-ecbf3b06b095" />

## 📌 Project Overview
This project explores the operational and financial performance of an e-commerce supply chain using the DataCo Smart Supply Chain for Big Data Analysis dataset.

The business scenario is straightforward: an e-commerce company is experiencing customer dissatisfaction linked to late deliveries.
Management needs a clearer picture of where delays occur, which shipping methods and markets are most affected, and whether late fulfilment is associated with lower profitability.

I took the raw dataset through a structured analytics workflow: data inspection and cleaning, SQL-based business analysis, and then the development of an interactive Power BI dashboard.

The goal is not simply to report numbers, but to make the data useful for understanding fulfilment performance and supporting better operational decisions.


## 🎯 Project Objectives
- Measure the proportion of orders delivered late, on time, early, and cancelled.
- Identify shipping modes with the highest late-delivery rates and average delays.
- Compare delivery performance across markets and order regions.
- Identify the product categories generating the highest sales and profit.
- Highlight product categories with negative total profit.
- Examine monthly and yearly sales and order-volume trends.
- Compare the profitability of late orders with on-time orders.
- Present the key findings in an interactive Power BI dashboard.

## 🗂️ Dataset

**Dataset:** DataCo Smart Supply Chain for Big Data Analysis

**Raw file:** DataCoSupplyChainDataset.csv

**Dataset size:** Approximately 180,000 order-line records and 53 columns.

The dataset contains order and shipping dates, scheduled and actual shipping durations, delivery status, shipping mode, market, order region, product category, customer segment, sales, discounts and profit-related fields etc.

**Dataset source:** https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis


## 🧰 Tools & Technologies

**Microsoft Excel:** Initial data inspection, cleaning, date preparation and data-quality checks.

**SQL:** Querying the cleaned data, calculating KPI and answering the business questions.

**Microsoft Power BI:** Data modelling, measures, interactive visuals and dashboard development.


## Git & GitHub Version control, project documentation and sharing the work.

## 🔍 Project Workflow

**1. Data Understanding & Preparation --- Excel**:
Before analysis, I inspect the raw file, understand the available fields and prepare the data for reliable reporting.

Planned cleaning and preparation tasks:

- Remove columns that have no analytical value or contain masked/sensitive information:
  - *Customer Email*
  - *Customer Password*
  - *Product Description* (empty)
  - *Product Image*
  - *Order Zipcode* (mostly blank)
- Combine *Customer Fname* and *Customer Lname* into a *Customer Name* field where required for analysis.
- Convert *order date (DateOrders)* and *shipping date (DateOrders)* into proper date fields.
- Extract the order year and month for trend analysis.
- Create a calculated *Delay_Days* field:
  *Delay_Days = Days for shipping (real) - Days for shipment (scheduled)*
- Check for duplicate order-item rows and investigate negative sales values.
- Standardize text fields by trimming unnecessary spaces and applying consistent casing to category and region names.
- Record removed columns, data-quality issues and any filtering or limitations in the project log.

**2. Business Analysis --- SQL**:
After cleaning and validating the dataset, I used SQL to answer the core business questions.

## Key Business Questions Answered And Their Queries

USE ACACapstoneProject;
go

Select * From ACACapstoneProject



**--1 What share of orders is delivered late, on time, early and cancelled?**

SELECT
DeliveryStatus,
COUNT(*) AS TotalOrders
FROM ACACapstoneProject
GROUP BY DeliveryStatus
ORDER BY TotalOrders DESC;


SELECT
OrderStatus,
COUNT(*) AS TotalOrders
FROM ACACapstoneProject
GROUP BY OrderStatus
ORDER BY TotalOrders DESC;




WITH OrderDelivery AS
(
SELECT DISTINCT
OrderID,
DeliveryStatus
FROM ACACapstoneProject
WHERE OrderID IS NOT NULL
),
TotalOrders AS
(
SELECT COUNT(DISTINCT OrderID) AS TotalOrders
FROM ACACapstoneProject
)
SELECT
DeliveryStatus,
COUNT(*) AS NumberOfOrders,
CONCAT(
CAST(
COUNT(*) * 100.0 / TotalOrders
AS DECIMAL(6,2)
),
'%'
) AS PercentageShare
FROM OrderDelivery
CROSS JOIN TotalOrders
GROUP BY DeliveryStatus, TotalOrders
ORDER BY COUNT(*) DESC;



**--2. What is the late delivery rate per shipping mode?**
SELECT
    ShippingMode,
    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CASE
        WHEN DeliveryStatus = 'Late delivery'
        THEN OrderID
    END) AS LateOrders,

    CAST(
        COUNT(DISTINCT CASE
            WHEN DeliveryStatus = 'Late delivery'
            THEN OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(6,2)
    ) AS LateDeliveryRate

FROM ACACapstoneProject
GROUP BY ShippingMode
ORDER BY LateDeliveryRate DESC;



**--3. Which markets and order regions have the highest late delivery rate?**

--MARKET
SELECT
    Market,
    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CASE
        WHEN DeliveryStatus = 'Late delivery'
        THEN OrderID
    END) AS LateOrders,

    CAST(
        COUNT(DISTINCT CASE
            WHEN DeliveryStatus = 'Late delivery'
            THEN OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(6,2)
    ) AS LateDeliveryRate

FROM ACACapstoneProject
GROUP BY Market
ORDER BY LateDeliveryRate DESC;


--REGION
SELECT
    OrderRegion,
    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CASE
        WHEN DeliveryStatus = 'Late delivery'
        THEN OrderID
    END) AS LateOrders,

    CAST(
        COUNT(DISTINCT CASE
            WHEN DeliveryStatus = 'Late delivery'
            THEN OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(6,2)
    ) AS LateDeliveryRate

FROM ACACapstoneProject
GROUP BY OrderRegion
ORDER BY LateDeliveryRate DESC;



**--4. What is the average delay (in days) per shipping mode?**

WITH OrderDelays AS
(
    SELECT DISTINCT
        OrderID,
        ShippingMode,
        DelayDays
    FROM ACACapstoneProject
    WHERE OrderID IS NOT NULL
)
SELECT
    ShippingMode,
    COUNT(*) AS TotalOrders,
    CAST(
        AVG(CAST(DelayDays AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS AverageDelayDays
FROM OrderDelays
GROUP BY ShippingMode
ORDER BY AverageDelayDays DESC;



**--5. Which 10 product categories have the highest sales, and which have the highest profit?**
*--HIGHEST SALES*

WITH CleanData AS
(
    SELECT DISTINCT
        OrderItemID,
        CategoryName,
        Sales,
        OrderProfitPerOrder
    FROM ACACapstoneProject
)
SELECT TOP 10
    CategoryName,
    SUM(Sales) AS TotalSales
FROM CleanData
GROUP BY CategoryName
ORDER BY TotalSales DESC;

*--HIGHEST PROFIT*
WITH CleanData AS
(
    SELECT DISTINCT
        OrderItemID,
        CategoryName,
        Sales,
        OrderProfitPerOrder
    FROM ACACapstoneProject
)
SELECT TOP 10
    CategoryName,
    SUM(OrderProfitPerOrder) AS TotalProfit
FROM CleanData
GROUP BY CategoryName
ORDER BY TotalProfit DESC;



**--6. Which product categories have negative total profit?**

SELECT
    CategoryName,
    SUM(OrderProfitPerOrder) AS TotalProfit
FROM ACACapstoneProject
GROUP BY CategoryName
HAVING SUM(OrderProfitPerOrder) < 0
ORDER BY TotalProfit ASC;
*--NO PRODUCT AS A NEGATIVE TOTAL PROFIT*



**--7. How do sales and order counts trend by year and month?**

WITH CleanedData AS
(
    SELECT DISTINCT
        OrderItemID,
        OrderID,
        OrderDateDateOrders,
        Sales
    FROM ACACapstoneProject
)
SELECT
    YEAR(OrderDateDateOrders) AS OrderYear,
    MONTH(OrderDateDateOrders) AS OrderMonth,
    DATENAME(MONTH, OrderDateDateOrders) AS MonthName,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    CAST(
        SUM(Sales) AS DECIMAL(18,2)
    ) AS TotalSales

FROM CleanedData
WHERE OrderDateDateOrders IS NOT NULL
GROUP BY
    YEAR(OrderDateDateOrders),
    MONTH(OrderDateDateOrders),
    DATENAME(MONTH, OrderDateDateOrders)

ORDER BY
    OrderYear,
    OrderMonth;




**--8. What is total profit on late orders vs on-time orders?**

WITH CleanedData AS
(
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY OrderItemID
            ORDER BY OrderItemID
        ) AS RowNum
    FROM ACACapstoneProject
)
SELECT
    DeliveryStatus,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    CAST(
        SUM(OrderProfitPerOrder) AS DECIMAL(18,2)
    ) AS TotalProfit
FROM CleanedData
WHERE RowNum = 1
  AND DeliveryStatus IN (
      'Late delivery',
      'Shipping on time'
  )
GROUP BY DeliveryStatus
ORDER BY TotalProfit DESC;

**3. Interactive Dashboard --- Power BI**:
The final dashboard brings the analysis together in a format that allows users to explore delivery performance and business results.

**KPI Cards**
- Total Orders
- Total Sales
- Total Profit
- Late Delivery %
- Average Delay (Days)

**Interactive Slicers**
- Year
- Market
- Shipping Mode
- Customer Segment
