-- Q1: 每個月各有幾筆訂單？
SELECT
    DATE_TRUNC ('month', order_purchase_timestamp) AS order_month,
    COUNT(*) AS order_cnt
FROM
    orders
GROUP BY
    order_month
ORDER BY
    order_month;

-- Q2: 每個月的營收是多少？ 這邊算的是下單金額（GMV）
SELECT
    DATE_TRUNC ('month', order_purchase_timestamp) AS order_month,
    COUNT(DISTINCT o.order_id) AS order_cnt,
    ROUND(SUM(i.price), 2) AS order_revenue
FROM
    orders o
    JOIN order_items i ON o.order_id = i.order_id
WHERE
    o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY
    order_month
ORDER BY
    order_month;

-- Q3: 平均每筆訂單花多少錢？
SELECT
    ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS order_avg,
    ROUND(SUM(i.price), 2) AS order_revenue,
    COUNT(DISTINCT o.order_id) AS order_cnt
FROM
    orders o
    JOIN order_items i ON o.order_id = i.order_id
WHERE
    o.order_status NOT IN ('canceled', 'unavailable');

-- Q4: 哪些州的訂單最多？列出前 10 名。
SELECT
    customer_state,
    COUNT(DISTINCT o.order_id) AS order_cnt
FROM
    customers c
    JOIN orders o ON o.customer_id = c.customer_id
GROUP BY
    customer_state
ORDER BY
    order_cnt DESC
LIMIT
    10;

-- Q5: 1～5 分各有幾則評論？各占多少百分比？
SELECT
    review_score,
    COUNT(*) AS review_cnt,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS review_pct
FROM
    order_reviews
GROUP BY
    review_score
ORDER BY
    review_score;

-- Q6: 各種付款方式的付款金額各占多少？ 
SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS total_value,
    ROUND(
        SUM(payment_value) * 100.0 / SUM(SUM(payment_value)) OVER (),
        2
    ) AS payment_pct
FROM
    order_payments
GROUP BY
    payment_type
ORDER BY
    payment_pct DESC;