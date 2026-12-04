-- Q5. Which numbers should we NOT trust at face value?
-- Flags country-years where a single year is more than 3x the country's
-- average of the other years: a sign of one mega-deal or a classification
-- quirk, which must be checked before drawing conclusions.
-- Techniques: window functions (SUM/COUNT OVER PARTITION BY).

WITH stats AS (
    SELECT
        country,
        year,
        investment_usd,
        SUM(investment_usd)  OVER (PARTITION BY country) AS total_all_years,
        COUNT(*)             OVER (PARTITION BY country) AS n_years
    FROM cset_investment
    WHERE is_region = 0
)
SELECT
    country,
    year,
    ROUND(investment_usd / 1e9, 1)                                        AS investment_bn,
    ROUND(1.0 * (total_all_years - investment_usd) / (n_years - 1) / 1e9, 1)    AS avg_other_years_bn,
    ROUND(investment_usd / (1.0 * (total_all_years - investment_usd) / (n_years - 1)), 1) AS spike_ratio
FROM stats
WHERE n_years >= 8                     -- enough history to judge
  AND investment_usd > 2e9             -- only material amounts
  AND investment_usd > 3.0 * (total_all_years - investment_usd) / (n_years - 1)
ORDER BY spike_ratio DESC;
