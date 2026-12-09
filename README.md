# Medallion dbt pipeline c75f7

This dbt project generates 5,000 synthetic raw orders and builds a small medallion pipeline in `main.caj_c75f7`:

- Bronze: `bronze_orders_c75f7`
- Silver: `silver_orders_c75f7`
- Gold: `gold_daily_revenue_c75f7`

The bronze model produces randomized order attributes and a handful of invalid or duplicate records. The silver model applies types, quality filters, deduplication, and derived columns. The gold model aggregates daily revenue and order metrics.

## Local dbt

The profile reads `DBT_HOST` and `DBT_ACCESS_TOKEN` from the environment and uses serverless SQL warehouse `dd43ee29fedd958d`.

```bash
uv venv
uv pip install -r requirements-dev.txt
DBT_HOST="$DATABRICKS_HOST" DBT_ACCESS_TOKEN="$DATABRICKS_TOKEN" \
  .venv/bin/dbt run --profiles-dir dbt_profiles
DBT_HOST="$DATABRICKS_HOST" DBT_ACCESS_TOKEN="$DATABRICKS_TOKEN" \
  .venv/bin/dbt test --profiles-dir dbt_profiles
```

## Deployment

The bundle creates `medallion-dbt-c75f7`, a daily 07:00 UTC Databricks Job using a Git-sourced dbt task and the shared serverless SQL warehouse.

The source is published on the isolated `c75f7-medallion-dbt` branch of `https://github.com/TanishqDatabricks/devhub`.

```bash
databricks bundle validate --strict -t prod --profile DEFAULT
databricks bundle deploy -t prod --profile DEFAULT
databricks bundle run medallion_c75f7_job -t prod --profile DEFAULT
```

Inspect the gold output with:

```sql
select *
from main.caj_c75f7.gold_daily_revenue_c75f7
order by order_date desc;
```
