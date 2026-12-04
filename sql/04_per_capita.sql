-- Q4. Who invests the most relative to their size? (CSET + population)
-- Investment per inhabitant, using the 2023-2025 average.
-- Assumption: population data stops in 2023, so 2023 population is used
-- as the denominator (populations move <2% over two years).
-- Techniques: CTE, JOIN on a second table, filtering out micro-states.

WITH recent AS (
    SELECT country, code, AVG(investment_usd) AS avg_2023_25
    FROM cset_investment
    WHERE is_region = 0
      AND year BETWEEN 2023 AND 2025
    GROUP BY country, code
),
pop AS (
    SELECT code, population
    FROM population
    WHERE year = 2023
)
SELECT
    r.country,
    ROUND(r.avg_2023_25 / 1e9, 2)                 AS avg_2023_25_bn,
    ROUND(p.population / 1e6, 1)                   AS population_m,
    ROUND(1.0 * r.avg_2023_25 / p.population, 0)         AS usd_per_capita
FROM recent AS r
JOIN pop    AS p ON p.code = r.code
WHERE p.population > 1e6          -- ignore micro-states (tiny base = misleading ratios)
  AND r.avg_2023_25 > 5e8         -- keep ecosystems above $0.5bn/year
ORDER BY usd_per_capita DESC
LIMIT 15;
