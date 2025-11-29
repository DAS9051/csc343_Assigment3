set search_path to VacationSchema;

-- 1. Create a helper view to get the guest count for every rental.
--    This fixes the "GROUP BY" syntax error by including property_id.
CREATE VIEW RentalGuestCounts AS
SELECT 
    r.rental_id, 
    r.property_id, 
    count(rg.guest_id) as guest_count
FROM Rentals r
LEFT JOIN RentalGuests rg ON r.rental_id = rg.rental_id
GROUP BY r.rental_id, r.property_id;

-- 2. Calculate City Average
SELECT 'City' as property_type, AVG(guest_count) as avg_extra_guests
FROM RentalGuestCounts rgc
JOIN CityProperties cp ON rgc.property_id = cp.property_id

UNION ALL

-- 3. Calculate Water Average
--    This works even if the property was already counted in City above.
--    We join ONLY to the WaterProperties table (the subtype), not the Features table.
--    This prevents the "Double Counting" fan-out issue.
SELECT 'Water' as property_type, AVG(guest_count) as avg_extra_guests
FROM RentalGuestCounts rgc
JOIN WaterProperties wp ON rgc.property_id = wp.property_id

UNION ALL

-- 4. Calculate 'Other' Average
--    Properties that are NOT in City AND NOT in Water.
SELECT 'Other' as property_type, AVG(guest_count) as avg_extra_guests
FROM RentalGuestCounts rgc
WHERE rgc.property_id NOT IN (SELECT property_id FROM CityProperties)
  AND rgc.property_id NOT IN (SELECT property_id FROM WaterProperties);

-- Cleanup
DROP VIEW RentalGuestCounts CASCADE;