-- Cleaned, typed table: one row per country per year.
-- Blank strings in the CSV become NULL, so missing data is never treated as zero.
CREATE TABLE emissions (
    iso_code        TEXT    NOT NULL,
    country         TEXT    NOT NULL,
    year            INTEGER NOT NULL,
    population      REAL,
    gdp             REAL,   -- international dollars, inflation-adjusted
    co2             REAL,   -- million tonnes, produced inside the country
    consumption_co2 REAL,   -- million tonnes, adjusted for trade
    PRIMARY KEY (iso_code, year)
);

INSERT INTO emissions
SELECT iso_code,
       country,
       CAST(year AS INTEGER),
       CAST(NULLIF(population, '') AS REAL),
       CAST(NULLIF(gdp, '') AS REAL),
       CAST(NULLIF(co2, '') AS REAL),
       CAST(NULLIF(consumption_co2, '') AS REAL)
FROM raw_emissions;

-- % change for every country between several pairs of years.
-- Only countries with all measures at both ends and at least 1m people are kept.
CREATE VIEW changes AS
WITH periods(start_year, end_year) AS (
    VALUES (2000, 2022), (2005, 2019), (2005, 2022), (2010, 2022)
)
SELECT p.start_year,
       p.end_year,
       s.iso_code,
       s.country,
       100.0 * (e.gdp / s.gdp - 1)                         AS gdp_pct,
       100.0 * (e.co2 / s.co2 - 1)                         AS co2_pct,
       100.0 * (e.consumption_co2 / s.consumption_co2 - 1) AS consumption_pct
FROM periods AS p
JOIN emissions AS s ON s.year = p.start_year
JOIN emissions AS e ON e.year = p.end_year AND e.iso_code = s.iso_code
WHERE e.population >= 1000000
  AND s.gdp > 0 AND e.gdp IS NOT NULL
  AND s.co2 > 0 AND e.co2 IS NOT NULL
  AND s.consumption_co2 > 0 AND e.consumption_co2 IS NOT NULL;

CREATE VIEW classified AS
SELECT *,
       CASE
           WHEN gdp_pct <= 0         THEN '4. Economy did not grow'
           WHEN co2_pct >= 0         THEN '3. Growth, emissions not down'
           WHEN consumption_pct >= 0 THEN '2. Down on territory only'
           ELSE                           '1. Down on both measures'
       END AS category
FROM changes;
