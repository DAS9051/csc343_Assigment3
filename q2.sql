set search_path to VacationSchema;

-- We need to calculate total people (Renter + Guests) per rental
-- and compare to Property.capacity.

CREATE VIEW RentalCounts AS
SELECT r.rental_id, p.capacity, (count(rg.guest_id) + 1) as total_people
FROM Rentals r
JOIN Properties p ON r.property_id = p.property_id
LEFT JOIN RentalGuests rg ON r.rental_id = rg.rental_id
GROUP BY r.rental_id, p.capacity;

-- At Capacity
SELECT 'At Capacity' as status, AVG(pr.rating) as avg_rating, count(DISTINCT r.rental_id) as num_rentals
FROM RentalCounts rc
JOIN Rentals r ON rc.rental_id = r.rental_id
LEFT JOIN PropertyRatings pr ON r.rental_id = pr.rental_id
WHERE rc.total_people >= rc.capacity

UNION

-- Below Capacity
SELECT 'Below Capacity' as status, AVG(pr.rating) as avg_rating, count(DISTINCT r.rental_id) as num_rentals
FROM RentalCounts rc
JOIN Rentals r ON rc.rental_id = r.rental_id
LEFT JOIN PropertyRatings pr ON r.rental_id = pr.rental_id
WHERE rc.total_people < rc.capacity;

DROP VIEW RentalCounts;