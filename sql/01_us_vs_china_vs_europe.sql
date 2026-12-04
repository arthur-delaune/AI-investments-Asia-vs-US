-- Q1. How far ahead is the US? (Stanford AI Index, constant 2021 US$)
-- One row per year, one column per region, plus the US multiple vs China.
-- Technique: conditional aggregation (pivot rows into columns).
-- Note: amounts are stored as integers, so we multiply by 1.0 before dividing
-- (otherwise SQLite does integer division: 23.8 would become 23).

SELECT
    year,
    ROUND(SUM(CASE WHEN region = 'United States' THEN investment_usd END) / 1e9, 1) AS us_bn,
    ROUND(SUM(CASE WHEN region = 'China'         THEN investment_usd END) / 1e9, 1) AS china_bn,
    ROUND(SUM(CASE WHEN region = 'Europe'        THEN investment_usd END) / 1e9, 1) AS europe_bn,
    ROUND(SUM(CASE WHEN region = 'World'         THEN investment_usd END) / 1e9, 1) AS world_bn,
    ROUND(
        1.0 * SUM(CASE WHEN region = 'United States' THEN investment_usd END)
      / SUM(CASE WHEN region = 'China'         THEN investment_usd END), 1
    ) AS us_multiple_of_china
FROM stanford_investment
GROUP BY year
ORDER BY year;
