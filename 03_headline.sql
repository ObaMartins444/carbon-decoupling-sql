-- Of the countries we can measure, how many really decoupled, 2005 to 2022?
SELECT category,
       COUNT(*) AS countries,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM classified
WHERE start_year = 2005 AND end_year = 2022
GROUP BY category
ORDER BY category;
