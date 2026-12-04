-- Q3. Which countries matter, and are they growing? (CSET, constant 2021 US$)
-- Single years are noisy (one mega-deal can double a country's total),
-- so we compare 3-year averages: 2017-2019 (before COVID) vs 2023-2025 (latest).
-- Techniques: CTE, conditional aggregation, window function (RANK).

WITH periods AS (
    SELECT
        country,
        AVG(CASE WHEN year BETWEEN 2017 AND 2019 THEN investment_usd END) AS avg_2017_19,
        AVG(CASE WHEN year BETWEEN 2023 AND 2025 THEN investment_usd END) AS avg_2023_25
    FROM cset_investment
    WHERE is_region = 0
    GROUP BY country
)
SELECT
    RANK() OVER (ORDER BY avg_2023_25 DESC)              AS rank_2023_25,
    country,
    ROUND(avg_2017_19 / 1e9, 2)                           AS avg_2017_19_bn,
    ROUND(avg_2023_25 / 1e9, 2)                           AS avg_2023_25_bn,
    -- growth multiple between the two periods (6 years apart)
    ROUND(avg_2023_25 / avg_2017_19, 1)                   AS growth_multiple,
    -- equivalent compound annual growth rate over 6 years
    ROUND(100.0 * (POWER(avg_2023_25 / avg_2017_19, 1.0 / 6) - 1), 0) AS cagr_pct
FROM periods
WHERE avg_2023_25 IS NOT NULL
  AND avg_2017_19 > 1e8   -- need a meaningful starting base (else growth explodes, e.g. Malta)
ORDER BY avg_2023_25 DESC
LIMIT 15;
