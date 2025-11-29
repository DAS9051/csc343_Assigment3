set search_path to VacationSchema;

-- Find hosts with > 10 ratings and calculate average
CREATE VIEW HostStats AS
SELECT h.host_id, h.email, count(hr.rating_id) as num_ratings, AVG(hr.rating) as avg_rating
FROM Hosts h
JOIN Properties p ON h.host_id = p.host_id
JOIN Rentals r ON p.property_id = r.property_id
JOIN HostRatings hr ON r.rental_id = hr.rental_id
GROUP BY h.host_id, h.email
HAVING count(hr.rating_id) >= 10;

-- Find max price per host
CREATE VIEW HostMaxPrice AS
SELECT h.host_id, MAX(rw.price) as max_price
FROM Hosts h
JOIN Properties p ON h.host_id = p.host_id
JOIN Rentals r ON p.property_id = r.property_id
JOIN RentalWeeks rw ON r.rental_id = rw.rental_id
GROUP BY h.host_id;

-- Combine and find highest average
SELECT hs.email, hs.num_ratings, hs.avg_rating, hmp.max_price
FROM HostStats hs
JOIN HostMaxPrice hmp ON hs.host_id = hmp.host_id
WHERE hs.avg_rating = (SELECT MAX(avg_rating) FROM HostStats);

DROP VIEW HostStats CASCADE;
DROP VIEW HostMaxPrice CASCADE;