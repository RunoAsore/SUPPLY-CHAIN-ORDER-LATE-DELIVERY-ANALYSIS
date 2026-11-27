USE ACACapstoneProject;
go

Select * From ACACapstoneProject



--1 What share of orders is delivered late, on time, early and cancelled?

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



--2. What is the late delivery rate per shipping mode?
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



--3. Which markets and order regions have the highest late delivery rate?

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



--4. What is the average delay (in days) per shipping mode?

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



--5. Which 10 product categories have the highest sales, and which have the highest profit?
--HIGHEST SALES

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

--HIGHEST PROFIT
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



--6. Which product categories have negative total profit?

SELECT
    CategoryName,
    SUM(OrderProfitPerOrder) AS TotalProfit
FROM ACACapstoneProject
GROUP BY CategoryName
HAVING SUM(OrderProfitPerOrder) < 0
ORDER BY TotalProfit ASC;
--NO PRODUCT AS A NEGATIVE TOTAL PROFIT



--7. How do sales and order counts trend by year and month?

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




--8. What is total profit on late orders vs on-time orders?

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