-- How much data is missing? Check this before trusting any result.
SELECT year,
       COUNT(*)               AS countries,
       COUNT(gdp)             AS with_gdp,
       COUNT(co2)             AS with_co2,
       COUNT(consumption_co2) AS with_consumption_co2
FROM emissions
WHERE year IN (2000, 2005, 2010, 2019, 2022)
GROUP BY year
ORDER BY year;
