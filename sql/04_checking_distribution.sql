SELECT 'region'   AS table_name, COUNT(*) FROM region
UNION ALL SELECT 'nation',       COUNT(*) FROM nation
UNION ALL SELECT 'supplier',     COUNT(*) FROM supplier
UNION ALL SELECT 'customer',     COUNT(*) FROM customer
UNION ALL SELECT 'part',         COUNT(*) FROM part
UNION ALL SELECT 'partsupp',     COUNT(*) FROM partsupp
UNION ALL SELECT 'orders',       COUNT(*) FROM orders
UNION ALL SELECT 'lineitem',     COUNT(*) FROM lineitem;

SELECT gp_segment_id, COUNT(*) AS rows_on_segment
FROM lineitem
GROUP BY gp_segment_id
ORDER BY gp_segment_id;

SELECT gp_segment_id, COUNT(*) AS rows_on_segment
FROM orders
GROUP BY gp_segment_id
ORDER BY gp_segment_id;