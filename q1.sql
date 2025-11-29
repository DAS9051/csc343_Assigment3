set search_path to VacationSchema;

SELECT l.luxury_name, count(pl.property_id) as property_count
FROM Luxuries l
LEFT JOIN PropertyLuxuries pl ON l.luxury_name = pl.luxury_name
GROUP BY l.luxury_name
ORDER BY l.luxury_name;