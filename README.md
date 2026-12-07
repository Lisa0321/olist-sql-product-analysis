# Olist SQL Product Analysis

## Disclaimer
This is a self-directed side project for practice. The dataset is the Olist Brazilian E-Commerce dataset from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

## Project Goal
Using the Olist dataset, this project practices analyzing the order status funnel, as well as framing a hypothesis and validating the results. The hypothesis tested is: "Do delivery delays affect review scores and repeat purchases?"

## Dataset
The Olist dataset contains 9 tables, including customers, orders, order items, and more. The raw data is not included in this repository. Please download it from Kaggle.

## Tools
1. dbdiagram: drawing the ERD
2. DuckDB: importing the dataset and running queries
3. VS Code: organizing and exporting SQL files

## Analysis Approach
1. Day 1: Practiced COUNT(*), GROUP BY, and ORDER BY, e.g. total number of orders, number of orders by status, and the earliest and latest order dates.
2. Day 2: Calculated metrics such as monthly orders, GMV, AOV, and orders by region.
3. Day 3: Used CTEs with ROW_NUMBER() and LAG() to find the number of repeat customers, the average repurchase interval, and the median repurchase interval.
4. Day 4: Analyzed the order status funnel, identified the step with the largest drop-off between statuses, and checked the number of data anomalies.
5. Day 5: Analyzed order status, review scores, and repeat purchases to test the relationship between delivery delays and both review scores and repeat purchases.

## Key Findings
1. Orders delivered more than 7 days late make up only a small share of orders and are not the main driver of repeat purchases. A short-term strategy, such as offering compensation for late orders, could be considered. However, the overall repurchase rate affects long-term profit, so the main causes of the low repurchase rate should be studied and validated separately.
2. Memo: [Insight Memo](memo/insight_memo.md)

## Repository Structure
- images: ERD of the Olist dataset
- memo: write-up of the hypothesis and validation results
- results: SQL query results for the order status funnel
- sql: daily SQL practice queries

---

# Olist SQL 產品分析（中文版）

## 聲明
此為自主練習的 side project，資料集來源為 [Kaggle Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)。

## 專案目的
從 Olist 資料集練習，分析訂單狀態漏斗，以及練習說明假設題目與驗證結果。驗證題目設定為：「配送延遲是否影響評分以及回購？」

## 分析資料集
Olist 資料集共 9 張表，包含會員、訂單、訂單明細等。原始資料集未上傳至 GitHub，請從 Kaggle 下載。

## 使用工具
1. DBdiagram：繪製 ERD
2. DuckDB：匯入資料集與執行語法
3. VS Code：彙整與匯出 SQL 檔案

## 分析方法
1. Day 1：練習 COUNT(*)、GROUP BY、ORDER BY 語法，例如找出總訂單筆數、訂單各狀態對應訂單數量、最早與最晚下單日期。
2. Day 2：練習找出每月訂單數、GMV、AOV、各地區訂單數等等指標。
3. Day 3：使用 CTE 練習 ROW_NUMBER()、LAG() 語法，找出總回購人數、平均回購間隔、回購間隔中位數。
4. Day 4：分析訂單狀態漏斗，並且找出狀態間轉換率最大的流失點，以及檢查資料異常筆數。
5. Day 5：透過分析狀態、評分、回購，驗證延遲狀態與評分、回購的關聯性。

## 主要發現
1. 延遲配送超過 7 天訂單佔比不大，並非影響回購主因，可針對延遲配送的訂單，擬訂提供補償等短期策略。但整體回購率將影響長期利潤，建議另行研究與驗證低回購率的主因。
2. Memo 連結：[Insight Memo](memo/insight_memo.md)

## 檔案結構
- images：Olist 資料集 ERD
- memo：假設題目與驗證結果說明文件
- results：訂單狀態漏斗 SQL 執行結果
- sql：每日練習的 SQL 執行語法
