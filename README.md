# TPC-H Analytics on Greenplum (MPP)

Аналитический проект на **Greenplum** (MPP-СУБД на базе PostgreSQL): проектирование схемы данных с учётом распределения по сегментам, параллельная загрузка через `gpfdist`, аналитические SQL-запросы с оконными функциями, слой витрин и интерактивный дашборд в Power BI.

Проект демонстрирует работу с распределённым хранилищем данных

## Стек

- **СУБД:** Greenplum 6.27 (движок PostgreSQL 9.4), развёрнут в Docker (single-node: 1 мастер + 2 сегмента)
- **Данные:** TPC-H, scale factor 1 (~6 млн строк в таблице lineitem)
- **Загрузка:** gpfdist (параллельная загрузка через внешние таблицы)
- **Аналитика:** SQL (оконные функции, CTE, многотабличные джойны, агрегации)
- **Визуализация:** Power BI Desktop (звёздная схема, DAX-меры, интерактивные срезы)
- **Окружение:** Windows + Docker, pgAdmin

## TPC-H

TPC-H - набор данных и схема, имитирующие оптово-торговую компанию: заказы, позиции заказов, клиенты, поставщики, товары и географические справочники.

## Структура репозитория
```
├── README.md
├── sql/
│   ├── 01_connecting_to_gpfdist.sql          # внешние таблицы на gpfdist
│   ├── 02_distribute_create_tables.sql       # целевые таблицы с DISTRIBUTED BY
│   ├── 03_load_data.sql                       # параллельная загрузка INSERT ... SELECT
│   ├── 04_checking_distribution.sql           # проверка равномерности распределения по сегментам
│   ├── 05_explain_analyze_co-located_join.sql # анализ плана запроса (co-located join)
│   ├── 06_main_analysis.sql                    # аналитические запросы (оконные функции)
│   └── 07_creating_marts.sql                   # слой витрин (data marts)
├── marts/                                      # базовые витрины (источник для Power BI)
│   ├── mart_customer_revenue.csv
│   ├── mart_monthly_revenue.csv
│   ├── mart_revenue_by_country.csv
│   └── mart_supplier_revenue.csv
├── dashboards/
│   ├── analysis_outcomes/                      # выгрузки результатов аналитических запросов
│   │   ├── mart_revenue_growth.csv
│   │   ├── mart_revenue_moving_avg_3m.csv
│   │   ├── mart_revenue_quartile.csv
│   │   ├── mart_revenue_running_total.csv
│   │   ├── mart_revenue_share_per_client.csv
│   │   └── mart_top-3_by_contry.csv
│   ├── marts/                                  # копии базовых витрин для дашборда
│   └── TPC-H_overview_dashboard.pbix           # дашборд Power BI
└── images/
├── dashboard_page1.png
├── dashboard_page2.png
├── lineitem_segment_distribution.png
└── orders_segment_distribution.png
```

## Пайплайн проекта
```
Сырые .tbl файлы (dbgen)
│
▼
gpfdist (HTTP-раздача файлов)
│
▼
Внешние таблицы  ──►  Целевые таблицы (DISTRIBUTED BY)  ──►  Витрины (mart_*)
│
▼
CSV ──► Power BI
```

Порядок выполнения SQL-скриптов соответствует нумерации файлов (`01` → `07`).

## Распределение данных

В Greenplum данные физически разложены по сегментам кластера, и от выбора ключа распределения (`DISTRIBUTED BY`) напрямую зависит скорость запросов. Принципы, заложенные в схему:

- **`orders` и `lineitem`** распределены по общему ключу заказа (`o_orderkey` / `l_orderkey`). Эти таблицы постоянно джойнятся между собой, и согласованное распределение обеспечивает **co-located join**
- **`customer`, `supplier`, `part`, `partsupp`** распределены по первичным ключам
- **`nation` и `region`** - маленькие справочники, распределены как `DISTRIBUTED REPLICATED`

Равномерность распределения проверена через `gp_segment_id` (скрипт `04_checking_distribution.sql`): строки `lineitem` распределены по сегментам практически поровну, перекоса нет.

![Распределение lineitem по сегментам](images/lineitem_segment_distribution.png)
![Распределение orders по сегментам](images/orders_segment_distribution.png)

## Аналитическая часть: оконные функции

Файл `06_main_analysis.sql` основные содержит запросы. Результаты выгружены в `dashboards/analysis_outcomes/`:

| Запрос | Скиллы | Файл результата |
|--------|-------|-----------------|
| Топ-3 клиента в каждой стране | `ROW_NUMBER() OVER (PARTITION BY ...)` | `mart_top-3_by_contry.csv` |
| Доля клиента в выручке страны | `SUM() OVER (PARTITION BY ...)` | `mart_revenue_share_per_client.csv` |
| Помесячная динамика и прирост | `LAG()` | `mart_revenue_growth.csv` |
| Нарастающий итог выручки | `SUM() OVER (ORDER BY ...)` | `mart_revenue_running_total.csv` |
| Скользящее среднее за 3 месяца | `AVG() OVER (ROWS BETWEEN ...)` | `mart_revenue_moving_avg_3m.csv` |
| Сегментация клиентов на квартили | `NTILE(4)` | `mart_revenue_quartile.csv` |

## Слой витрин (data marts)


- **`mart_customer_revenue`** — выручка и число заказов по каждому клиенту (с географией)
- **`mart_monthly_revenue`** — помесячная выручка и число заказов
- **`mart_revenue_by_country`** — выручка в разрезе стран и регионов
- **`mart_supplier_revenue`** — выручка по поставщикам

Витрины спроектированы как переиспользуемые: конкретные срезы (топ-N, доли, ранги) считаются поверх них.

## Дашборд Power BI

Файл: `dashboards/TPC-H_overview_dashboard.pbix`

Модель построена по **звёздной схеме**: витрины-факты связаны с измерениями `dim_geography` (регион → страна) и `dim_date` (календарь) однонаправленными связями. Ключевые метрики вынесены в DAX-меры (общая выручка, число заказов, число клиентов, средний чек), поэтому все визуалы динамически пересчитываются под срезы.

**Страница 1 — Обзор:** KPI-карточки, динамика выручки по месяцам, выручка по регионам, срезы по региону и году.

![Дашборд, страница 1](images/dashboard_page1.png) ![Дашборд, страница 1](images/dashboard_page1.1.png)

**Страница 2 — Клиенты и поставщики:** топ клиентов, сегментация клиентов на квартили, топ поставщиков, выручка по странам.

![Дашборд, страница 2](images/dashboard_page2.png)

## Как воспроизвести

1. Поднять Greenplum в Docker:
docker run -p 5433:5432 --name gpdb -e GREENPLUM_PASSWORD=gpadmin_pass -d woblerr/greenplum:6.27.1
2. Сгенерировать данные TPC-H через dbgen (scale factor 1) и раздать их через `gpfdist`.
3. Выполнить SQL-скрипты по порядку (`01` → `07`) в pgAdmin или psql.
4. Открыть `dashboards/TPC-H_overview_dashboard.pbix` (данные подключаются из CSV-витрин).


## Примечание

Эффект от co-located join (экономия на пересылке данных между сегментами) в полной мере проявляется только на многосерверном кластере, где сегменты обмениваются данными по сети. На локальном single-node стенде (два сегмента в одном контейнере, общий диск) стоимость такой пересылки минимальна, поэтому выигрыш по времени между согласованным и несогласованным распределением на данном объёме не выражен.
