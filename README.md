# Dunnhumby Retail Analytics

Sales, discount, customer concentration, and campaign analysis on the [Dunnhumby — The Complete Journey](https://www.kaggle.com/datasets/frtgnn/dunnhumby-the-complete-journey) grocery retail dataset (2 years, 2,500 households). Built using Python, SQL (SQLite), Power BI, and Excel/WPS Spreadsheets.

[dunnhumby_dashboard.jpg]

## Files in This Repo
- `dunnhumby.ipynb` — data audit, cleaning, and exploratory analysis in Python (Pandas)
- `dunnhumby_analysis.sql` — 5 SQL queries cross-checking Python metrics (joins, CTEs, window functions)
- `dunnhumby_MIS.xlsx` — Excel/WPS MIS workbook with live KPI formulas (`SUM`, `INDEX/MATCH`, `COUNTIF`) and PivotTable (Top 15 departments scope: $8,007,863.14 sales, $1,436,152.33 discount, 15.21% discount rate)
- `dunnhumby_dashboard.jpg` — Power BI dashboard preview
- `dunnhumby_dashboard.pbix` — available under **Releases (`v1.0`)** (exceeds GitHub's 25 MB web upload limit because it holds 2.58M imported rows)

*(Raw Kaggle CSVs and cleaned exports are excluded due to file size. `causal_data.csv` — 36.8M rows — was left out of the SQL/BI scope to keep local loading fast.)*

## Data Cleaning Decisions
- **`coupon`**: dropped `5,164` exact duplicate rows (`124,548` → `119,384`).
- **`product`**: stripped whitespace and replaced blank strings with `"Unknown"` (`15` in `DEPARTMENT`/`COMMODITY_DESC`/`SUB_COMMODITY_DESC`, `30,607` in `CURR_SIZE_OF_PRODUCT`) instead of dropping rows, to preserve foreign-key integrity.
- **`transaction_data`**: dropped `9,419` pure voids (`QUANTITY == 0` and all money columns `== 0`) → `2,586,313` rows. Kept `5,047` zero-quantity coupon adjustment lines so coupon discounts aren't lost. Clipped `36` floating-point `RETAIL_DISC > 0` specks to `0`.
- **Fuel handling**: `KIOSK-GAS` logs `QUANTITY` in thousandths of a gallon (e.g., `8737` = 8.737 gal). Added an `is_fuel` flag (`22,059` rows) so fuel revenue is kept without distorting grocery unit counts.

## Headline Numbers (Full Dataset)
Matched across Python, SQL, and Power BI:
- **Total Sales**: $8,057,463.08
- **Total Discount Given**: $1,448,530.72
- **Gross Sales (pre-discount)**: $9,505,993.80
- **Overall Discount Rate**: 15.24%
- **Overall Campaign Redemption Rate**: 27.40%

## Key Findings
- **Loyalty discounts dominate**: `RETAIL_DISC` drives **96.54%** ($1,398,343.37) of total discounts. Manufacturer coupons (`COUPON_DISC`: 2.94%, $42,611.54) and store matching (`COUPON_MATCH_DISC`: 0.52%, $7,575.81) make up only 3.46% combined.
- **Dollars vs. % by department**: `GROCERY` is the largest dollar drain ($846,774.57 discount on $4,093,814.14 sales, 17.14%). Perishable departments are discounted far more aggressively by rate: `SEAFOOD-PCKGD` (25.53%), `MEAT` (24.36%), and `MEAT-PCKGD` (22.67%). `KIOSK-GAS` stays low (3.07%).
- **Revenue concentration (53/20)**: Top 10% of households drive **34.29%** of sales; top 20% (500 households) drive **53.05%**.
- **Top 20% income profile**: `140` of the top `500` households (28%, $1,142,626.18) have no demographic record — kept via `LEFT JOIN` + `COALESCE`. `50-74K` (95 HH) and `35-49K` (61 HH) lead by count, while `175-199K` ($13,189.76/HH) and `250K+` ($12,575.67/HH) spend most per household.
- **Campaign performance**: `TypeA` outperforms by a wide margin — **25.31%** redemption rate (383 / 1,513 unique households), vs. `TypeB` (**13.78%**, 141 / 1,023) and `TypeC` (**9.57%**, 38 / 397). *(Combined `TypeA` rate reflects households redeeming in at least one `TypeA` campaign, higher than individual campaigns which range 9.34%–18.89%.)*

## Data Model (Power BI)
6-table Star Schema with `1 → *` single-direction relationships:
- Dimensions: `product`, `hh_demographic`, `campaign_desc`
- Facts: `transaction_data`, `campaign_table`, `coupon_redempt`
- Core DAX measures: `Total Sales`, `Total Discount`, `Gross Sales`, `Discount %`, `Households Targeted`, `Households Redeemed`, `Redemption Rate %` (all ratios computed via `DIVIDE(..., ..., 0)`).
