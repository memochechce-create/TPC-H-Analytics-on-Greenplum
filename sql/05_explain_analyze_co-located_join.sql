-- Джойн двух больших таблиц по ключу заказа
-- обе распределены по orderkey -> ожидаем co-located join
EXPLAIN ANALYZE
SELECT o.o_orderkey, SUM(l.l_extendedprice) AS total
FROM orders o
JOIN lineitem l ON o.o_orderkey = l.l_orderkey
GROUP BY o.o_orderkey;
