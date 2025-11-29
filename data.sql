set search_path to VacationSchema;

-- ==========================================
-- 1. LUXURIES (Fixed List)
-- ==========================================
INSERT INTO Luxuries (luxury_name) VALUES 
('hot tub'), ('sauna'), ('laundry service'), 
('daily cleaning'), ('daily breakfast delivery'), ('concierge service');

-- ==========================================
-- 2. HOSTS
-- ==========================================
INSERT INTO Hosts (email) VALUES 
('alpha_host@luxury.com'), -- Will have high ratings
('beta_host@luxury.com'),  -- Will have high ratings
('gamma_host@luxury.com'); -- Will have few ratings

-- ==========================================
-- 3. PROPERTIES (12 Properties Total)
-- ==========================================
-- Properties 1-5: Small City Condos (Capacity 2) -> Used for "At Capacity" rentals
INSERT INTO Properties (host_id, address, bedrooms, bathrooms, capacity) VALUES 
(1, '101 City View', 1, 1, 2), -- Prop 1
(1, '102 City View', 1, 1, 2), -- Prop 2
(1, '103 City View', 1, 1, 2), -- Prop 3
(1, '104 City View', 1, 1, 2), -- Prop 4
(1, '105 City View', 1, 1, 2); -- Prop 5

-- Properties 6-10: Large Water Villas (Capacity 6) -> Used for "Below Capacity" rentals
INSERT INTO Properties (host_id, address, bedrooms, bathrooms, capacity) VALUES 
(2, '201 Lake Way', 3, 2, 6), -- Prop 6
(2, '202 Lake Way', 3, 2, 6), -- Prop 7
(2, '203 Lake Way', 3, 2, 6), -- Prop 8
(2, '204 Lake Way', 3, 2, 6), -- Prop 9
(2, '205 Lake Way', 3, 2, 6); -- Prop 10

-- Properties 11-12: Mixed/Other (For variety in Q4 and Q5)
INSERT INTO Properties (host_id, address, bedrooms, bathrooms, capacity) VALUES 
(3, '301 Quiet Ln', 2, 1, 4), -- Prop 11 (Other)
(3, '302 Both Blvd', 2, 2, 4); -- Prop 12 (City + Water)

-- Define Types
INSERT INTO CityProperties (property_id, walkability_score, transit_type) VALUES 
(1, 95, 'subway'), (2, 90, 'subway'), (3, 85, 'bus'), (4, 88, 'LRT'), (5, 92, 'none'),
(12, 50, 'bus'); -- Prop 12 is City

INSERT INTO WaterProperties (property_id) VALUES 
(6), (7), (8), (9), (10), 
(12); -- Prop 12 is Water too

INSERT INTO WaterFeatures (property_id, water_type, lifeguard_available) VALUES
(6, 'lake', true), (7, 'pool', false), (12, 'beach', true);

-- Add Luxuries
INSERT INTO PropertyLuxuries (property_id, luxury_name) VALUES
(1, 'concierge service'), (2, 'daily cleaning'), (6, 'hot tub'), (7, 'sauna');

-- ==========================================
-- 4. GUESTS
-- ==========================================
INSERT INTO Guests (name, date_of_birth, address) VALUES 
('Renter One', '1990-01-01', 'Toronto'),   -- ID 1
('Renter Two', '1992-02-02', 'Montreal'),  -- ID 2
('Sidekick Sam', '1995-05-05', 'Ottawa'),  -- ID 3 (The extra guest)
('Renter Three', '1988-08-08', 'Vancouver'), -- ID 4
('Renter Four', '2000-01-01', 'Calgary');    -- ID 5

-- ==========================================
-- 5. RENTALS: "AT CAPACITY" (20 Rentals)
-- Logic: Prop Capacity is 2. We have Renter + Guest ID 3 = 2 People.
-- ==========================================
-- Rentals 1-20 (Saturdays in 2025)
INSERT INTO Rentals (rental_id, property_id, renter_id, start_date, num_weeks, credit_card) VALUES
(1, 1, 1, '2025-01-04', 1, 'VISA1'), (2, 1, 2, '2025-01-11', 1, 'VISA2'),
(3, 1, 4, '2025-01-18', 1, 'VISA3'), (4, 1, 5, '2025-01-25', 1, 'VISA4'),
(5, 2, 1, '2025-02-01', 1, 'VISA1'), (6, 2, 2, '2025-02-08', 1, 'VISA2'),
(7, 2, 4, '2025-02-15', 1, 'VISA3'), (8, 2, 5, '2025-02-22', 1, 'VISA4'),
(9, 3, 1, '2025-03-01', 1, 'VISA1'), (10, 3, 2, '2025-03-08', 1, 'VISA2'),
(11, 3, 4, '2025-03-15', 1, 'VISA3'), (12, 3, 5, '2025-03-22', 1, 'VISA4'),
(13, 4, 1, '2025-04-05', 1, 'VISA1'), (14, 4, 2, '2025-04-12', 1, 'VISA2'),
(15, 4, 4, '2025-04-19', 1, 'VISA3'), (16, 4, 5, '2025-04-26', 1, 'VISA4'),
(17, 5, 1, '2025-05-03', 1, 'VISA1'), (18, 5, 2, '2025-05-10', 1, 'VISA2'),
(19, 5, 4, '2025-05-17', 1, 'VISA3'), (20, 5, 5, '2025-05-24', 1, 'VISA4');

-- ADD EXTRA GUEST (ID 3) TO ALL THESE RENTALS TO HIT CAPACITY
INSERT INTO RentalGuests (rental_id, guest_id) VALUES
(1, 3), (2, 3), (3, 3), (4, 3), (5, 3), (6, 3), (7, 3), (8, 3), (9, 3), (10, 3),
(11, 3), (12, 3), (13, 3), (14, 3), (15, 3), (16, 3), (17, 3), (18, 3), (19, 3), (20, 3);

-- ==========================================
-- 6. RENTALS: "BELOW CAPACITY" (20 Rentals)
-- Logic: Prop Capacity is 6. Only Renter (1 person). 1 < 6.
-- ==========================================
-- Rentals 21-40
INSERT INTO Rentals (rental_id, property_id, renter_id, start_date, num_weeks, credit_card) VALUES
(21, 6, 1, '2025-06-07', 1, 'VISA1'), (22, 6, 2, '2025-06-14', 1, 'VISA2'),
(23, 6, 4, '2025-06-21', 1, 'VISA3'), (24, 6, 5, '2025-06-28', 1, 'VISA4'),
(25, 7, 1, '2025-07-05', 1, 'VISA1'), (26, 7, 2, '2025-07-12', 1, 'VISA2'),
(27, 7, 4, '2025-07-19', 1, 'VISA3'), (28, 7, 5, '2025-07-26', 1, 'VISA4'),
(29, 8, 1, '2025-08-02', 1, 'VISA1'), (30, 8, 2, '2025-08-09', 1, 'VISA2'),
(31, 8, 4, '2025-08-16', 1, 'VISA3'), (32, 8, 5, '2025-08-23', 1, 'VISA4'),
(33, 9, 1, '2025-09-06', 1, 'VISA1'), (34, 9, 2, '2025-09-13', 1, 'VISA2'),
(35, 9, 4, '2025-09-20', 1, 'VISA3'), (36, 9, 5, '2025-09-27', 1, 'VISA4'),
(37, 10, 1, '2025-10-04', 1, 'VISA1'), (38, 10, 2, '2025-10-11', 1, 'VISA2'),
(39, 10, 4, '2025-10-18', 1, 'VISA3'), (40, 10, 5, '2025-10-25', 1, 'VISA4');
-- No entries in RentalGuests for these means count is just 1 (Renter).

-- ==========================================
-- 7. PRICING (Required for Q5)
-- ==========================================
-- Give every rental a price. Vary them slightly to create ranges.
INSERT INTO RentalWeeks (rental_id, week_number, price) VALUES
-- At Capacity Rentals (Cheaper)
(1, 1, 1000), (2, 1, 1050), (3, 1, 1000), (4, 1, 1100), (5, 1, 1200),
(6, 1, 1200), (7, 1, 1250), (8, 1, 1200), (9, 1, 1300), (10, 1, 1300),
(11, 1, 1300), (12, 1, 1350), (13, 1, 1400), (14, 1, 1400), (15, 1, 1400),
(16, 1, 1450), (17, 1, 1500), (18, 1, 1500), (19, 1, 1500), (20, 1, 1500),
-- Below Capacity Rentals (Expensive)
(21, 1, 2000), (22, 1, 2100), (23, 1, 2200), (24, 1, 2300), (25, 1, 2400),
(26, 1, 2500), (27, 1, 2600), (28, 1, 2700), (29, 1, 2800), (30, 1, 2900),
(31, 1, 3000), (32, 1, 3100), (33, 1, 3200), (34, 1, 3300), (35, 1, 3400),
(36, 1, 3500), (37, 1, 3600), (38, 1, 3700), (39, 1, 3800), (40, 1, 3900);

-- ==========================================
-- 8. RATINGS & FIXES (Patched for Q3/Q4)
-- ==========================================

-- FIX FOR Q4: Add guests to Water Properties (Rentals 21, 22, 23)
-- Capacity is 6. Renter + 1 Guest = 2 people. Still "Below Capacity" (2 < 6).
INSERT INTO RentalGuests (rental_id, guest_id) VALUES
(21, 3), (22, 3), (23, 3), (24, 3), (25, 3);

-- Host 1 (Alpha) Ratings - High Score
INSERT INTO HostRatings (rental_id, rating) VALUES
(1, 5), (2, 5), (3, 5), (4, 5), (5, 5), (6, 5), (7, 5), (8, 5), (9, 5), (10, 5),
(11, 5), (12, 5), (13, 5), (14, 5), (15, 5); 

-- FIX FOR Q3: Host 2 (Beta) Ratings - FORCE A TIE
-- We give Host 2 exactly the same perfect 5.0 average so both show up.
INSERT INTO HostRatings (rental_id, rating) VALUES
(21, 5), (22, 5), (23, 5), (24, 5), (25, 5), (26, 5), (27, 5), (28, 5), (29, 5), (30, 5),
(31, 5), (32, 5); 

-- Property Ratings (Mix them up for Q2)
-- At Capacity (Rentals 1-20) -> Give them LOWER ratings (crowded)
INSERT INTO PropertyRatings (rental_id, guest_id, rating, comment) VALUES
(1, 1, 3, 'Too small'), (2, 2, 3, 'Crowded'), (3, 4, 2, 'No space'), (4, 5, 3, 'Ok'), (5, 1, 3, 'Tiny');

-- Below Capacity (Rentals 21-40) -> Give them HIGHER ratings (spacious)
INSERT INTO PropertyRatings (rental_id, guest_id, rating, comment) VALUES
(21, 1, 5, 'Huge!'), (22, 2, 5, 'Loved it'), (23, 4, 5, 'Amazing'), (24, 5, 5, 'Great'), (25, 1, 4, 'Nice');