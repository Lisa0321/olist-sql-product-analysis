-- Q1: 列出每種 order_status 的訂單數和占比（%），由多到少排序
SELECT
    order_status,
    COUNT(order_id) AS order_cnt,
    ROUND(
        COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER (),
        2
    ) AS order_pct
FROM
    orders
GROUP BY
    order_status
ORDER BY
    order_cnt DESC;

-- Q2: 計算每個階段的訂單數
WITH
    reviewed_orders AS (
        SELECT DISTINCT
            order_id
        FROM
            order_reviews
    )
SELECT
    COUNT(o.order_id) AS ordered,
    COUNT(o.order_approved_at) AS approved,
    COUNT(o.order_delivered_carrier_date) AS shipped,
    COUNT(o.order_delivered_customer_date) AS delivered,
    COUNT(r.order_id) AS reviewed
FROM
    orders o
    LEFT JOIN reviewed_orders r ON o.order_id = r.order_id;

-- Q3: 計算階段間的轉換率，找出最大流失點
WITH
    reviewed_orders AS (
        SELECT DISTINCT
            order_id
        FROM
            order_reviews
    ),
    funnel AS (
        SELECT
            COUNT(o.order_id) AS ordered,
            COUNT(o.order_approved_at) AS approved,
            COUNT(o.order_delivered_carrier_date) AS shipped,
            COUNT(o.order_delivered_customer_date) AS delivered,
            COUNT(r.order_id) AS reviewed
        FROM
            orders o
            LEFT JOIN reviewed_orders r ON o.order_id = r.order_id
    ),
    stages AS (
        SELECT
            '1' AS stage_order,
            'ordered' AS stage,
            ordered AS orders
        FROM
            funnel
        UNION ALL
        SELECT
            '2',
            'approved',
            approved
        FROM
            funnel
        UNION ALL
        SELECT
            '3',
            'shipped',
            shipped
        FROM
            funnel
        UNION ALL
        SELECT
            '4',
            'delivered',
            delivered
        FROM
            funnel
        UNION ALL
        SELECT
            '5',
            'reviewed',
            reviewed
        FROM
            funnel
    )
SELECT
    stage_order,
    stage,
    orders,
    ROUND(
        orders * 100.0 / LAG (orders) OVER (
            ORDER BY
                stage_order
        ),
        2
    ) AS step_conversion,
    ROUND(
        orders * 100.0 / FIRST_VALUE (orders) OVER (
            ORDER BY
                stage_order
        ),
        2
    ) AS overall_conversion
FROM
    stages
ORDER BY
    stage_order;

-- Q4: 查看被取消和不可用訂單的占比
SELECT
    order_status,
    COUNT(*) AS order_cnt,
    COUNT(order_approved_at) AS approved,
    COUNT(order_delivered_carrier_date) AS shipped,
    COUNT(order_delivered_customer_date) AS delivered
FROM
    orders
WHERE
    order_status IN ('canceled', 'unavailable')
GROUP BY
    order_status;

-- Q5: 資料品質檢查： 有沒有「跳階段」的訂單，例如有送達日期，卻沒有交給物流的日期？各有幾筆？
SELECT
    SUM(
        CASE
            WHEN order_delivered_customer_date IS NOT NULL
            AND order_delivered_carrier_date IS NULL THEN 1
            ELSE 0
        END
    ) AS no_shipped_date,
    SUM(
        CASE
            WHEN order_delivered_carrier_date IS NOT NULL
            AND order_approved_at IS NULL THEN 1
            ELSE 0
        END
    ) AS no_approval,
    SUM(
        CASE
            WHEN order_delivered_customer_date < order_delivered_carrier_date THEN 1
            ELSE 0
        END
    ) AS delivered_error,
    SUM(
        CASE
            WHEN order_status = 'delivered'
            AND order_delivered_customer_date IS NULL THEN 1
            ELSE 0
        END
    ) AS no_delivered_date
FROM
    orders;

-- == 最終結果檢查表 ==
-- 結論：最大流失率在核准 -> 出貨，有 1,623 筆
-- 下單總數量 = 99,441 張（同 Q1)
-- 備注：評價資料量 > 送達資料量，因為沒送達的訂單也能評價；資料異常筆數 46 筆（約0.05%），不影響結論
WITH reviewed_orders AS(
  SELECT DISTINCT order_id FROM order_reviews
  ),
funnel AS(
  SELECT COUNT(o.order_id) AS ordered,
COUNT(o.order_approved_at) AS approved,
COUNT(o.order_delivered_carrier_date) AS shipped,
COUNT(o.order_delivered_customer_date) AS delivered,
COUNT(CASE WHEN o.order_delivered_customer_date IS NOT NULL AND r.order_id IS NOT NULL THEN 1 END) AS reviewed
FROM orders o
LEFT JOIN reviewed_orders r ON o.order_id = r.order_id
),
stages AS(
  SELECT 1 AS stage_order, 'ordered' AS stage, ordered AS orders FROM funnel
  UNION ALL SELECT 2, 'approved', approved FROM funnel
  UNION ALL SELECT 3, 'shipped', shipped FROM funnel
  UNION ALL SELECT 4, 'delivered', delivered FROM funnel
  UNION ALL SELECT 5, 'reviewed', reviewed FROM funnel
 )
SELECT
  stage_order AS 階段序,
  stage AS 階段,
  orders AS 訂單數,
  LAG(orders)OVER (ORDER BY stage_order) - orders AS 流失訂單數,
  ROUND(orders * 100.0 / LAG(orders) OVER(ORDER BY stage_order),2) AS 步驟轉換率_pct,
  ROUND(orders * 100.0 / FIRST_VALUE(orders) OVER (ORDER BY stage_order), 2) AS 整體轉換率_pct
FROM stages
ORDER BY stage_order; 