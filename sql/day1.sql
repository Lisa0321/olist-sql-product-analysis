-- Q1：訂單總數有幾筆？
SELECT COUNT(*) FROM orders AS total_orders;

-- Q2：各種訂單狀態各有幾筆？
select order_status, count(*) as order_count from orders
group by order_status
order by order_count desc;

-- Q3：最早和最晚的下單日期是哪天？
--算法一：
-- 最早下單的一筆
select order_purchase_timestamp from orders
order by order_purchase_timestamp ASC
limit 1;

-- 最晚下單的一筆
select order_purchase_timestamp from orders
order by order_purchase_timestamp DESC
limit 1;

--算法二
select min(order_purchase_timestamp) as earliest,
max(order_purchase_timestamp) as latest
from orders;

-- Q4：價格最高的 10 個商品明細是哪些？
select * from order_items
order by price desc
limit 10;