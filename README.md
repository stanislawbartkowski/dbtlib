# dbtlib

A reusable dbt **package** for a small e-commerce business domain: customers, orders/line items, products, and
stock movements, laid out in the standard source → staging → intermediate → marts pattern. Built for DuckDB
using the [dbt-fusion](https://github.com/dbt-labs/dbt-fusion) CLI.

This project ships no raw data of its own — it's a library of staging/intermediate/mart models meant to be
installed into another dbt project and pointed at that project's own raw tables.

## Project structure

```
models/
  staging/
    _sources.yml                # source declarations, configurable via vars (see below)
    _staging.yml                 # docs + tests for staging models
    stg_customers.sql             # rename, cast, dedupe (latest load per customer_id)
    stg_orders.sql
    stg_order_items.sql
    stg_products.sql
    stg_stock_moves.sql
  intermediate/
    int_order_items.sql          # order lines joined to products, priced (line_amount, line_margin)
    int_stock_ledger.sql          # stock moves turned into a running balance per product
  marts/
    _marts.yml                   # docs + tests for marts
    dim_customers.sql             # one row per customer, with order history + lifetime value
    fct_orders.sql                 # one row per order, with line items rolled up
    fct_inventory.sql               # daily stock-on-hand snapshot per product (date spine + ASOF JOIN)

tests/
  assert_fct_inventory_non_negative_stock.sql   # singular test: stock never goes negative

dbt_project.yml     # package config: staging=view, intermediate=view, marts=table; each layer in its own schema
profiles.yml         # local DuckDB profile, used only when developing/testing this package standalone
requirements.txt      # notes on installing the dbt-fusion CLI (not a pip package)
```

## Installing this package

From another dbt project, add to that project's `packages.yml`:

```yaml
packages:
  - local: ../dbtlib   # or: git: <repo-url>, revision: <tag>
```

then run `dbt deps`. The models will build inside the installing project, using its `profiles.yml` connection —
this package has no opinion on where the *output* tables live.

## Pointing it at your raw tables

`models/staging/_sources.yml` declares three sources — `dbtlib_crm`, `dbtlib_ecommerce`, `dbtlib_inventory` —
whose `database`/`schema` are set from `vars`, defaulting to `raw` in the target database. Each table's
`identifier` is also a var, in case your raw table is named differently. Set these in the installing project's
`dbt_project.yml` (or `--vars` on the CLI) to point at wherever your raw customer/order/product/stock data
actually lives:

| Var | Default | Table |
|---|---|---|
| `dbtlib_crm_database` / `dbtlib_crm_schema` | target database / `raw` | — |
| `dbtlib_raw_customers_identifier` | `raw_customers` | customer records |
| `dbtlib_ecommerce_database` / `dbtlib_ecommerce_schema` | target database / `raw` | — |
| `dbtlib_raw_orders_identifier` | `raw_orders` | orders |
| `dbtlib_raw_order_items_identifier` | `raw_order_items` | order line items |
| `dbtlib_inventory_database` / `dbtlib_inventory_schema` | target database / `raw` | — |
| `dbtlib_raw_products_identifier` | `raw_products` | product catalog |
| `dbtlib_raw_stock_moves_identifier` | `raw_stock_moves` | stock movement events |

The expected column shape for each raw table is documented inline in `_sources.yml`.

## Developing/testing this package standalone

Run all commands from the project root. There's no seed data, so point the source vars at raw tables that
already exist in `dbtlib.duckdb` (from prior local testing, or created by hand):

```bash
dbt debug --profiles-dir . --project-dir .   # check the connection
dbt build --profiles-dir . --project-dir . --vars '{dbtlib_crm_schema: main_raw, dbtlib_ecommerce_schema: main_raw, dbtlib_inventory_schema: main_raw}'
```

## Prerequisites

`dbt` here is the [dbt-fusion](https://github.com/dbt-labs/dbt-fusion) binary, not the `dbt-core`/`dbt-duckdb` pip
packages. See [requirements.txt](requirements.txt) for install/update instructions.
