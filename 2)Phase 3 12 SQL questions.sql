                                 Phase 3: 12 SQL questions

1) Monthly bookings.


SELECT
   MONTH(booked_at) AS Month,
    YEAR(booked_at) AS Year,
   COUNT(*) AS No_Of_Bookings
FROM  [booking].[bookings]
GROUP BY MONTH(booked_at),YEAR(booked_at)
ORDER BY YEAR(booked_at), MONTH(booked_at);

2) Top 10 services by revenue (payments).


SELECT TOP 10
    S.service_id,
    S.[service_name],
    SUM(B.quoted_price_pkr) as Revenue
FROM [catalog].[services] S
JOIN [booking].[bookings] B
ON S.service_id = B.service_id
GROUP BY S.service_id, S.[service_name]
ORDER BY   SUM(B.quoted_price_pkr) DESC


 3)Bookings by status.



SELECT
   status,
   COUNT(*) AS No_Of_Bookings
FROM [booking].[bookings]
GROUP BY status

4) Customers and revenue per area.

SELECT 
   B.area,
   COUNT(DISTINCT C.customer_id) AS No_Of_Customers,
   SUM(B.quoted_price_pkr) AS Revenue
FROM [customer].[customers] C
JOIN [booking].[bookings] B
ON C.customer_id = B.customer_id
GROUP BY B.area

5)Average rating per category (min 50 reviews).


SELECT 
   S.CATEGORY,
   AVG(R.RATING) AS AVERAGE_RATING
FROM [booking].[bookings] B
JOIN [catalog].[services] S
ON B.[service_id] = S.[service_id]
JOIN [booking].[reviews] R
ON B.[booking_id] = R.[booking_id]
GROUP BY S.CATEGORY
HAVING COUNT(R.Rating) >= 50



6) Payment method share with average amount.

SELECT
   Method AS Payment_method,
   AVG(amount_pkr) AS Average_Amount
FROM [finance].[payments]
GROUP BY method

7) Average days from booking to scheduled date per area.

SELECT
    Area,
    AVG(DATEDIFF(DAY, booked_at, scheduled_for)) AS Average_Days
FROM [booking].[bookings]
GROUP BY area;


8) Top 10 providers by revenue with average rating

SELECT TOP 10
    P.provider_id,
    P.provider_name,
    SUM(PY.amount_pkr) AS Total_Revenue,
    AVG(R.rating) AS Average_Rating
FROM [provider].[providers] P
JOIN [booking].[bookings] B
    ON P.provider_id = B.provider_id
JOIN [finance].[payments] PY
    ON B.booking_id = PY.booking_id
LEFT JOIN [booking].[reviews] R
    ON B.booking_id = R.booking_id
GROUP BY P.provider_id, P.provider_name
ORDER BY Total_Revenue DESC;

9) Monthly revenue with month-over-month growth %

WITH MonthlyRevenue AS
(
    SELECT
        MONTH(paid_at) AS Month,
        SUM(amount_pkr) AS Monthly_Revenue
    FROM [finance].[payments]
    GROUP BY MONTH(paid_at)
)

SELECT
    Month,
    Monthly_Revenue,
    LAG(Monthly_Revenue) OVER (ORDER BY Month) AS Previous_Revenue,
    ROUND(
        (Monthly_Revenue - LAG(Monthly_Revenue) OVER (ORDER BY Month))
        * 100.0 /
        NULLIF(LAG(Monthly_Revenue) OVER (ORDER BY Month), 0), 2
    ) AS Growth_Percentage
FROM MonthlyRevenue
ORDER BY Month;

 10) Top 3 services by revenue within each area

WITH ServiceRevenue AS
(
    SELECT
        B.area,
        S.service_id,
        S.service_name,
        SUM(P.amount_pkr) AS Total_Revenue
    FROM [catalog].[services] S
    JOIN [booking].[bookings] B
        ON S.service_id = B.service_id
    JOIN [finance].[payments] P
        ON B.booking_id = P.booking_id
    GROUP BY B.area, S.service_id, S.service_name
),
RankedServices AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY area
            ORDER BY Total_Revenue DESC
        ) AS Service_Rank
    FROM ServiceRevenue
)
SELECT
    area,
    service_id,
    service_name,
    Total_Revenue,
    Service_Rank
FROM RankedServices
WHERE Service_Rank <= 3
ORDER BY area, Service_Rank;

11) Average quoted price per category

SELECT
    s.category,
    AVG(CAST(b.quoted_price_pkr AS DECIMAL(10,2)))
        AS Average_Quoted_Price
FROM catalog.services s
INNER JOIN booking.bookings b
    ON s.service_id = b.service_id
GROUP BY
    s.category
ORDER BY
    Average_Quoted_Price DESC;

12) Customers with more than 10 bookings

SELECT
    C.customer_id,
    C.full_name,
    COUNT(B.booking_id) AS Total_Bookings
FROM [customer].[customers] C
JOIN [booking].[bookings] B
    ON C.customer_id = B.customer_id
GROUP BY C.customer_id, C.full_name
HAVING COUNT(B.booking_id) > 10
ORDER BY Total_Bookings DESC;
