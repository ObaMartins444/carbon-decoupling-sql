-- Does the answer depend on the years chosen?
SELECT start_year,
       end_year,
       COUNT(*)                                        AS countries,
       SUM(category = '1. Down on both measures')      AS down_on_both,
       SUM(category = '2. Down on territory only')     AS territory_only,
       SUM(category = '3. Growth, emissions not down') AS not_down,
       SUM(category = '4. Economy did not grow')       AS no_growth
FROM classified
GROUP BY start_year, end_year
ORDER BY start_year, end_year;
