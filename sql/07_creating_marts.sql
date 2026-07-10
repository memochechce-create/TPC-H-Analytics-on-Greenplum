-- ============================================================
-- Слой витрин на TPC-H
-- Каждая витрина материализует результат аналитического запроса
-- в отдельную таблицу для последующей визуализации в Power BI
-- ============================================================


DROP TABLE IF EXISTS mart_customer_revenue;
DROP TABLE IF EXISTS mart_monthly_revenue;
DROP TABLE IF EXISTS mart_revenue_by_country;
DROP TABLE IF EXISTS mart_supplier_revenue;


-- ------------------------------------------------------------
-- 1: выручка по клиентам
-- Grain: один клиент = одна строка.
-- Используется для: топ-N клиентов, сегментации (NTILE), доли в стране.
-- ------------------------------------------------------------
CREATE TABLE mart_customer_revenue AS
SELECT
    c.c_custkey,
    c.c_name,
    n.n_name AS country,
    r.r_name AS region,
    COUNT(DISTINCT o.o_orderkey)                        AS orders_count,
    SUM(l.l_extendedprice * (1 - l.l_discount))         AS revenue
FROM lineitem l
JOIN orders   o ON l.l_orderkey  = o.o_orderkey
JOIN customer c ON o.o_custkey   = c.c_custkey
JOIN nation   n ON c.c_nationkey = n.n_nationkey
JOIN region   r ON n.n_regionkey = r.r_regionkey
GROUP BY c.c_custkey, c.c_name, n.n_name, r.r_name
DISTRIBUTED BY (c_custkey);


-- ------------------------------------------------------------
-- 2: помесячная выручка
-- Зерно: один месяц = одна строка.
-- Используется для: динамики, прироста (LAG), нарастающего итога,
-- скользящего среднего
-- ------------------------------------------------------------
CREATE TABLE mart_monthly_revenue AS
SELECT
    DATE_TRUNC('month', o.o_orderdate)::date            AS month,
    COUNT(DISTINCT o.o_orderkey)                        AS orders_count,
    SUM(l.l_extendedprice * (1 - l.l_discount))         AS revenue
FROM lineitem l
JOIN orders o ON l.l_orderkey = o.o_orderkey
GROUP BY DATE_TRUNC('month', o.o_orderdate)
DISTRIBUTED BY (month);


-- ------------------------------------------------------------
-- 3: выручка по странам и регионам
-- Зерно: одна страна = одна строка.
-- Используется для: гео-разреза выручки, карт и столбчатых диаграмм.
-- ------------------------------------------------------------
CREATE TABLE mart_revenue_by_country AS
SELECT
    r.r_name AS region,
    n.n_name AS country,
    COUNT(DISTINCT c.c_custkey)                         AS customers_count,
    COUNT(DISTINCT o.o_orderkey)                        AS orders_count,
    SUM(l.l_extendedprice * (1 - l.l_discount))         AS revenue
FROM lineitem l
JOIN orders   o ON l.l_orderkey  = o.o_orderkey
JOIN customer c ON o.o_custkey   = c.c_custkey
JOIN nation   n ON c.c_nationkey = n.n_nationkey
JOIN region   r ON n.n_regionkey = r.r_regionkey
GROUP BY r.r_name, n.n_name
DISTRIBUTED BY (country);


-- ------------------------------------------------------------
-- 4: выручка по поставщикам
-- Зерно: один поставщик = одна строка.
-- Используется для: топ поставщиков, ранжирования.
-- ------------------------------------------------------------
CREATE TABLE mart_supplier_revenue AS
SELECT
    s.s_suppkey,
    s.s_name,
    n.n_name AS country,
    SUM(l.l_extendedprice * (1 - l.l_discount))         AS revenue
FROM lineitem l
JOIN supplier s ON l.l_suppkey   = s.s_suppkey
JOIN nation   n ON s.s_nationkey = n.n_nationkey
GROUP BY s.s_suppkey, s.s_name, n.n_name
DISTRIBUTED BY (s_suppkey);


SELECT 'mart_customer_revenue'   AS mart, COUNT(*) FROM mart_customer_revenue
UNION ALL SELECT 'mart_monthly_revenue',    COUNT(*) FROM mart_monthly_revenue
UNION ALL SELECT 'mart_revenue_by_country', COUNT(*) FROM mart_revenue_by_country
UNION ALL SELECT 'mart_supplier_revenue',   COUNT(*) FROM mart_supplier_revenue;