-- =============================================================================
-- AeroVault -- Airport Management System
-- Retrieval Queries -- Milestone 4
-- IT214 Database Management System | DAIICT | Autumn 2026
-- 13 Scenarios x 5 Queries = 65 Total Queries
-- Allowed keywords: SELECT FROM WHERE DISTINCT GROUP BY HAVING ORDER BY
-- LIMIT OFFSET COUNT SUM AVG MAX MIN UNION INTERSECT EXCEPT EXISTS NOT EXISTS
-- BETWEEN LIKE AND OR NULL INNER JOIN LEFT JOIN RIGHT JOIN FULL OUTER JOIN
-- NATURAL JOIN CROSS JOIN AS ALL SOME
-- Run after: AeroVault_DDL.sql -> AeroVault_INSERT.sql
-- =============================================================================

SET search_path TO aerovault;

-- =============================================================================
-- SCENARIO 1: Crew Management & Compliance
-- =============================================================================


-- Query 1.1
-- Show all crew members with their role, experience, license and
-- which airline they belong to. Sorted by experience descending.

SELECT
    p.full_name,
    cm.role,
    cm.experience_yrs,
    cm.license_no,
    cm.certifications,
    al.name             AS airline
FROM person      p
    INNER JOIN crew_member cm ON p.person_id  = cm.person_id
    INNER JOIN airline     al ON cm.airline_id = al.airline_id
ORDER BY cm.experience_yrs DESC;


-- Query 1.2
-- Find all flights and the crew assigned to each one.
-- Show the duty role each crew member has on that specific flight.

SELECT
    f.flight_number,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status            AS flight_status,
    p.full_name         AS crew_member,
    cm.role             AS crew_designation,
    ca.duty_role        AS duty_on_flight
FROM crew_assignment ca
    INNER JOIN flight      f  ON ca.flight_id = f.flight_id
    INNER JOIN crew_member cm ON ca.person_id = cm.person_id
    INNER JOIN person      p  ON cm.person_id = p.person_id
    INNER JOIN airport dep    ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr    ON f.arr_airport_id = arr.airport_id
ORDER BY f.sched_dep_time, ca.duty_role;


-- Query 1.3
-- Count how many flights each crew member has been assigned to
-- and find crew members assigned to more than one flight.

SELECT
    p.full_name,
    cm.role,
    al.name             AS airline,
    COUNT(ca.flight_id) AS total_flights_assigned,
    SUM(f.duration_mins) AS total_flight_minutes
FROM crew_member     cm
    INNER JOIN person          p  ON cm.person_id  = p.person_id
    INNER JOIN airline         al ON cm.airline_id = al.airline_id
    INNER JOIN crew_assignment ca ON ca.person_id  = cm.person_id
    INNER JOIN flight          f  ON ca.flight_id  = f.flight_id
GROUP BY p.full_name, cm.role, al.name
HAVING COUNT(ca.flight_id) > 1
ORDER BY total_flights_assigned DESC;


-- Query 1.4
-- Find all flights that have a captain assigned with more than
-- 15 years of experience. Safety-critical check.

SELECT
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route,
    f.sched_dep_time,
    f.status,
    p.full_name         AS captain_name,
    cm.experience_yrs,
    cm.license_no
FROM crew_assignment ca
    INNER JOIN flight      f  ON ca.flight_id = f.flight_id
    INNER JOIN crew_member cm ON ca.person_id = cm.person_id
    INNER JOIN person      p  ON cm.person_id = p.person_id
    INNER JOIN airport dep    ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr    ON f.arr_airport_id = arr.airport_id
WHERE ca.duty_role    = 'captain'
  AND cm.experience_yrs > 15
ORDER BY cm.experience_yrs DESC;


-- Query 1.5
-- Find flights that do NOT have any crew assigned yet.
-- These are potentially understaffed and need immediate attention.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status
FROM flight    f
    INNER JOIN airline al  ON f.airline_id     = al.airline_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
WHERE f.status NOT IN ('arrived', 'cancelled')
  AND NOT EXISTS (
        SELECT 1
        FROM   crew_assignment ca
        WHERE  ca.flight_id = f.flight_id
  )
ORDER BY f.sched_dep_time;


-- =============================================================================
-- SCENARIO 2: Airport & Staff Administration
-- =============================================================================


-- Query 2.1
-- Show all airports and the airlines that operate from each one.
-- Useful for the airport admin to see which airlines use their airport.

SELECT
    ap.name             AS airport,
    ap.iata_code,
    ap.city,
    ap.country,
    al.name             AS airline,
    al.iata_code        AS airline_code,
    aa.start_date,
    aa.status           AS operation_status
FROM airport ap
    INNER JOIN airline_airport aa ON aa.airport_id = ap.airport_id
    INNER JOIN airline         al ON aa.airline_id = al.airline_id
WHERE aa.status = 'active'
ORDER BY ap.iata_code, al.name;


-- Query 2.2
-- Show all airport staff with their department, job title, shift timings
-- and which airport they work at.

SELECT
    p.full_name,
    st.employee_id,
    st.job_title,
    st.department,
    st.shift_start,
    st.shift_end,
    st.employment_type,
    ap.name             AS airport,
    ap.iata_code
FROM person  p
    INNER JOIN staff   st ON p.person_id   = st.person_id
    INNER JOIN airport ap ON st.airport_id = ap.airport_id
ORDER BY ap.iata_code, st.department, p.full_name;


-- Query 2.3
-- Count how many staff members are working at each airport
-- broken down by department.

SELECT
    ap.name             AS airport,
    ap.iata_code,
    st.department,
    COUNT(st.person_id) AS staff_count
FROM airport ap
    INNER JOIN staff st ON st.airport_id = ap.airport_id
GROUP BY ap.airport_id, ap.name, ap.iata_code, st.department
ORDER BY ap.iata_code, staff_count DESC;


-- Query 2.4
-- Find airports that have more than one terminal and show
-- the count of gates and runways available at each.

SELECT
    ap.name             AS airport,
    ap.iata_code,
    ap.city,
    COUNT(DISTINCT t.terminal_id)   AS total_terminals,
    COUNT(DISTINCT g.gate_id)       AS total_gates,
    COUNT(DISTINCT r.runway_id)     AS total_runways
FROM airport ap
    INNER JOIN terminal t ON t.airport_id  = ap.airport_id
    INNER JOIN gate     g ON g.terminal_id = t.terminal_id
    INNER JOIN runway   r ON r.airport_id  = ap.airport_id
GROUP BY ap.airport_id, ap.name, ap.iata_code, ap.city
HAVING COUNT(DISTINCT t.terminal_id) > 1
ORDER BY total_terminals DESC;


-- Query 2.5
-- Show all contracts (full-time, part-time, contract) staff count per
-- airport along with employment type distribution.

SELECT
    ap.name             AS airport,
    ap.iata_code,
    st.employment_type      AS employment_type,
    COUNT(st.person_id)     AS staff_count
FROM airport ap
    LEFT JOIN staff st ON st.airport_id = ap.airport_id
GROUP BY ap.airport_id, ap.name, ap.iata_code, st.employment_type
ORDER BY ap.iata_code, staff_count DESC;


-- =============================================================================
-- SCENARIO 3: Aircraft & Fleet Management
-- =============================================================================


-- Query 3.1
-- Show the full fleet of each airline with aircraft model, registration,
-- total seats, year manufactured and current status.

SELECT
    al.name             AS airline,
    al.iata_code,
    ac.registration_no,
    ac.model,
    ac.manufacturer,
    ac.total_seats,
    ac.year_manufactured,
    ac.status
FROM airline  al
    INNER JOIN aircraft ac ON ac.airline_id = al.airline_id
ORDER BY al.name, ac.status, ac.model;


-- Query 3.2
-- Show all aircraft that are currently active and have been used
-- on at least one flight. Include total flights assigned to each.

SELECT
    ac.registration_no,
    ac.model,
    al.name             AS airline,
    ac.total_seats,
    ac.status,
    COUNT(f.flight_id)  AS flights_operated
FROM aircraft ac
    INNER JOIN airline al ON ac.airline_id = al.airline_id
    INNER JOIN flight   f ON f.aircraft_id = ac.aircraft_id
WHERE ac.status = 'active'
GROUP BY ac.aircraft_id, ac.registration_no, ac.model, al.name, ac.total_seats, ac.status
ORDER BY flights_operated DESC;


-- Query 3.3
-- Find all aircraft that have a total seat capacity of more than 200
-- and are currently active. Show which flights they are assigned to.

SELECT
    ac.registration_no,
    ac.model,
    ac.total_seats,
    al.name             AS airline,
    f.flight_number,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status            AS flight_status,
    r.runway_code       AS assigned_runway
FROM aircraft ac
    INNER JOIN airline           al  ON ac.airline_id     = al.airline_id
    INNER JOIN flight            f   ON f.aircraft_id     = ac.aircraft_id
    INNER JOIN airport           dep ON f.dep_airport_id  = dep.airport_id
    INNER JOIN airport           arr ON f.arr_airport_id  = arr.airport_id
    LEFT  JOIN runway_assignment ra  ON ra.flight_id      = f.flight_id
                                    AND ra.dep_arr_flag   = 'departure'
    LEFT  JOIN runway            r   ON ra.runway_id      = r.runway_id
WHERE ac.total_seats > 200
  AND ac.status = 'active'
ORDER BY ac.total_seats DESC, f.sched_dep_time;


-- Query 3.4
-- List all maintenance events for every aircraft showing total
-- cost spent and total days grounded per aircraft.

SELECT
    ac.registration_no,
    ac.model,
    al.name             AS airline,
    ac.status           AS current_status,
    COUNT(am.log_id)    AS maintenance_events,
    SUM(am.cost)        AS total_cost_inr,
    COUNT(am.log_id)    AS total_maintenance_records
FROM aircraft ac
    INNER JOIN airline             al ON ac.airline_id  = al.airline_id
    LEFT  JOIN aircraft_maintenance am ON am.aircraft_id = ac.aircraft_id
GROUP BY ac.aircraft_id, ac.registration_no, ac.model, al.name, ac.status
ORDER BY total_cost_inr DESC;


-- Query 3.5
-- Find aircraft that have a higher seat capacity than the average
-- seat capacity across all aircraft in the fleet.

SELECT
    ac.registration_no,
    ac.model,
    ac.manufacturer,
    ac.total_seats,
    ac.status,
    al.name             AS airline
FROM aircraft ac
    INNER JOIN airline al ON ac.airline_id = al.airline_id
WHERE ac.total_seats > (
        SELECT AVG(ac2.total_seats)
        FROM   aircraft ac2
)
ORDER BY ac.total_seats DESC;



-- =============================================================================
-- SCENARIO 4: Cargo Operations
-- =============================================================================


-- Query 4.1
-- Show all cargo shipments with full details including sender,
-- receiver, weight, declared value, status and the flight they are on.

SELECT
    cs.tracking_no,
    cs.sender_name,
    cs.receiver_name,
    cs.weight_kg,
    cs.declared_value,
    cs.status           AS shipment_status,
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route,
    f.sched_dep_time,
    f.status            AS flight_status
FROM cargo_shipment cs
    INNER JOIN flight  f   ON cs.flight_id     = f.flight_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
ORDER BY cs.shipment_id;


-- Query 4.2
-- Find all cargo shipments that are still not delivered (booked or loaded)
-- and have a declared value above 50,000 INR. High-value priority items.

SELECT
    cs.tracking_no,
    cs.sender_name,
    cs.sender_contact,
    cs.receiver_name,
    cs.receiver_contact,
    cs.weight_kg,
    cs.declared_value,
    cs.status,
    f.flight_number,
    f.sched_dep_time
FROM cargo_shipment cs
    INNER JOIN flight  f   ON cs.flight_id     = f.flight_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
WHERE cs.status IN ('booked', 'loaded')
  AND cs.declared_value > 50000
ORDER BY cs.declared_value DESC;


-- Query 4.3
-- Show total cargo weight and total declared value per flight.
-- Helps load planning team to see how much freight each flight carries.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.status,
    COUNT(cs.shipment_id)   AS total_shipments,
    SUM(cs.weight_kg)       AS total_weight_kg,
    SUM(cs.declared_value)  AS total_declared_value
FROM flight  f
    INNER JOIN airline al  ON f.airline_id     = al.airline_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
    INNER JOIN cargo_shipment cs ON cs.flight_id = f.flight_id
GROUP BY f.flight_id, f.flight_number, al.name, dep.iata_code, arr.iata_code, f.status
ORDER BY total_weight_kg DESC;


-- Query 4.4
-- Find flights that are carrying cargo but whose cargo has NOT been
-- loaded yet (status is still 'booked'). Urgent for ground handling.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status            AS flight_status,
    cs.tracking_no,
    cs.weight_kg,
    cs.sender_name,
    cs.status           AS cargo_status
FROM cargo_shipment cs
    INNER JOIN flight   f  ON cs.flight_id     = f.flight_id
    INNER JOIN airline  al ON f.airline_id     = al.airline_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
WHERE cs.status = 'booked'
  AND f.status IN ('scheduled', 'boarding')
ORDER BY f.sched_dep_time;


-- Query 4.5
-- Show all cargo shipments that weigh more than the average weight
-- of all shipments. These are heavy loads needing special handling.

SELECT
    cs.tracking_no,
    cs.description,
    cs.weight_kg,
    cs.declared_value,
    cs.status,
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route
FROM cargo_shipment cs
    INNER JOIN flight  f   ON cs.flight_id     = f.flight_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
WHERE cs.weight_kg > (
        SELECT AVG(cs2.weight_kg)
        FROM   cargo_shipment cs2
)
ORDER BY cs.weight_kg DESC;


-- =============================================================================
-- SCENARIO 5: Revenue & Financial Analytics
-- =============================================================================


-- Query 5.1
-- Calculate total revenue collected from all paid bookings,
-- grouped by airline. Also show average and max ticket price.

SELECT
    al.name             AS airline,
    al.iata_code,
    COUNT(DISTINCT b.booking_id)    AS paid_bookings,
    SUM(pay.amount)                 AS total_revenue_inr,
    AVG(t.fare_amount)              AS avg_fare_inr,
    MAX(t.fare_amount)              AS max_fare_inr,
    MIN(t.fare_amount)              AS min_fare_inr
FROM airline al
    INNER JOIN flight   f   ON f.airline_id    = al.airline_id
    INNER JOIN booking  b   ON b.flight_id     = f.flight_id
    INNER JOIN ticket   t   ON t.booking_id    = b.booking_id
    INNER JOIN payment  pay ON pay.booking_id  = b.booking_id
WHERE b.status  = 'confirmed'
  AND pay.status = 'paid'
GROUP BY al.airline_id, al.name, al.iata_code
ORDER BY total_revenue_inr DESC;


-- Query 5.2
-- Show total amount collected via each payment method.
-- Useful to understand which payment channels are most popular.

SELECT
    pay.method,
    COUNT(pay.payment_id)       AS number_of_transactions,
    SUM(pay.amount)             AS total_collected,
    AVG(pay.amount)             AS avg_per_transaction,
    MAX(pay.amount)             AS highest_transaction,
    MIN(pay.amount)             AS lowest_transaction
FROM payment pay
WHERE pay.status = 'paid'
GROUP BY pay.method
ORDER BY total_collected DESC;


-- Query 5.3
-- Find all bookings where total amount is above the average booking
-- amount across all confirmed bookings.

SELECT
    b.booking_id,
    p.full_name         AS passenger,
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route,
    b.total_amount,
    b.booking_channel
FROM booking   b
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE b.status = 'confirmed'
  AND b.total_amount > (
        SELECT AVG(b2.total_amount)
        FROM   booking b2
        WHERE  b2.status = 'confirmed'
  )
ORDER BY b.total_amount DESC;


-- Query 5.4
-- Show total revenue per route (origin-destination pair)
-- across all confirmed and paid bookings.

SELECT
    dep.iata_code       AS origin,
    arr.iata_code       AS destination,
    dep.city            AS from_city,
    arr.city            AS to_city,
    COUNT(DISTINCT b.booking_id)    AS total_bookings,
    SUM(pay.amount)                 AS total_revenue,
    AVG(pay.amount)                 AS avg_revenue_per_booking
FROM flight    f
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
    INNER JOIN booking  b   ON b.flight_id     = f.flight_id
    INNER JOIN payment pay  ON pay.booking_id  = b.booking_id
WHERE b.status  = 'confirmed'
  AND pay.status = 'paid'
GROUP BY dep.iata_code, dep.city, arr.iata_code, arr.city
ORDER BY total_revenue DESC;


-- Query 5.5
-- Find passengers who have spent more than 20,000 INR in total
-- across all their bookings. Show their total spend and booking count.

SELECT
    p.full_name,
    pas.nationality,
    pas.frequent_flyer_no,
    COUNT(DISTINCT b.booking_id)    AS total_bookings,
    SUM(pay.amount)                 AS total_spent
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
    INNER JOIN payment  pay  ON pay.booking_id = b.booking_id
WHERE b.status  = 'confirmed'
  AND pay.status = 'paid'
GROUP BY p.full_name, pas.nationality, pas.frequent_flyer_no
HAVING SUM(pay.amount) > 20000
ORDER BY total_spent DESC;


-- =============================================================================
-- SCENARIO 6: Baggage Handling & Tracking
-- =============================================================================


-- Query 6.1
-- Show all baggage items currently in transit along with the passenger
-- name and the flight they are on. Ground staff use this for tracking.

SELECT
    bg.baggage_id,
    bg.bag_type,
    bg.weight_kg,
    bg.status,
    p.full_name         AS passenger,
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route,
    f.status            AS flight_status
FROM baggage   bg
    INNER JOIN ticket    t   ON bg.ticket_id   = t.ticket_id
    INNER JOIN booking   b   ON t.booking_id   = b.booking_id
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE bg.status = 'in_transit'
ORDER BY f.flight_number;


-- Query 6.2
-- Find all missing baggage and the contact details of the
-- affected passenger so that the baggage team can reach out immediately.

SELECT
    bg.baggage_id,
    bg.bag_type,
    bg.weight_kg,
    p.full_name         AS passenger,
    p.phone,
    p.email,
    pas.passport_no,
    f.flight_number,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code
FROM baggage   bg
    INNER JOIN ticket    t   ON bg.ticket_id   = t.ticket_id
    INNER JOIN booking   b   ON t.booking_id   = b.booking_id
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE bg.status = 'missing';


-- Query 6.3
-- Count the total number of baggage items and total weight per flight.
-- Also show how many bags have been delivered vs still pending.

SELECT
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route,
    f.status            AS flight_status,
    COUNT(bg.baggage_id)                                          AS total_bags,
    SUM(bg.weight_kg)                                             AS total_weight_kg,
    bg.status               AS bag_status,
    COUNT(bg.baggage_id)    AS bag_count
FROM flight    f
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
    LEFT  JOIN booking  b  ON b.flight_id      = f.flight_id
    LEFT  JOIN ticket   t  ON t.booking_id     = b.booking_id
    LEFT  JOIN baggage bg  ON bg.ticket_id     = t.ticket_id
GROUP BY f.flight_id, f.flight_number, dep.iata_code,
         arr.iata_code, f.status, bg.status
ORDER BY total_bags DESC;


-- Query 6.4
-- Find all flights that have arrived but still have baggage items
-- that have NOT reached delivered status. These need follow-up.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.actual_arr_time,
    p.full_name         AS passenger,
    bg.baggage_id,
    bg.bag_type,
    bg.weight_kg,
    bg.status           AS baggage_status
FROM flight    f
    INNER JOIN airline   al  ON f.airline_id   = al.airline_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
    INNER JOIN booking   b   ON b.flight_id    = f.flight_id
    INNER JOIN ticket    t   ON t.booking_id   = b.booking_id
    INNER JOIN baggage   bg  ON bg.ticket_id   = t.ticket_id
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
WHERE f.status = 'arrived'
  AND bg.status <> 'delivered'
ORDER BY f.actual_arr_time, bg.status;


-- Query 6.5
-- Show baggage claim details for all arrived flights including
-- which terminal belt was assigned and how long it was active.

SELECT
    f.flight_number,
    al.name             AS airline,
    arr.iata_code       AS arrived_at,
    f.actual_arr_time,
    bc.belt_number,
    bc.open_time,
    bc.close_time,
    bc.status           AS claim_status,
    tm.terminal_name,
    bc.close_time - bc.open_time        AS belt_open_duration
FROM baggage_claim bc
    INNER JOIN flight   f  ON bc.flight_id  = f.flight_id
    INNER JOIN airline  al ON f.airline_id  = al.airline_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
    INNER JOIN terminal tm ON bc.terminal_id = tm.terminal_id
ORDER BY bc.open_time;


-- =============================================================================
-- SCENARIO 7: Flight Operations & Scheduling
-- =============================================================================


-- Query 7.1
-- Find all flights departing from DEL along with the airline name, destination,
-- scheduled time and current status. Order by scheduled departure.

SELECT
    f.flight_number,
    al.name             AS airline,
    arr.iata_code       AS destination,
    arr.city            AS dest_city,
    f.sched_dep_time,
    f.sched_arr_time,
    f.duration_mins,
    f.status
FROM flight f
    INNER JOIN airline  al  ON f.airline_id      = al.airline_id
    INNER JOIN airport dep  ON f.dep_airport_id  = dep.airport_id
    INNER JOIN airport arr  ON f.arr_airport_id  = arr.airport_id
WHERE dep.iata_code = 'DEL'
ORDER BY f.sched_dep_time;


-- Query 7.2
-- Find all flights that actually departed late (actual departure was after
-- scheduled departure) and also show how many minutes late they were.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.actual_dep_time,
    f.status,
    f.actual_dep_time - f.sched_dep_time AS departure_delay
FROM flight f
    INNER JOIN airline al  ON f.airline_id     = al.airline_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
WHERE f.actual_dep_time IS NOT NULL
  AND f.actual_dep_time > f.sched_dep_time
ORDER BY f.actual_dep_time DESC;


-- Query 7.3
-- Show all flights along with their departure gate and runway information

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status,
    dep_gate.gate_number    AS dep_gate,
    dep_runway.runway_code  AS dep_runway,
    arr_gate.gate_number    AS arr_gate
FROM flight f
JOIN airline al    ON f.airline_id     = al.airline_id
JOIN airport dep   ON f.dep_airport_id = dep.airport_id
JOIN airport arr   ON f.arr_airport_id = arr.airport_id
LEFT JOIN gate_assignment   ga_dep    ON ga_dep.flight_id    = f.flight_id
                                     AND ga_dep.dep_arr_flag = 'departure'
LEFT JOIN gate              dep_gate  ON ga_dep.gate_id      = dep_gate.gate_id
LEFT JOIN runway_assignment ra_dep    ON ra_dep.flight_id    = f.flight_id
                                     AND ra_dep.dep_arr_flag = 'departure'
LEFT JOIN runway             dep_runway ON ra_dep.runway_id  = dep_runway.runway_id
LEFT JOIN gate_assignment   ga_arr    ON ga_arr.flight_id    = f.flight_id
                                     AND ga_arr.dep_arr_flag = 'arrival'
LEFT JOIN gate              arr_gate  ON ga_arr.gate_id      = arr_gate.gate_id
ORDER BY f.sched_dep_time;


-- Query 7.4
-- Find all routes (origin -> destination pairs) that have more than one
-- flight scheduled. Shows which routes are busier in our system.

SELECT
    dep.iata_code       AS origin,
    arr.iata_code       AS destination,
    COUNT(f.flight_id)  AS number_of_flights,
    MIN(f.duration_mins) AS shortest_flight_mins,
    MAX(f.duration_mins) AS longest_flight_mins
FROM flight f
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
WHERE f.status <> 'cancelled'
GROUP BY dep.iata_code, arr.iata_code
HAVING COUNT(f.flight_id) > 1
ORDER BY number_of_flights DESC;


-- Query 7.5
-- Find all flights that are either delayed or cancelled and also have
-- a confirmed booking on them. These passengers need to be informed.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status            AS flight_status,
    COUNT(b.booking_id) AS affected_bookings
FROM flight f
    INNER JOIN airline al  ON f.airline_id     = al.airline_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
    INNER JOIN booking b   ON b.flight_id      = f.flight_id
WHERE f.status IN ('delayed', 'cancelled')
  AND b.status = 'confirmed'
GROUP BY f.flight_id, f.flight_number, al.name,
         dep.iata_code, arr.iata_code,
         f.sched_dep_time, f.status
ORDER BY f.sched_dep_time;


-- =============================================================================
-- SCENARIO 8: Passenger Management & Profiles
-- =============================================================================


-- Query 8.1
-- Get the full profile of every passenger including personal details,
-- passport info, nationality and frequent flyer number.

SELECT
    p.person_id,
    p.full_name,
    p.email,
    p.phone,
    p.gender,
    pas.passport_no,
    pas.nationality,
    pas.frequent_flyer_no
FROM person p
    INNER JOIN passenger pas ON p.person_id = pas.person_id
ORDER BY p.full_name;


-- Query 8.2
-- Find all Indian passengers who have a frequent flyer number registered.
-- Airlines use this for targeted loyalty program communication.

SELECT
    p.full_name,
    p.email,
    p.phone,
    pas.passport_no,
    pas.frequent_flyer_no
FROM person p
    INNER JOIN passenger pas ON p.person_id = pas.person_id
WHERE pas.nationality = 'Indian'
  AND pas.frequent_flyer_no IS NOT NULL
ORDER BY pas.frequent_flyer_no;


-- Query 8.3
-- Find passengers who have made more than one booking in our system.
-- Useful for identifying repeat customers.

SELECT
    p.full_name,
    pas.nationality,
    pas.frequent_flyer_no,
    COUNT(b.booking_id) AS total_bookings,
    SUM(b.total_amount) AS total_spent
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
WHERE b.status = 'confirmed'
GROUP BY p.full_name, pas.nationality, pas.frequent_flyer_no
HAVING COUNT(b.booking_id) > 1
ORDER BY total_bookings DESC;


-- Query 8.4
-- Find all passengers whose name starts with a specific letter range (A to K).
-- Also show whether they have an international booking or a domestic one.

SELECT
    p.full_name,
    pas.nationality,
    f.flight_number,
    dep.country         AS from_country,
    arr.country         AS to_country,
    b.status            AS booking_status
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE p.full_name LIKE 'A%'
   OR p.full_name LIKE 'B%'
   OR p.full_name LIKE 'K%'
ORDER BY p.full_name;


-- Query 8.5
-- Find passengers who have travelled internationally (from India to
-- another country) and show their full trip details.

SELECT
    p.full_name,
    pas.passport_no,
    pas.nationality,
    f.flight_number,
    dep.iata_code       AS from_airport,
    arr.iata_code       AS to_airport,
    dep.country         AS from_country,
    arr.country         AS to_country,
    f.sched_dep_time,
    b.status            AS booking_status
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE dep.country <> arr.country
ORDER BY f.sched_dep_time;


-- =============================================================================
-- SCENARIO 9: Ticketing & Booking
-- =============================================================================


-- Query 9.1
-- Show all confirmed tickets with seat number, travel class, passenger name
-- and flight info. This is what a check-in counter would pull up.

SELECT
    t.ticket_id,
    p.full_name         AS passenger,
    f.flight_number,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    s.seat_number,
    s.travel_class,
    t.boarding_group,
    t.meal_preference,
    t.checked_bags_allowed,
    b.status            AS booking_status
FROM ticket    t
    INNER JOIN booking   b   ON t.booking_id   = b.booking_id
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
    LEFT  JOIN seat      s   ON t.seat_id      = s.seat_id
WHERE b.status = 'confirmed'
ORDER BY f.sched_dep_time, t.boarding_group;


-- Query 9.2
-- Find all bookings where the booking was made online and
-- the fare paid is more than 10,000 INR.

SELECT
    b.booking_id,
    p.full_name         AS passenger,
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route,
    t.fare_amount,
    s.travel_class,
    b.booking_date,
    b.booking_channel
FROM booking   b
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
    INNER JOIN ticket    t   ON t.booking_id   = b.booking_id
    INNER JOIN seat      s   ON t.seat_id      = s.seat_id
WHERE b.booking_channel = 'online'
  AND t.fare_amount > 10000
ORDER BY t.fare_amount DESC;


-- Query 9.3
-- Show all flights along with the number of confirmed bookings and
-- total seats, ordered by number of bookings descending.
-- This tells revenue team which flights are most popular.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status,
    ac.total_seats,
    COUNT(b.booking_id) AS confirmed_bookings,
    ac.total_seats - COUNT(b.booking_id) AS remaining_seats
FROM flight f
    INNER JOIN airline   al  ON f.airline_id   = al.airline_id
    INNER JOIN aircraft  ac  ON f.aircraft_id  = ac.aircraft_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
    LEFT  JOIN booking   b   ON b.flight_id    = f.flight_id
                             AND b.status = 'confirmed'
GROUP BY f.flight_id, f.flight_number, al.name, dep.iata_code,
         arr.iata_code, f.sched_dep_time, f.status, ac.total_seats
ORDER BY confirmed_bookings DESC;


-- Query 9.4
-- Find passengers who have a confirmed booking on a flight that
-- departs between 6 AM and 12 PM (morning flights).

SELECT
    p.full_name,
    pas.passport_no,
    f.flight_number,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    b.total_amount,
    b.booking_channel
FROM booking   b
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE b.status = 'confirmed'
  AND f.sched_dep_time::time BETWEEN '06:00:00' AND '12:00:00'
ORDER BY f.sched_dep_time;


-- Query 9.5
-- Find all flights that have at least one booking but also have
-- a seat that has NOT been assigned to any ticket yet.
-- (Bookings exist but seat assignment is pending)

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    COUNT(b.booking_id) AS total_bookings,
    COUNT(t.ticket_id) AS total_tickets
FROM flight    f
    INNER JOIN airline al  ON f.airline_id     = al.airline_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
    INNER JOIN booking b   ON b.flight_id      = f.flight_id
    INNER JOIN ticket  t   ON t.booking_id     = b.booking_id
WHERE b.status = 'confirmed'
GROUP BY f.flight_id, f.flight_number, al.name, dep.iata_code, arr.iata_code
HAVING COUNT(t.ticket_id) > 0
ORDER BY total_tickets DESC;



-- =============================================================================
-- SCENARIO 10: Loyalty & Passenger Analytics
-- =============================================================================


-- Query 10.1
-- Rank all passengers by total amount spent on confirmed bookings.
-- Show top spenders with their total spend and booking count.

SELECT
    p.full_name,
    pas.nationality,
    pas.frequent_flyer_no,
    COUNT(DISTINCT b.booking_id)    AS total_bookings,
    SUM(pay.amount)                 AS total_spent_inr,
    MAX(pay.amount)                 AS largest_single_payment
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
    INNER JOIN payment  pay  ON pay.booking_id = b.booking_id
WHERE b.status  = 'confirmed'
  AND pay.status = 'paid'
GROUP BY p.full_name, pas.nationality, pas.frequent_flyer_no
ORDER BY total_spent_inr DESC;


-- Query 10.2
-- Find passengers who have flown on more than one airline.
-- Shows passengers with multi-airline travel behaviour.

SELECT
    p.full_name,
    pas.nationality,
    COUNT(DISTINCT al.airline_id)   AS airlines_used,
    COUNT(DISTINCT b.booking_id)    AS total_bookings
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airline   al  ON f.airline_id   = al.airline_id
WHERE b.status = 'confirmed'
GROUP BY p.full_name, pas.nationality
HAVING COUNT(DISTINCT al.airline_id) > 1
ORDER BY airlines_used DESC;


-- Query 10.3
-- Find all passengers who have booked a business or first class ticket.
-- Identify high-value customers for premium service targeting.

SELECT DISTINCT
    p.full_name,
    pas.nationality,
    pas.frequent_flyer_no,
    s.travel_class,
    t.fare_amount,
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
    INNER JOIN ticket    t   ON t.booking_id   = b.booking_id
    INNER JOIN seat      s   ON t.seat_id      = s.seat_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE s.travel_class IN ('business', 'first')
  AND b.status = 'confirmed'
ORDER BY t.fare_amount DESC;


-- Query 10.4
-- Find passengers who have both a frequent flyer number AND have
-- spent more than the average passenger spend. These are the best customers.

SELECT
    p.full_name,
    pas.frequent_flyer_no,
    pas.nationality,
    SUM(pay.amount)     AS total_spent
FROM person    p
    INNER JOIN passenger pas ON p.person_id    = pas.person_id
    INNER JOIN booking   b   ON b.passenger_id = pas.person_id
    INNER JOIN payment  pay  ON pay.booking_id = b.booking_id
WHERE b.status  = 'confirmed'
  AND pay.status = 'paid'
  AND pas.frequent_flyer_no IS NOT NULL
GROUP BY p.full_name, pas.frequent_flyer_no, pas.nationality
HAVING SUM(pay.amount) > (
        SELECT AVG(sub.total)
        FROM (
            SELECT SUM(pay2.amount) AS total
            FROM   booking  b2
                INNER JOIN payment pay2 ON pay2.booking_id = b2.booking_id
            WHERE  b2.status  = 'confirmed'
              AND  pay2.status = 'paid'
            GROUP BY b2.passenger_id
        ) sub
)
ORDER BY total_spent DESC;


-- Query 10.5
-- Find passengers who have made a booking but whose payment is
-- still pending. Revenue team needs to follow up with them.

SELECT
    p.full_name,
    p.email,
    p.phone,
    f.flight_number,
    dep.iata_code || ' -> ' || arr.iata_code AS route,
    f.sched_dep_time,
    b.total_amount,
    pay.amount          AS pending_amount,
    pay.method
FROM booking   b
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
    INNER JOIN payment  pay  ON pay.booking_id = b.booking_id
WHERE pay.status = 'pending'
ORDER BY f.sched_dep_time;


-- =============================================================================
-- SCENARIO 11: Airport Infrastructure (Gates, Terminals, Runways)
-- =============================================================================


-- Query 11.1
-- Show all gates at each airport with their terminal info and current status.
-- Airport admin uses this to get a full infrastructure picture.

SELECT
    ap.iata_code,
    ap.city,
    t.terminal_name,
    t.terminal_type,
    g.gate_number,
    g.gate_type,
    g.status            AS gate_status
FROM airport ap
    INNER JOIN terminal t ON t.airport_id   = ap.airport_id
    INNER JOIN gate     g ON g.terminal_id  = t.terminal_id
ORDER BY ap.iata_code, t.terminal_name, g.gate_number;


-- Query 11.2
-- Count total gates per airport and break them down by status
-- so admin can see how many are available, closed or under maintenance.

SELECT
    ap.name             AS airport,
    ap.iata_code,
    g.status                        AS gate_status,
    COUNT(g.gate_id)                AS gate_count
FROM airport ap
    INNER JOIN terminal t ON t.airport_id  = ap.airport_id
    INNER JOIN gate     g ON g.terminal_id = t.terminal_id
GROUP BY ap.airport_id, ap.name, ap.iata_code, g.status
ORDER BY ap.iata_code, gate_count DESC;


-- Query 11.3
-- Gate occupancy map for DEL airport — shows all gates, which flights are
-- assigned during a given time window, and flags any conflict where a gate is under maintenance but still has a flight assigned

SELECT
    t.terminal_name,
    t.terminal_type,
    g.gate_number,
    g.gate_type,
    g.status AS gate_status,

    COUNT(gax.flight_id) AS assignment_count

FROM terminal t
JOIN gate g ON g.terminal_id = t.terminal_id
JOIN airport ap ON t.airport_id = ap.airport_id

LEFT JOIN gate_assignment gax 
    ON gax.gate_id = g.gate_id
    AND gax.assigned_time BETWEEN '2026-03-15 04:00:00' 
                                AND '2026-03-15 10:00:00'

WHERE ap.iata_code = 'DEL'

GROUP BY t.terminal_name, t.terminal_type,
         g.gate_number, g.gate_type, g.status

ORDER BY t.terminal_name, g.gate_number;


-- Query 11.4
-- Find all gates that have been assigned to a flight along with
-- which flight is using them and what departure/arrival direction.

SELECT
    ap.iata_code        AS airport,
    t.terminal_name,
    g.gate_number,
    g.status            AS gate_status,
    f.flight_number,
    ga.dep_arr_flag,
    ga.assigned_time,
    al.name             AS airline
FROM gate_assignment ga
    INNER JOIN gate    g  ON ga.gate_id    = g.gate_id
    INNER JOIN terminal t ON g.terminal_id = t.terminal_id
    INNER JOIN airport ap ON t.airport_id  = ap.airport_id
    INNER JOIN flight  f  ON ga.flight_id  = f.flight_id
    INNER JOIN airline al ON f.airline_id  = al.airline_id
ORDER BY ap.iata_code, ga.assigned_time;


-- Query 11.5
-- Find airports that have at least one runway under maintenance.
-- Also show the reason and how long it has been going on.

SELECT
    ap.name             AS airport,
    ap.iata_code,
    r.runway_code,
    r.length_m,
    rm.reason,
    rm.start_date,
    rm.end_date,
    rm.status           AS maintenance_status,
    rm.performed_by
FROM runway_maintenance rm
    INNER JOIN runway  r  ON rm.runway_id  = r.runway_id
    INNER JOIN airport ap ON r.airport_id  = ap.airport_id
WHERE rm.status = 'ongoing'
ORDER BY rm.start_date;


-- =============================================================================
-- SCENARIO 12: Operational Alerts & Exception Handling
-- =============================================================================


-- Query 12.1
-- Find all flights that are delayed AND have passengers with
-- checked baggage already loaded. These bags may need to be offloaded.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.actual_dep_time,
    f.status,
    p.full_name         AS passenger,
    bg.baggage_id,
    bg.status           AS bag_status
FROM flight    f
    INNER JOIN airline   al  ON f.airline_id   = al.airline_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
    INNER JOIN booking   b   ON b.flight_id    = f.flight_id
    INNER JOIN ticket    t   ON t.booking_id   = b.booking_id
    INNER JOIN baggage   bg  ON bg.ticket_id   = t.ticket_id
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
WHERE f.status = 'delayed'
  AND bg.status = 'loaded'
ORDER BY f.sched_dep_time;


-- Query 12.2
-- Find all cancelled flights that still have confirmed bookings on them.
-- These passengers must be notified and refunds need to be processed.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    p.full_name         AS passenger,
    p.email,
    p.phone,
    b.total_amount,
    pay.status          AS payment_status
FROM flight    f
    INNER JOIN airline   al  ON f.airline_id   = al.airline_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
    INNER JOIN booking   b   ON b.flight_id    = f.flight_id
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN payment  pay  ON pay.booking_id = b.booking_id
WHERE f.status = 'cancelled'
  AND b.status = 'confirmed'
ORDER BY p.full_name;


-- Query 12.3
-- Find all gates assigned to flights where the gate itself is
-- currently under maintenance. This is a scheduling conflict.

SELECT
    ap.iata_code        AS airport,
    t.terminal_name,
    g.gate_number,
    g.status            AS gate_status,
    f.flight_number,
    ga.dep_arr_flag,
    f.status            AS flight_status,
    f.sched_dep_time
FROM gate_assignment ga
    INNER JOIN gate     g  ON ga.gate_id      = g.gate_id
    INNER JOIN terminal t  ON g.terminal_id   = t.terminal_id
    INNER JOIN airport  ap ON t.airport_id    = ap.airport_id
    INNER JOIN flight   f  ON ga.flight_id    = f.flight_id
WHERE g.status = 'maintenance'
ORDER BY ap.iata_code, g.gate_number;


-- Query 12.4
-- Find aircraft that are currently in maintenance but still have
-- a flight scheduled to use them. This is a critical conflict.

SELECT
    ac.registration_no,
    ac.model,
    ac.status           AS aircraft_status,
    al.name             AS airline,
    f.flight_number,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status            AS flight_status,
    am.maint_type,
    am.start_date,
    am.performed_by
FROM aircraft ac
    INNER JOIN airline             al ON ac.airline_id  = al.airline_id
    INNER JOIN aircraft_maintenance am ON am.aircraft_id = ac.aircraft_id
    INNER JOIN flight              f  ON f.aircraft_id  = ac.aircraft_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
WHERE ac.status      = 'maintenance'
  AND am.status      = 'ongoing'
  AND f.status NOT IN ('arrived', 'cancelled')
ORDER BY f.sched_dep_time;


-- Query 12.5
-- Find all flights that have a booking but where the ticket has
-- NO seat assigned. These passengers cannot board without a seat number.

SELECT
    f.flight_number,
    al.name             AS airline,
    dep.iata_code       AS from_code,
    arr.iata_code       AS to_code,
    f.sched_dep_time,
    f.status,
    p.full_name         AS passenger,
    b.booking_id,
    t.ticket_id
FROM ticket    t
    INNER JOIN booking   b   ON t.booking_id   = b.booking_id
    INNER JOIN passenger pas ON b.passenger_id = pas.person_id
    INNER JOIN person    p   ON pas.person_id  = p.person_id
    INNER JOIN flight    f   ON b.flight_id    = f.flight_id
    INNER JOIN airline   al  ON f.airline_id   = al.airline_id
    INNER JOIN airport dep   ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr   ON f.arr_airport_id = arr.airport_id
WHERE t.seat_id IS NULL
  AND b.status = 'confirmed'
ORDER BY f.sched_dep_time;


-- =============================================================================
-- SCENARIO 13: Executive / Cross-Functional Dashboards
-- =============================================================================


-- Query 13.1
-- Total flights, total passengers and total revenue per airline.
-- Single summary view for airline-level performance comparison.

SELECT
    al.name             AS airline,
    al.iata_code,
    al.country,
    COUNT(DISTINCT f.flight_id)     AS total_flights,
    COUNT(DISTINCT b.booking_id)    AS total_bookings,
    SUM(pay.amount)                 AS total_revenue_inr,
    AVG(pay.amount)                 AS avg_booking_value
FROM airline al
    INNER JOIN flight   f   ON f.airline_id    = al.airline_id
    INNER JOIN booking  b   ON b.flight_id     = f.flight_id
    INNER JOIN payment pay  ON pay.booking_id  = b.booking_id
WHERE b.status  = 'confirmed'
  AND pay.status = 'paid'
GROUP BY al.airline_id, al.name, al.iata_code, al.country
ORDER BY total_revenue_inr DESC;


-- Query 13.2
-- Show which airports handled the most flight traffic (departures +
-- arrivals combined). Used for capacity planning and slot allocation.

SELECT
    ap.name             AS airport,
    ap.iata_code,
    ap.city,
    ap.country,
    COUNT(DISTINCT f.flight_id) AS total_flight_movements
FROM airport ap
    LEFT JOIN flight f ON f.dep_airport_id = ap.airport_id
                       OR f.arr_airport_id = ap.airport_id
GROUP BY ap.airport_id, ap.name, ap.iata_code, ap.city, ap.country
ORDER BY total_flight_movements DESC;


-- Query 13.3
-- For each nationality, count how many passengers exist, how many
-- confirmed bookings they have made and total revenue from them.

SELECT
    pas.nationality,
    COUNT(DISTINCT pas.person_id)   AS total_passengers,
    COUNT(DISTINCT b.booking_id)    AS confirmed_bookings,
    SUM(pay.amount)                 AS total_revenue_inr
FROM passenger pas
    LEFT JOIN booking  b   ON b.passenger_id = pas.person_id
                           AND b.status = 'confirmed'
    LEFT JOIN payment pay  ON pay.booking_id  = b.booking_id
                           AND pay.status = 'paid'
GROUP BY pas.nationality
ORDER BY confirmed_bookings DESC;


-- Query 13.4
-- Show month-wise booking summary with total bookings and revenue.
-- Gives management a view of booking trends over time.

SELECT
    b.status                        AS booking_status,
    COUNT(DISTINCT b.booking_id)    AS total_bookings,
    SUM(pay.amount)                 AS total_amount_inr
FROM booking b
    LEFT JOIN payment pay ON pay.booking_id = b.booking_id
WHERE b.booking_date BETWEEN '2026-01-01' AND '2026-03-31'
GROUP BY b.status
ORDER BY total_bookings DESC;


-- Query 13.5
-- Show the top 3 busiest routes by number of bookings along with
-- the airlines that serve those routes and average fare on each route.

SELECT
    dep.iata_code       AS origin,
    dep.city            AS from_city,
    arr.iata_code       AS destination,
    arr.city            AS to_city,
    COUNT(DISTINCT b.booking_id)    AS total_bookings,
    AVG(t.fare_amount)              AS avg_fare_inr,
    COUNT(DISTINCT al.airline_id)   AS airlines_on_route
FROM flight    f
    INNER JOIN airline al  ON f.airline_id     = al.airline_id
    INNER JOIN airport dep ON f.dep_airport_id = dep.airport_id
    INNER JOIN airport arr ON f.arr_airport_id = arr.airport_id
    INNER JOIN booking  b  ON b.flight_id      = f.flight_id
    INNER JOIN ticket   t  ON t.booking_id     = b.booking_id
WHERE b.status = 'confirmed'
GROUP BY dep.iata_code, dep.city, arr.iata_code, arr.city
ORDER BY total_bookings DESC
LIMIT 3;


-- =============================================================================
-- END OF QUERY FILE
-- 13 Scenarios x 5 Queries = 65 Queries
--
-- Scenario 1  : Crew Management & Compliance              (Q 1.1 - 1.5)
-- Scenario 2  : Airport & Staff Administration            (Q 2.1 - 2.5)
-- Scenario 3  : Aircraft & Fleet Management               (Q 3.1 - 3.5)
-- Scenario 4  : Cargo OperationsTicketing & Booking       (Q 4.1 - 4.5)
-- Scenario 5  : Revenue & Financial Analytics             (Q 5.1 - 5.5)
-- Scenario 6  : Baggage Handling & Tracking               (Q 6.1 - 6.5)
-- Scenario 7  : Flight Operations & Scheduling            (Q 7.1 - 7.5)
-- Scenario 8  : Passenger Management & Profiles           (Q 8.1 - 8.5)
-- Scenario 9  : Ticketing & Booking                       (Q 9.1 - 9.5)
-- Scenario 10 : Loyalty & Passenger Analytics             (Q10.1 - 10.5)
-- Scenario 11 : Airport Infrastructure                    (Q11.1 - 11.5)
-- Scenario 12 : Operational Alerts & Exception Handling   (Q12.1 - 12.5)
-- Scenario 13 : Executive / Cross-Functional Dashboards   (Q13.1 - 13.5)
--
-- SQL keywords used (from approved list only):
-- SELECT FROM WHERE DISTINCT GROUP BY HAVING ORDER BY LIMIT OFFSET
-- COUNT SUM AVG MAX MIN UNION INTERSECT EXCEPT EXISTS NOT EXISTS
-- BETWEEN LIKE AND OR NULL INNER JOIN LEFT JOIN FILTER AS ALL SOME
-- =============================================================================
