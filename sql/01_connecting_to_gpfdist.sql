-- Внешние таблицы TPC-H, читающие .tbl файлы через gpfdist.
-- Разделитель '|'

CREATE EXTERNAL TABLE ext_region (
    r_regionkey   INTEGER,
    r_name        CHAR(25),
    r_comment     VARCHAR(152),
    r_dummy       TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/region.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');

CREATE EXTERNAL TABLE ext_nation (
    n_nationkey   INTEGER,
    n_name        CHAR(25),
    n_regionkey   INTEGER,
    n_comment     VARCHAR(152),
    n_dummy       TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/nation.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');

CREATE EXTERNAL TABLE ext_supplier (
    s_suppkey     INTEGER,
    s_name        CHAR(25),
    s_address     VARCHAR(40),
    s_nationkey   INTEGER,
    s_phone       CHAR(15),
    s_acctbal     DECIMAL(15,2),
    s_comment     VARCHAR(101),
    s_dummy       TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/supplier.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');

CREATE EXTERNAL TABLE ext_customer (
    c_custkey     INTEGER,
    c_name        VARCHAR(25),
    c_address     VARCHAR(40),
    c_nationkey   INTEGER,
    c_phone       CHAR(15),
    c_acctbal     DECIMAL(15,2),
    c_mktsegment  CHAR(10),
    c_comment     VARCHAR(117),
    c_dummy       TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/customer.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');

CREATE EXTERNAL TABLE ext_part (
    p_partkey     INTEGER,
    p_name        VARCHAR(55),
    p_mfgr        CHAR(25),
    p_brand       CHAR(10),
    p_type        VARCHAR(25),
    p_size        INTEGER,
    p_container   CHAR(10),
    p_retailprice DECIMAL(15,2),
    p_comment     VARCHAR(23),
    p_dummy       TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/part.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');

CREATE EXTERNAL TABLE ext_partsupp (
    ps_partkey    INTEGER,
    ps_suppkey    INTEGER,
    ps_availqty   INTEGER,
    ps_supplycost DECIMAL(15,2),
    ps_comment    VARCHAR(199),
    ps_dummy      TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/partsupp.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');

CREATE EXTERNAL TABLE ext_orders (
    o_orderkey       BIGINT,
    o_custkey        INTEGER,
    o_orderstatus    CHAR(1),
    o_totalprice     DECIMAL(15,2),
    o_orderdate      DATE,
    o_orderpriority  CHAR(15),
    o_clerk          CHAR(15),
    o_shippriority   INTEGER,
    o_comment        VARCHAR(79),
    o_dummy          TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/orders.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');

CREATE EXTERNAL TABLE ext_lineitem (
    l_orderkey       BIGINT,
    l_partkey        INTEGER,
    l_suppkey        INTEGER,
    l_linenumber     INTEGER,
    l_quantity       DECIMAL(15,2),
    l_extendedprice  DECIMAL(15,2),
    l_discount       DECIMAL(15,2),
    l_tax            DECIMAL(15,2),
    l_returnflag     CHAR(1),
    l_linestatus     CHAR(1),
    l_shipdate       DATE,
    l_commitdate     DATE,
    l_receiptdate    DATE,
    l_shipinstruct   CHAR(25),
    l_shipmode       CHAR(10),
    l_comment        VARCHAR(44),
    l_dummy          TEXT
) LOCATION ('gpfdist://172.17.0.2:8081/lineitem.tbl')
FORMAT 'TEXT' (DELIMITER '|' NULL '');