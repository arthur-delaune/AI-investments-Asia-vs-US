# Is Asia catching up with the US in AI investment?

A SQL analysis of private AI investment by country (2013–2025), using public data from the Stanford AI Index and CSET (Georgetown).

**→ [Open the full analysis notebook](notebooks/analysis.ipynb)**

## Answer

**No. The gap is widening, not closing.**

| | 2016 | 2025 |
|---|---|---|
| Asia's share of global private AI investment | **24%** | **11%** |
| US investment as a multiple of China's | **2.2x** | **23x** |

![US vs China vs Europe](charts/01_us_china_europe.png)

### Key findings

1. **China explains why Asia is falling behind.** Its private AI investment peaked in 2021 and has stalled since. It grew about 6% per year between 2017–19 and 2023–25, against 19% for the US.
2. **Singapore is Asia's outlier.** It ranks #4 worldwide in absolute terms and #1 per inhabitant, ahead of the US. It stays ahead even after removing its exceptional 2025.
3. **India and South Korea grow faster than the US** (+21% and +30% per year), but from bases 45 to 95 times smaller. At these rates, the gap in dollars keeps widening.
4. **Single-year figures can mislead.** India 2020 and Singapore 2025 look like breakout years, but each is driven by one-off deals or by how the data is defined. Every conclusion therefore uses 3-year averages.

![Asia's share of global AI investment](charts/02_asia_share.png)

![Country ranking](charts/03_country_ranking.png)

## How it works

```
data/raw/            Public CSV files (downloaded from Our World in Data)
src/build_database.py  Loads the CSVs into a SQLite database (data/ai_investment.db)
sql/                 One SQL file per business question
notebooks/           Runs the SQL, draws the charts and writes up the conclusions
charts/              Charts exported from the notebook
```

| SQL file | Question | SQL techniques |
|---|---|---|
| `01_us_vs_china_vs_europe.sql` | How far ahead is the US? | Conditional aggregation (pivot) |
| `02_regional_share.sql` | Is Asia gaining share? | Self-join |
| `03_country_ranking.sql` | Which countries matter, and are they growing? | CTE, `RANK()` window function, CAGR |
| `04_per_capita.sql` | Who invests most relative to size? | Multi-table join, filtering |
| `05_spike_detection.sql` | Which numbers are one-offs? | `SUM() OVER (PARTITION BY)` |
| `06_source_crosscheck.sql` | Do two sources agree? | Join across datasets |

## Run it yourself

```bash
pip install -r requirements.txt
python src/build_database.py      # builds data/ai_investment.db
jupyter notebook notebooks/analysis.ipynb
```

## Data sources

- **Stanford AI Index 2026** (Quid data): private investment in AI for the US, China, Europe and the World, 2013–2025.
- **CSET, Georgetown University**: estimated funding raised by privately held AI companies, about 130 countries, 2016–2025.
- **Population**: UN World Population Prospects, via Our World in Data.

All three are downloaded from [Our World in Data](https://ourworldindata.org/), in constant 2021 US$ (inflation-adjusted).

## Limits

- The data covers **private-market equity only**. It excludes Big Tech's internal spending, public funding (significant in China) and debt.
- Deals are attributed to the company's **headquarters country**, which favours regional hubs such as Singapore.
- Population data stops in 2023 and is used as the denominator for 2024–25.

---
*Author: Arthur Delaune, ESSEC SMIB (Singapore)*
