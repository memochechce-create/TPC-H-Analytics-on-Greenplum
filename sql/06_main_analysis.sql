-- ============================================================
-- База: Greenplum (TPC-H, scale factor 1)
-- ROW_NUMBER, RANK, DENSE_RANK, LAG/LEAD, нарастающий итог, доля от группы, скользящее среднее, NTILE.
-- ============================================================


-- 1. ТОП-3 клиента по выручке по стране
-- самые ценные клиенты в разрезе каждой страны

WITH customer_revenue AS (
    SELECT
        n.n_name        AS country,
        c.c_custkey,
        c.c_name,
        SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
    FROM lineitem l
    JOIN orders   o ON l.l_orderkey = o.o_orderkey
    JOIN customer c ON o.o_custkey  = c.c_custkey
    JOIN nation   n ON c.c_nationkey = n.n_nationkey
    GROUP BY n.n_name, c.c_custkey, c.c_name
)
SELECT country, c_name, revenue, rn AS rank_in_country
FROM (
    SELECT
        country, c_name, revenue,
        ROW_NUMBER() OVER (PARTITION BY country ORDER BY revenue DESC) AS rn
    FROM customer_revenue
) ranked
WHERE rn <= 3
ORDER BY country, rank_in_country;


-- 2. Доля каждого клиента в общей выручке его страны
-- насколько выручка страны зависит от отдельных клиентов
WITH customer_revenue AS (
    SELECT
        n.n_name AS country,
        c.c_name,
        SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
    FROM lineitem l
    JOIN orders   o ON l.l_orderkey = o.o_orderkey
    JOIN customer c ON o.o_custkey  = c.c_custkey
    JOIN nation   n ON c.c_nationkey = n.n_nationkey
    GROUP BY n.n_name, c.c_name
)
SELECT
    country,
    c_name,
    revenue,
    SUM(revenue) OVER (PARTITION BY country) AS country_total,
    ROUND(100.0 * revenue / SUM(revenue) OVER (PARTITION BY country), 2) AS pct_of_country
FROM customer_revenue
ORDER BY country, revenue DESC;


-- 3. Помесячная выручка + сравнение с предыдущим месяцем (LAG)
-- динамика выручки, рост/падение месяц к месяцу

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.o_orderdate)::date AS month,
        SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
    FROM lineitem l
    JOIN orders o ON l.l_orderkey = o.o_orderkey
    GROUP BY DATE_TRUNC('month', o.o_orderdate)
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / LAG(revenue) OVER (ORDER BY month), 2
    ) AS growth_pct
FROM monthly
ORDER BY month;


-- 4. Нарастающий итог выручки по месяцам (running total)
-- накопленная выручка нарастающим итогом за период

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.o_orderdate)::date AS month,
        SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
    FROM lineitem l
    JOIN orders o ON l.l_orderkey = o.o_orderkey
    GROUP BY DATE_TRUNC('month', o.o_orderdate)
)
SELECT
    month,
    revenue,
    SUM(revenue) OVER (ORDER BY month
                       ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM monthly
ORDER BY month;


-- 5. Скользящее среднее выручки за 3 месяца (moving average)
-- сглаживание помесячных колебаний, тренд

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.o_orderdate)::date AS month,
        SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
    FROM lineitem l
    JOIN orders o ON l.l_orderkey = o.o_orderkey
    GROUP BY DATE_TRUNC('month', o.o_orderdate)
)
SELECT
    month,
    revenue,
    ROUND(
        AVG(revenue) OVER (ORDER BY month
                           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2
    ) AS moving_avg_3m
FROM monthly
ORDER BY month;


-- 6. Сегментация клиентов на квартили по выручке (NTILE)
-- 4 группы ценности (A/B/C/D)

WITH customer_revenue AS (
    SELECT
        c.c_custkey,
        c.c_name,
        SUM(l.l_extendedprice * (1 - l.l_discount)) AS revenue
    FROM lineitem l
    JOIN orders   o ON l.l_orderkey = o.o_orderkey
    JOIN customer c ON o.o_custkey  = c.c_custkey
    GROUP BY c.c_custkey, c.c_name
)
SELECT
    c_name,
    revenue,
    NTILE(4) OVER (ORDER BY revenue DESC) AS revenue_quartile
FROM customer_revenue
ORDER BY revenue DESC;
