-- Q1: 定義延遲： 只看已送達的訂單，算出每筆的「延遲天數」（實際 − 預估）。有多少筆延遲（> 0）？占比多少？
SELECT
    COUNT(*) AS 已送達訂單總數,
    SUM(
        CASE
            WHEN DATE_DIFF (
                'day',
                order_estimated_delivery_date,
                order_delivered_customer_date
            ) > 0 THEN 1
            ELSE 0
        END
    ) AS 延遲訂單數,
    ROUND(
        SUM(
            CASE
                WHEN DATE_DIFF (
                    'day',
                    order_estimated_delivery_date,
                    order_delivered_customer_date
                ) > 0 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS 延遲訂單佔比
FROM
    orders
WHERE
    order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL;

-- Q2: 延遲 vs 評分：把訂單分成四組：準時（≤ 0）、延遲 1–3 天、4–7 天、超過 7 天，算出每組的訂單數和平均評分。
WITH
    reviews AS (
        SELECT
            order_id,
            AVG(review_score) AS score
        FROM
            order_reviews
        GROUP BY
            order_id
    ),
    labeled AS (
        SELECT
            order_id,
            CASE
                WHEN DATE_DIFF (
                    'day',
                    order_estimated_delivery_date,
                    order_delivered_customer_date
                ) <= 0 THEN '1_準時'
                WHEN DATE_DIFF (
                    'day',
                    order_estimated_delivery_date,
                    order_delivered_customer_date
                ) <= 3 THEN '2_延遲 1-3 天'
                WHEN DATE_DIFF (
                    'day',
                    order_estimated_delivery_date,
                    order_delivered_customer_date
                ) <= 7 THEN '3_延遲 4-7 天'
                ELSE '4_超過 7 天'
            END AS 組別
        FROM
            orders
        WHERE
            order_status = 'delivered'
            AND order_delivered_customer_date IS NOT NULL
    )
SELECT
    l.組別,
    COUNT(*) AS 訂單數,
    ROUND(AVG(r.score), 2) AS 平均評分
FROM
    labeled l
    LEFT JOIN reviews r ON l.order_id = r.order_id
GROUP BY
    l.組別
ORDER BY
    l.組別;

-- Q3: 延遲 vs 回購： 找出每位客戶的第一筆訂單，比較「第一筆延遲」和「第一筆準時」的客戶，各有多少比例有第二筆訂單。
WITH
    order_with_customer AS (
        SELECT
            c.customer_unique_id,
            o.order_id,
            o.order_purchase_timestamp,
            o.order_estimated_delivery_date,
            o.order_delivered_customer_date
        FROM
            orders o
            JOIN customers c ON o.customer_id = c.customer_id
        WHERE
            o.order_status = 'delivered'
            AND o.order_delivered_customer_date IS NOT NULL
    ),
    ranked AS (
        SELECT
            customer_unique_id,
            order_id,
            ROW_NUMBER() OVER (
                PARTITION BY
                    customer_unique_id
                ORDER BY
                    order_purchase_timestamp
            ) AS rn,
            CASE
                WHEN DATE_DIFF (
                    'day',
                    order_estimated_delivery_date,
                    order_delivered_customer_date
                ) > 0 THEN 1
                ELSE 0
            END AS is_late
        FROM
            order_with_customer
    ),
    customer_summary AS (
        SELECT
            customer_unique_id,
            MAX(
                CASE
                    WHEN rn = 1
                    AND is_late = 1 THEN 1
                    ELSE 0
                END
            ) AS first_late,
            CASE
                WHEN COUNT(*) >= 2 THEN 1
                ELSE 0
            END AS second_purchase
        FROM
            ranked
        GROUP BY
            customer_unique_id
    )
SELECT
    first_late,
    COUNT(*) AS total_customer_cnt,
    SUM(second_purchase) AS second_purchase_cnt,
    ROUND(SUM(second_purchase) * 100.0 / COUNT(*), 2) AS second_purchase_pct
FROM
    customer_summary
GROUP BY
    first_late
ORDER BY
    first_late;