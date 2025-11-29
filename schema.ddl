-- Group Member 1: Dylan Sahota 1010845454
-- Group Member 2: Lakshay Gupta TODO

-- Part 1: Informal Relational Design

-- Could not:
-- 1. "Renter must be at least 18 years old": 
--    This requires checking the Guest's DOB against the Rental's start_date. 
--    Standard CHECK constraints cannot compare values across different tables (Guests vs Rentals). 
--    This would require a Trigger or Assertion.
-- 2. "Number of guests must not exceed sleeping capacity":
--    This requires aggregating the count of rows in the RentalGuests table and comparing 
--    it to the Properties table. Aggregate functions are not allowed in CHECK constraints. 
--    This would require a Trigger or Assertion.

-- Did not:
-- 1. "A property can be both a city property and a water property":
--    We enforced this structure, but we did NOT enforce a constraint that a property 
--    MUST be at least one of them. A property could theoretically exist in the base 
--    Properties table without being in either subtype. We allowed this flexibility 
--    to avoid complex circular foreign keys or trigger-based constraints in DDL.

-- Extra constraints:
-- 1. We added a UNIQUE constraint on (rental_id, week_number) in RentalWeeks to ensure 
--    pricing is not duplicated for the same week.
-- 2. We added a UNIQUE constraint on (property_id, start_date) in Rentals to prevent 
--    double-booking a property for the same week.

-- Assumptions:
-- 1. We assumed that while "two hosts can have the same email", the system 
--    still needs a way to distinguish them. We used a surrogate key (host_id) as the 
--    Primary Key, allowing emails to be duplicated if necessary.
-- 2. We assumed "Other" property types (neither City nor Water) are valid if they 
--    simply exist in the Properties table but not the subtype tables.
--------------------------------------------------------------------------------

drop schema if exists VacationSchema cascade;
create schema VacationSchema;
set search_path to VacationSchema;

-- Domain: Luxury Rentals
-- Type: DDL Schema

-- 1. Hosts
-- Assumption: Email is unique per host, though domain says two hosts 
-- can share an email[cite: 60]. I will use a surrogate ID.
CREATE TABLE Hosts (
    host_id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL
);

-- 2. Properties
-- Base table for all properties.
-- Constraint: Capacity must be >= bedrooms[cite: 36].
CREATE TABLE Properties (
    property_id SERIAL PRIMARY KEY,
    host_id INTEGER NOT NULL REFERENCES Hosts(host_id),
    address VARCHAR(255) NOT NULL,
    bedrooms INTEGER NOT NULL CHECK (bedrooms > 0),
    bathrooms INTEGER NOT NULL CHECK (bathrooms > 0),
    capacity INTEGER NOT NULL CHECK (capacity >= bedrooms)
);

-- 3. CityProperties
-- Subtype for city properties.
-- Constraint: Walkability 0-100[cite: 40].
-- Constraint: Transit must be valid type[cite: 40].
CREATE TABLE CityProperties (
    property_id INTEGER PRIMARY KEY REFERENCES Properties(property_id),
    walkability_score INTEGER NOT NULL CHECK (walkability_score BETWEEN 0 AND 100),
    transit_type VARCHAR(20) NOT NULL CHECK (transit_type IN ('bus', 'LRT', 'subway', 'none'))
);

-- 4. WaterProperties
-- Subtype for water properties.
-- Note: A property can be both City and Water[cite: 39].
CREATE TABLE WaterProperties (
    property_id INTEGER PRIMARY KEY REFERENCES Properties(property_id)
    -- Water types are multi-valued, so they go in a separate table.
);

-- 5. WaterFeature
-- Handles the "multiple water types" requirement[cite: 43].
-- Records if lifeguard is available for this specific feature[cite: 43].
CREATE TABLE WaterFeatures (
    feature_id SERIAL PRIMARY KEY,
    property_id INTEGER NOT NULL REFERENCES WaterProperties(property_id),
    water_type VARCHAR(20) NOT NULL CHECK (water_type IN ('beach', 'lake', 'pool')),
    lifeguard_available BOOLEAN NOT NULL
);

-- 6. Luxuries
-- List of available luxuries[cite: 44].
CREATE TABLE Luxuries (
    luxury_name VARCHAR(50) PRIMARY KEY
);

-- 7. PropertyLuxuries
-- Connects properties to luxuries (Many-to-Many).
CREATE TABLE PropertyLuxuries (
    property_id INTEGER NOT NULL REFERENCES Properties(property_id),
    luxury_name VARCHAR(50) NOT NULL REFERENCES Luxuries(luxury_name),
    PRIMARY KEY (property_id, luxury_name)
);

-- 8. Guests
-- Represents any person (renter or guest)[cite: 52].
CREATE TABLE Guests (
    guest_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    address VARCHAR(255) NOT NULL
);

-- 9. Rentals
-- One "rental" event[cite: 31].
-- Constraint: Start day must be Saturday (Dow=6 in Postgres)[cite: 34].
CREATE TABLE Rentals (
    rental_id SERIAL PRIMARY KEY,
    property_id INTEGER NOT NULL REFERENCES Properties(property_id),
    renter_id INTEGER NOT NULL REFERENCES Guests(guest_id),
    start_date DATE NOT NULL CHECK (EXTRACT(ISODOW FROM start_date) = 6),
    num_weeks INTEGER NOT NULL CHECK (num_weeks >= 1),
    credit_card VARCHAR(20) NOT NULL,
    -- We cannot enforce "Renter >= 18" easily in DDL without triggers 
    -- because it requires comparing Guests.dob and Rentals.start_date.
    UNIQUE (property_id, start_date) -- Prevent double booking
);

-- 10. RentalWeeks
-- Stores the price for each specific week of a rental.
-- Necessary because price can vary by week within one rental[cite: 33].
CREATE TABLE RentalWeeks (
    rental_week_id SERIAL PRIMARY KEY,
    rental_id INTEGER NOT NULL REFERENCES Rentals(rental_id),
    week_number INTEGER NOT NULL CHECK (week_number >= 1),
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    UNIQUE (rental_id, week_number)
);

-- 11. RentalGuests
-- The "other" guests registered for a rental[cite: 48].
-- Renter is already in Rentals table; these are the *additional* guests.
CREATE TABLE RentalGuests (
    rental_id INTEGER NOT NULL REFERENCES Rentals(rental_id),
    guest_id INTEGER NOT NULL REFERENCES Guests(guest_id),
    PRIMARY KEY (rental_id, guest_id)
);

-- 12. PropertyRatings
-- Guests can rate property (0-5 stars) and optionally comment[cite: 54, 56].
CREATE TABLE PropertyRatings (
    rating_id SERIAL PRIMARY KEY,
    rental_id INTEGER NOT NULL REFERENCES Rentals(rental_id),
    guest_id INTEGER NOT NULL REFERENCES Guests(guest_id),
    rating INTEGER NOT NULL CHECK (rating BETWEEN 0 AND 5),
    comment TEXT, -- Nullable because comment is optional
    -- A guest can rate every time they rent[cite: 57].
    UNIQUE (rental_id, guest_id)
);

-- 13. HostRatings
-- Only the renter can rate the host[cite: 55].
CREATE TABLE HostRatings (
    rating_id SERIAL PRIMARY KEY,
    rental_id INTEGER NOT NULL REFERENCES Rentals(rental_id),
    rating INTEGER NOT NULL CHECK (rating BETWEEN 0 AND 5),
    -- Constraint: Only renter can rate. We enforce this by NOT asking for
    -- guest_id here. We just link to Rental, which knows the Renter.
    UNIQUE (rental_id)
);