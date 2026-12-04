-- Q6. Do two independent sources tell the same story?
-- Stanford AI Index (Quid) vs CSET for the US, China and the World, 2025.
-- The two use different definitions (CSET adds M&A and estimates undisclosed
-- deals), so levels differ: what matters is whether the conclusions agree.
-- Technique: JOIN two tables on a common key (region name + year).

SELECT
    s.region,
    ROUND(s.investment_usd / 1e9, 1)                    AS stanford_bn,
    ROUND(c.investment_usd / 1e9, 1)                    AS cset_bn,
    ROUND(1.0 * c.investment_usd / s.investment_usd, 2)       AS cset_to_stanford_ratio
FROM stanford_investment AS s
JOIN cset_investment     AS c
  ON  c.country = s.region
  AND c.year    = s.year
WHERE s.year = 2025
  AND s.region IN ('United States', 'China', 'World')
ORDER BY s.investment_usd DESC;
