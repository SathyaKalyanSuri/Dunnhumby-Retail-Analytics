-- Query 1
Select DEPARTMENT,
sum(sales_value) as total_sales_value,
sum(total_discount) as total_discount,
sum(gross_sales) as gross_sales,
ROUND(SUM(total_discount) * 100.0 / NULLIF(SUM(gross_sales), 0), 2) as discount_pct
from transaction_data t left join product as p on t.PRODUCT_ID = p.PRODUCT_ID
group by DEPARTMENT
order by gross_sales desc
limit 15

-- Query 2
select 
round(-sum(RETAIL_DISC) * 100.0 / nullif(sum(total_discount), 0), 2) as Reatail_disc_perct,
round(-sum(COUPON_DISC) * 100.0 / nullif(sum(total_discount), 0), 2) as Coupon_disc_perct,
round(-sum(COUPON_MATCH_DISC) * 100.0 / nullif(sum(total_discount), 0), 2) as Couponmatch_disc_perct
from transaction_data

-- Query 3
WITH cte_a AS (
    SELECT
        DESCRIPTION,
        COUNT(DISTINCT household_key) AS households_targeted
    FROM campaign_table
    GROUP BY DESCRIPTION
),
cte_b AS (
    SELECT
        d.DESCRIPTION,
        COUNT(DISTINCT f.household_key) AS households_redeemed
    FROM coupon_redempt AS f
    INNER JOIN campaign_desc AS d
        ON f.CAMPAIGN = d.CAMPAIGN
    GROUP BY d.DESCRIPTION
)
SELECT
    a.DESCRIPTION,
    a.households_targeted,
    COALESCE(b.households_redeemed, 0) AS households_redeemed,
    ROUND(COALESCE(b.households_redeemed, 0) * 100.0 / NULLIF(a.households_targeted, 0), 2) AS redemption_rate_pct
FROM cte_a AS a
LEFT JOIN cte_b AS b
    ON a.DESCRIPTION = b.DESCRIPTION
ORDER BY redemption_rate_pct DESC;

-- Query 4
WITH cte_1 AS (
    SELECT
        household_key,
        SUM(SALES_VALUE) AS total_metric
    FROM transaction_data
    GROUP BY household_key
),
cte_2 AS (
    SELECT
        household_key,
        total_metric,
        NTILE(10) OVER (ORDER BY total_metric DESC) AS bucket
    FROM cte_1
)
SELECT
    ROUND(SUM(CASE WHEN bucket = 1 THEN total_metric ELSE 0 END) * 100.0 / SUM(total_metric), 2) AS top_10_pct_share,
    ROUND(SUM(CASE WHEN bucket <= 2 THEN total_metric ELSE 0 END) * 100.0 / SUM(total_metric), 2) AS top_20_pct_share
FROM cte_2;

-- Query 5
WITH hh_sales AS (
    SELECT
        household_key,
        SUM(SALES_VALUE) AS total_sales
    FROM transaction_data
    GROUP BY household_key
),
hh_ranked AS (
    SELECT
        household_key,
        total_sales,
        NTILE(10) OVER (ORDER BY total_sales DESC) AS bucket
    FROM hh_sales
)
SELECT
    COALESCE(d.INCOME_DESC, 'No Demo Data') AS income_group,
    COUNT(*) AS household_count,
    ROUND(SUM(r.total_sales), 2) AS total_sales,
    ROUND(SUM(r.total_sales) / COUNT(*), 2) AS avg_sales_per_hh
FROM hh_ranked AS r
LEFT JOIN hh_demographic AS d
    ON r.household_key = d.household_key
WHERE r.bucket <= 2
GROUP BY income_group
ORDER BY household_count DESC;

