# Windows Functions - 2 - NYU

How much of an order's revenue comes from each product line? This BigQuery exercise keeps the original sales lines visible while adding order-level metrics.

For order 825408, four products generated 37.52 in revenue. The largest line contributed 15.74, or **41.95%**. The order total appears on every line, so summing that column across lines would overstate revenue.

## Run the analysis

Open [window_functions_2.sql](window_functions_2.sql) in BigQuery. Select a project containing `course17.gwz_sales_17` and run the statements in order. Section 1 creates or replaces these views in the same dataset.

| View | Business question |
| --- | --- |
| gwz_sales_17_orders_type | How many distinct products does each order contain? |
| gwz_sales_17_turnover_percent | What percentage of revenue does each line contribute? |
| gwz_sales_17_cat1 | Does the order span multiple top-level categories? |

Section 2 groups sales by order and joins the results back to each line. The comparison assumes non-null order IDs. Distinct counts ignore null values. Zero revenue totals yield a null percentage. Rounded percentages can differ slightly from 100% in aggregate.

## Validation

The two joins matched their window equivalents on a six-line local DuckDB fixture including repeated products and a zero-revenue order. The test adapted BigQuery quoting and used division by NULLIF for SAFE_DIVIDE. The source data is not included.
