-- Year-by-year path for three countries, indexed to 2005 = 100,
-- with a 3-year rolling average to smooth shocks such as 2020.
WITH indexed AS (
    SELECT country,
           year,
           100.0 * gdp / FIRST_VALUE(gdp) OVER w AS gdp_index,
           100.0 * co2 / FIRST_VALUE(co2) OVER w AS co2_index
    FROM emissions
    WHERE iso_code IN ('GBR', 'ITA', 'NGA') AND year >= 2005
    WINDOW w AS (PARTITION BY iso_code ORDER BY year)
)
SELECT country,
       year,
       ROUND(gdp_index, 1) AS gdp_index,
       ROUND(co2_index, 1) AS co2_index,
       ROUND(AVG(co2_index) OVER (
           PARTITION BY country ORDER BY year
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS co2_index_3yr_avg
FROM indexed
ORDER BY country, year;
