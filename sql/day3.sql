-- Q1: 有幾位顧客下過 2 筆以上訂單？
WITH
    customer_order AS (
        SELECT
            customer_unique_id,
            COUNT(order_id) AS order_cnt
        FROM
            customers c
            JOIN orders o ON c.customer_id = o.customer_id
        GROUP BY
            c.customer_unique_id
    )
SELECT
    COUNT(*) AS repeat_customers
FROM
    customer_order
WHERE
    order_cnt >= 2;

-- Q2: 用 CTE，同時算出 order_seq（ROW_NUMBER）和 prev_purchase（LAG）。只留 order_seq = 2 的列，這一列的 prev_purchase 就是第一筆的時間，並且算出間隔天數
WITH
    customer_order AS (
        SELECT
            c.customer_unique_id,
            o.order_id,
            o.order_purchase_timestamp,
            ROW_NUMBER() OVER (
                PARTITION BY
                    c.customer_unique_id
                ORDER BY
                    o.order_purchase_timestamp
            ) AS order_seq,
            LAG (o.order_purchase_timestamp) OVER (
                PARTITION BY
                    c.customer_unique_id
                ORDER BY
                    o.order_purchase_timestamp
            ) AS prev_purchase
        FROM
            orders o
            JOIN customers c ON c.customer_id = o.customer_id
    )
SELECT
    customer_unique_id,
    prev_purchase,
    DATE_DIFF ('day', prev_purchase, order_purchase_timestamp) AS days_between
FROM
    customer_order
WHERE
    order_seq = 2;

-- Q3: 算出間隔天數的平均值和中位數
WITH
    customer_order AS (
        SELECT
            c.customer_unique_id,
            o.order_id,
            o.order_purchase_timestamp,
            ROW_NUMBER() OVER (
                PARTITION BY
                    c.customer_unique_id
                ORDER BY
                    o.order_purchase_timestamp
            ) AS order_seq,
            LAG (o.order_purchase_timestamp) OVER (
                PARTITION BY
                    c.customer_unique_id
                ORDER BY
                    o.order_purchase_timestamp
            ) AS prev_purchase
        FROM
            orders o
            JOIN customers c ON c.customer_id = o.customer_id
    )
SELECT
    ROUND(
        AVG(
            DATE_DIFF ('day', prev_purchase, order_purchase_timestamp)
        ),
        1
    ) AS avg_days,
    MEDIAN (
        DATE_DIFF ('day', prev_purchase, order_purchase_timestamp)
    ) AS median_days
FROM
    customer_order
WHERE
    order_seq = 2
    AND DATE_DIFF ('day', prev_purchase, order_purchase_timestamp) > 0;

-- Q3-1: 排除同一天下單的會員資料
WITH
    customer_order AS (
        SELECT
            c.customer_unique_id,
            o.order_id,
            o.order_purchase_timestamp,
            ROW_NUMBER() OVER (
                PARTITION BY
                    c.customer_unique_id
                ORDER BY
                    o.order_purchase_timestamp
            ) AS order_seq,
            LAG (o.order_purchase_timestamp) OVER (
                PARTITION BY
                    c.customer_unique_id
                ORDER BY
                    o.order_purchase_timestamp
            ) AS prev_purchase
        FROM
            orders o
            JOIN customers c ON c.customer_id = o.customer_id
    )
SELECT
    COUNT(*)
FROM
    customer_order
WHERE
    order_seq = 2
    AND DATE_DIFF ('day', prev_purchase, order_purchase_timestamp) = 0;