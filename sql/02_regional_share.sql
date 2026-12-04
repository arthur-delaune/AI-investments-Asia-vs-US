-- Q2. Is Asia gaining share of global AI investment? (CSET, constant 2021 US$)
-- Share of world investment captured by each region, per year.
-- Technique: self-join of the regions on the "World" row of the same year.

SELECT
    r.year,
    r.country                                           AS region,
    ROUND(r.investment_usd / 1e9, 1)                    AS investment_bn,
    ROUND(100.0 * r.investment_usd / w.investment_usd, 1) AS share_of_world_pct
FROM cset_investment AS r
JOIN cset_investment AS w
  ON  w.year    = r.year
  AND w.country = 'World'
WHERE r.country IN ('Asia', 'North America', 'Europe')
ORDER BY r.year, share_of_world_pct DESC;
