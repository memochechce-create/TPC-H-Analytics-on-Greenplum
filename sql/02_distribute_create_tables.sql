-- Целевые таблицы TPC-H
-- Справочники nation и region маленькие подгружаем их везде, чтобы делать джоины локально

CREATE TABLE region (
    r_regionkey   INTEGER NOT NULL,
    r_name        CHAR(25),
    r_comment     VARCHAR(152)
) DISTRIBUTED REPLICATED;

CREATE TABLE nation (
    n_nationkey   INTEGER NOT NULL,
    n_name        CHAR(25),
    n_regionkey   INTEGER,
    n_comment     VARCHAR(152)
) DISTRIBUTED REPLICATED;

-- supplier, customer, part распределяем по их первичным ключам

CREATE TABLE supplier (
    s_suppkey     INTEGER NOT NULL,
    s_name        CHAR(25),
    s_address     VARCHAR(40),
    s_nationkey   INTEGER,
    s_phone       CHAR(15),
    s_acctbal     DECIMAL(15,2),
    s_comment     VARCHAR(101)
) DISTRIBUTED BY (s_suppkey);

CREATE TABLE customer (
    c_custkey     INTEGER NOT NULL,
    c_name        VARCHAR(25),
    c_address     VARCHAR(40),
    c_nationkey   INTEGER,
    c_phone       CHAR(15),
    c_acctbal     DECIMAL(15,2),
    c_mktsegment  CHAR(10),
    c_comment     VARCHAR(117)
) DISTRIBUTED BY (c_custkey);

CREATE TABLE part (
    p_partkey     INTEGER NOT NULL,
    p_name        VARCHAR(55),
    p_mfgr        CHAR(25),
    p_brand       CHAR(10),
    p_type        VARCHAR(25),
    p_size        INTEGER,
    p_container   CHAR(10),
    p_retailprice DECIMAL(15,2),
    p_comment     VARCHAR(23)
) DISTRIBUTED BY (p_partkey);

-- partsupp распределяем по ps_partkey(будем джоинить по этому ключу с part)

CREATE TABLE partsupp (
    ps_partkey    INTEGER NOT NULL,
    ps_suppkey    INTEGER NOT NULL,
    ps_availqty   INTEGER,
    ps_supplycost DECIMAL(15,2),
    ps_comment    VARCHAR(199)
) DISTRIBUTED BY (ps_partkey);

-- Cамые большие таблицы, постоянно джойнятся между собой по ключу заказа
-- Распределяем ОБЕ по orderkey

CREATE TABLE orders (
    o_orderkey       BIGINT NOT NULL,
    o_custkey        INTEGER,
    o_orderstatus    CHAR(1),
    o_totalprice     DECIMAL(15,2),
    o_orderdate      DATE,
    o_orderpriority  CHAR(15),
    o_clerk          CHAR(15),
    o_shippriority   INTEGER,
    o_comment        VARCHAR(79)
) DISTRIBUTED BY (o_orderkey);

CREATE TABLE lineitem (
    l_orderkey       BIGINT NOT NULL,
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
    l_comment        VARCHAR(44)
) DISTRIBUTED BY (l_orderkey);