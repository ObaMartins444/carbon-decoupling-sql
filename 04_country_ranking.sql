-- Countries that grew while cutting territorial CO2, ranked by size of the cut.
SELECT RANK() OVER (ORDER BY co2_pct) AS rank_by_cut,
       country,
       ROUND(gdp_pct, 1)         AS gdp_change_pct,
       ROUND(co2_pct, 1)         AS co2_change_pct,
       ROUND(consumption_pct, 1) AS consumption_co2_change_pct,
       category
FROM classified
WHERE start_year = 2005 AND end_year = 2022
  AND gdp_pct > 0 AND co2_pct < 0
ORDER BY co2_pct;
