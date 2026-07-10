-- Загрузка из внешних таблиц
-- читаем данные с gpfdist

INSERT INTO region
SELECT r_regionkey, r_name, r_comment
FROM ext_region;

INSERT INTO nation
SELECT n_nationkey, n_name, n_regionkey, n_comment
FROM ext_nation;

INSERT INTO supplier
SELECT s_suppkey, s_name, s_address, s_nationkey, s_phone, s_acctbal, s_comment
FROM ext_supplier;

INSERT INTO customer
SELECT c_custkey, c_name, c_address, c_nationkey, c_phone, c_acctbal, c_mktsegment, c_comment
FROM ext_customer;

INSERT INTO part
SELECT p_partkey, p_name, p_mfgr, p_brand, p_type, p_size, p_container, p_retailprice, p_comment
FROM ext_part;

INSERT INTO partsupp
SELECT ps_partkey, ps_suppkey, ps_availqty, ps_supplycost, ps_comment
FROM ext_partsupp;

INSERT INTO orders
SELECT o_orderkey, o_custkey, o_orderstatus, o_totalprice, o_orderdate,
       o_orderpriority, o_clerk, o_shippriority, o_comment
FROM ext_orders;

INSERT INTO lineitem
SELECT l_orderkey, l_partkey, l_suppkey, l_linenumber, l_quantity, l_extendedprice,
       l_discount, l_tax, l_returnflag, l_linestatus, l_shipdate, l_commitdate,
       l_receiptdate, l_shipinstruct, l_shipmode, l_comment
FROM ext_lineitem;