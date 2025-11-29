set search_path to VacationSchema;

-- Q5: For each property, report highest price, lowest price, and range.
-- Mark the property with the highest range with a star '*'.

CREATE VIEW PriceStats AS
SELECT 
    p.property_id,
    MAX(rw.price) as highest_price,
    MIN(rw.price) as lowest_price,
    (MAX(rw.price) - MIN(rw.price)) as price_range
FROM Properties p
JOIN Rentals r ON p.property_id = r.property_id
JOIN RentalWeeks rw ON r.rental_id = rw.rental_id
GROUP BY p.property_id;

SELECT 
    property_id,
    highest_price,
    lowest_price,
    price_range,
    CASE 
        WHEN price_range = (SELECT MAX(price_range) FROM PriceStats) THEN '*' 
        ELSE '' 
    END as range_marker
FROM PriceStats
ORDER BY price_range DESC;

DROP VIEW PriceStats CASCADE;