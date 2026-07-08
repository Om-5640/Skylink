Course       : IT214 - Database Management Systems
University   : Dhirubhai Ambani University (DA-IICT)
Semester     : Winter 2026
Project      : SkyLink - Airport Management System


Project Team:
  Jhanvi Barot - 202401076
  Om Pandya - 202401136
  Het Lathiya - 202401104
  Rushiraj Navar - 202401127



SET search_path TO aerovault;

-- =============================================================================
-- 1. AIRPORTS  (5 airports)
-- =============================================================================
INSERT INTO airport (name, city, country, iata_code, icao_code, timezone, elevation_ft) VALUES
  ('Indira Gandhi International Airport',  'New Delhi',  'India',          'DEL', 'VIDP', 'Asia/Kolkata',   777),
  ('Chhatrapati Shivaji Maharaj International Airport', 'Mumbai', 'India', 'BOM', 'VABB', 'Asia/Kolkata',    37),
  ('Kempegowda International Airport',     'Bengaluru',  'India',          'BLR', 'VOBL', 'Asia/Kolkata',  3000),
  ('Dubai International Airport',          'Dubai',      'UAE',            'DXB', 'OMDB', 'Asia/Dubai',       34),
  ('Heathrow Airport',                     'London',     'United Kingdom', 'LHR', 'EGLL', 'Europe/London',    83);

-- =============================================================================
-- 2. TERMINALS  (2 per airport = 10 terminals)
-- =============================================================================
INSERT INTO terminal (terminal_name, terminal_type, no_of_floors, no_of_gates, airport_id) VALUES
  ('Terminal 1', 'domestic',      2, 20, 1),   -- DEL T1
  ('Terminal 3', 'international', 4, 40, 1),   -- DEL T3
  ('Terminal 1', 'both',          3, 18, 2),   -- BOM T1
  ('Terminal 2', 'international', 2, 22, 2),   -- BOM T2
  ('Terminal 1', 'domestic',      2, 14, 3),   -- BLR T1
  ('Terminal 2', 'international', 3, 20, 3),   -- BLR T2
  ('Terminal 1', 'international', 4, 50, 4),   -- DXB T1
  ('Terminal 3', 'international', 5, 60, 4),   -- DXB T3
  ('Terminal 2', 'international', 5, 55, 5),   -- LHR T2
  ('Terminal 5', 'international', 6, 60, 5);   -- LHR T5

-- =============================================================================
-- 3. GATES  (4 per terminal = 40 gates)
-- =============================================================================
INSERT INTO gate (gate_number, gate_type, status, terminal_id) VALUES
  -- DEL T1 (terminal_id=1)
  ('A1', 'domestic', 'open', 1), ('A2', 'domestic', 'open', 1),
  ('A3', 'domestic', 'maintenance', 1), ('A4', 'domestic', 'open', 1),
  -- DEL T3 (terminal_id=2)
  ('B1', 'international', 'open', 2), ('B2', 'international', 'open', 2),
  ('B3', 'international', 'closed', 2), ('B4', 'international', 'open', 2),
  -- BOM T1 (terminal_id=3)
  ('C1', 'domestic', 'open', 3), ('C2', 'domestic', 'open', 3),
  ('C3', 'international', 'open', 3), ('C4', 'international', 'open', 3),
  -- BOM T2 (terminal_id=4)
  ('D1', 'international', 'open', 4), ('D2', 'international', 'open', 4),
  ('D3', 'international', 'open', 4), ('D4', 'international', 'maintenance', 4),
  -- BLR T1 (terminal_id=5)
  ('E1', 'domestic', 'open', 5), ('E2', 'domestic', 'open', 5),
  ('E3', 'domestic', 'open', 5), ('E4', 'domestic', 'closed', 5),
  -- BLR T2 (terminal_id=6)
  ('F1', 'international', 'open', 6), ('F2', 'international', 'open', 6),
  ('F3', 'international', 'open', 6), ('F4', 'international', 'open', 6),
  -- DXB T1 (terminal_id=7)
  ('G1', 'international', 'open', 7), ('G2', 'international', 'open', 7),
  ('G3', 'international', 'open', 7), ('G4', 'international', 'open', 7),
  -- DXB T3 (terminal_id=8)
  ('H1', 'international', 'open', 8), ('H2', 'international', 'open', 8),
  ('H3', 'international', 'open', 8), ('H4', 'international', 'maintenance', 8),
  -- LHR T2 (terminal_id=9)
  ('J1', 'international', 'open', 9), ('J2', 'international', 'open', 9),
  ('J3', 'international', 'open', 9), ('J4', 'international', 'open', 9),
  -- LHR T5 (terminal_id=10)
  ('K1', 'international', 'open', 10), ('K2', 'international', 'open', 10),
  ('K3', 'international', 'open', 10), ('K4', 'international', 'closed', 10);

-- =============================================================================
-- 4. RUNWAYS  (2 per airport = 10 runways)
-- =============================================================================
INSERT INTO runway (runway_code, length_m, width_m, surface_type, status, airport_id) VALUES
  ('DEL-09L', 3810.00, 60.00, 'Asphalt', 'active',      1),
  ('DEL-27R', 4430.00, 60.00, 'Asphalt', 'active',      1),
  ('BOM-09',  3444.60, 45.00, 'Asphalt', 'active',      2),
  ('BOM-27',  2990.00, 45.00, 'Asphalt', 'maintenance', 2),
  ('BLR-09L', 4000.00, 60.00, 'Concrete','active',      3),
  ('BLR-27R', 3925.00, 60.00, 'Concrete','active',      3),
  ('DXB-12L', 4000.00, 65.00, 'Asphalt', 'active',      4),
  ('DXB-30R', 4000.00, 65.00, 'Asphalt', 'active',      4),
  ('LHR-09L', 3902.00, 50.00, 'Asphalt', 'active',      5),
  ('LHR-27R', 3658.00, 50.00, 'Asphalt', 'active',      5);

-- =============================================================================
-- 5. AIRLINES  (3 airlines)
-- =============================================================================
INSERT INTO airline (name, iata_code, icao_code, country, contact_email, contact_phone, founded_year) VALUES
  ('Air India',  'AI', 'AIC', 'India',          'support@airindia.in',    '+911242641407', 1932),
  ('IndiGo',     '6E', 'IGO', 'India',          'care@goindigo.in',       '+911244973838', 2006),
  ('Emirates',   'EK', 'UAE', 'UAE',            'feedback@emirates.com',  '+97143030000',  1985);

-- =============================================================================
-- 6. AIRCRAFT  (2 per airline = 6 aircraft)
-- =============================================================================
INSERT INTO aircraft (registration_no, model, manufacturer, total_seats, year_manufactured, status, airline_id) VALUES
  ('VT-ANS', 'Boeing 787-8',    'Boeing',   256, 2018, 'active',      1),  -- Air India
  ('VT-ALP', 'Boeing 777-300ER','Boeing',   342, 2015, 'active',      1),  -- Air India
  ('VT-IZA', 'Airbus A320neo',  'Airbus',   186, 2020, 'active',      2),  -- IndiGo
  ('VT-IZB', 'Airbus A321neo',  'Airbus',   232, 2021, 'maintenance', 2),  -- IndiGo
  ('A6-ENA', 'Airbus A380-800', 'Airbus',   615, 2016, 'active',      3),  -- Emirates
  ('A6-ENB', 'Boeing 777-300ER','Boeing',   427, 2014, 'active',      3);  -- Emirates

-- =============================================================================
-- 7. SEATS  (select seats for queries — 12 per aircraft = 72 seats)
-- =============================================================================
-- Aircraft 1: VT-ANS (Boeing 787-8, 256 seats) — 12 representative seats
INSERT INTO seat (seat_number, travel_class, is_window, is_aisle, aircraft_id) VALUES
  ('1A','first',    TRUE, FALSE, 1), ('1C','first',    FALSE,TRUE,  1),
  ('10A','business',TRUE, FALSE, 1), ('10C','business',FALSE,TRUE,  1),
  ('20A','economy', TRUE, FALSE, 1), ('20B','economy', FALSE,FALSE, 1),
  ('20C','economy', FALSE,TRUE,  1), ('21A','economy', TRUE, FALSE, 1),
  ('21B','economy', FALSE,FALSE, 1), ('21C','economy', FALSE,TRUE,  1),
  ('30A','economy', TRUE, FALSE, 1), ('30B','economy', FALSE,FALSE, 1);

-- Aircraft 2: VT-ALP (Boeing 777-300ER)
INSERT INTO seat (seat_number, travel_class, is_window, is_aisle, aircraft_id) VALUES
  ('1A','first',    TRUE, FALSE, 2), ('1C','first',    FALSE,TRUE,  2),
  ('10A','business',TRUE, FALSE, 2), ('10D','business',FALSE,TRUE,  2),
  ('25A','economy', TRUE, FALSE, 2), ('25B','economy', FALSE,FALSE, 2),
  ('25C','economy', FALSE,TRUE,  2), ('26A','economy', TRUE, FALSE, 2),
  ('26B','economy', FALSE,FALSE, 2), ('26C','economy', FALSE,TRUE,  2),
  ('35A','economy', TRUE, FALSE, 2), ('35B','economy', FALSE,FALSE, 2);

-- Aircraft 3: VT-IZA (A320neo)
INSERT INTO seat (seat_number, travel_class, is_window, is_aisle, aircraft_id) VALUES
  ('1A','business', TRUE, FALSE, 3), ('1C','business', FALSE,TRUE,  3),
  ('5A','economy',  TRUE, FALSE, 3), ('5B','economy',  FALSE,FALSE, 3),
  ('5C','economy',  FALSE,TRUE,  3), ('6A','economy',  TRUE, FALSE, 3),
  ('6B','economy',  FALSE,FALSE, 3), ('6C','economy',  FALSE,TRUE,  3),
  ('15A','economy', TRUE, FALSE, 3), ('15B','economy', FALSE,FALSE, 3),
  ('15C','economy', FALSE,TRUE,  3), ('16A','economy', TRUE, FALSE, 3);

-- Aircraft 4: VT-IZB (A321neo) — in maintenance, still has seats
INSERT INTO seat (seat_number, travel_class, is_window, is_aisle, aircraft_id) VALUES
  ('1A','business', TRUE, FALSE, 4), ('1C','business', FALSE,TRUE,  4),
  ('10A','economy', TRUE, FALSE, 4), ('10B','economy', FALSE,FALSE, 4),
  ('10C','economy', FALSE,TRUE,  4), ('11A','economy', TRUE, FALSE, 4),
  ('11B','economy', FALSE,FALSE, 4), ('11C','economy', FALSE,TRUE,  4),
  ('20A','economy', TRUE, FALSE, 4), ('20B','economy', FALSE,FALSE, 4),
  ('20C','economy', FALSE,TRUE,  4), ('21A','economy', TRUE, FALSE, 4);

-- Aircraft 5: A6-ENA (A380)
INSERT INTO seat (seat_number, travel_class, is_window, is_aisle, aircraft_id) VALUES
  ('1A','first',    TRUE, FALSE, 5), ('1C','first',    FALSE,TRUE,  5),
  ('2A','first',    TRUE, FALSE, 5), ('2C','first',    FALSE,TRUE,  5),
  ('10A','business',TRUE, FALSE, 5), ('10D','business',FALSE,TRUE,  5),
  ('30A','economy', TRUE, FALSE, 5), ('30B','economy', FALSE,FALSE, 5),
  ('30C','economy', FALSE,TRUE,  5), ('31A','economy', TRUE, FALSE, 5),
  ('31B','economy', FALSE,FALSE, 5), ('31C','economy', FALSE,TRUE,  5);

-- Aircraft 6: A6-ENB (Boeing 777)
INSERT INTO seat (seat_number, travel_class, is_window, is_aisle, aircraft_id) VALUES
  ('1A','first',    TRUE, FALSE, 6), ('1C','first',    FALSE,TRUE,  6),
  ('10A','business',TRUE, FALSE, 6), ('10D','business',FALSE,TRUE,  6),
  ('25A','economy', TRUE, FALSE, 6), ('25B','economy', FALSE,FALSE, 6),
  ('25C','economy', FALSE,TRUE,  6), ('26A','economy', TRUE, FALSE, 6),
  ('26B','economy', FALSE,FALSE, 6), ('26C','economy', FALSE,TRUE,  6),
  ('35A','economy', TRUE, FALSE, 6), ('35B','economy', FALSE,FALSE, 6);

-- =============================================================================
-- 8. AIRLINE_AIRPORT  (OPERATES_AT junction)
-- =============================================================================
INSERT INTO airline_airport (airline_id, airport_id, start_date, status) VALUES
  (1, 1, '1946-08-15', 'active'),  -- Air India at DEL
  (1, 2, '1960-01-01', 'active'),  -- Air India at BOM
  (1, 3, '1995-05-10', 'active'),  -- Air India at BLR
  (1, 4, '2000-03-01', 'active'),  -- Air India at DXB
  (1, 5, '1971-01-01', 'active'),  -- Air India at LHR
  (2, 1, '2006-08-04', 'active'),  -- IndiGo at DEL
  (2, 2, '2006-08-04', 'active'),  -- IndiGo at BOM
  (2, 3, '2008-01-01', 'active'),  -- IndiGo at BLR
  (3, 1, '2000-07-01', 'active'),  -- Emirates at DEL
  (3, 4, '1985-10-25', 'active'),  -- Emirates at DXB (hub)
  (3, 5, '1987-01-01', 'active');  -- Emirates at LHR

-- =============================================================================
-- 9. FLIGHTS  (10 flights covering different routes and statuses)
-- =============================================================================
INSERT INTO flight (flight_number, sched_dep_time, sched_arr_time,
                    actual_dep_time, actual_arr_time,
                    status, duration_mins, airline_id, aircraft_id,
                    dep_airport_id, arr_airport_id) VALUES
  -- AI-101: DEL -> BOM, departed on time
  ('AI-101', '2026-03-15 06:00:00', '2026-03-15 08:10:00',
             '2026-03-15 06:05:00', '2026-03-15 08:15:00',
             'arrived', 130, 1, 1, 1, 2),
  -- AI-202: BOM -> LHR, currently departed
  ('AI-202', '2026-03-15 14:00:00', '2026-03-15 20:30:00',
             '2026-03-15 14:20:00', NULL,
             'departed', 390, 1, 2, 2, 5),
  -- 6E-301: DEL -> BLR, scheduled
  ('6E-301', '2026-03-16 07:30:00', '2026-03-16 10:00:00',
             NULL, NULL,
             'scheduled', 150, 2, 3, 1, 3),
  -- 6E-402: BLR -> BOM, delayed
  ('6E-402', '2026-03-16 11:00:00', '2026-03-16 12:30:00',
             '2026-03-16 12:15:00', NULL,
             'delayed', 90, 2, 3, 3, 2),
  -- EK-501: DXB -> DEL, arrived
  ('EK-501', '2026-03-15 02:00:00', '2026-03-15 07:30:00',
             '2026-03-15 02:05:00', '2026-03-15 07:45:00',
             'arrived', 330, 3, 5, 4, 1),
  -- EK-602: DEL -> DXB, boarding
  ('EK-602', '2026-03-15 23:00:00', '2026-03-16 01:30:00',
             NULL, NULL,
             'boarding', 150, 3, 6, 1, 4),
  -- AI-305: DEL -> DXB, cancelled
  ('AI-305', '2026-03-16 09:00:00', '2026-03-16 12:00:00',
             NULL, NULL,
             'cancelled', 180, 1, 1, 1, 4),
  -- 6E-511: BOM -> DEL, arrived
  ('6E-511', '2026-03-15 09:00:00', '2026-03-15 11:00:00',
             '2026-03-15 09:10:00', '2026-03-15 11:05:00',
             'arrived', 120, 2, 3, 2, 1),
  -- EK-701: LHR -> DXB, scheduled
  ('EK-701', '2026-03-17 08:00:00', '2026-03-17 19:00:00',
             NULL, NULL,
             'scheduled', 420, 3, 5, 5, 4),
  -- AI-800: BLR -> DEL, scheduled
  ('AI-800', '2026-03-17 06:00:00', '2026-03-17 08:30:00',
             NULL, NULL,
             'scheduled', 150, 1, 1, 3, 1);

-- =============================================================================
-- 10. GATE ASSIGNMENTS
-- =============================================================================
INSERT INTO gate_assignment (flight_id, gate_id, dep_arr_flag, assigned_time) VALUES
  -- AI-101: departed DEL gate A1, arrived BOM gate C1
  (1, 1,  'departure', '2026-03-15 05:00:00'),
  (1, 9,  'arrival',   '2026-03-15 07:50:00'),
  -- AI-202: departed BOM gate C3, arriving LHR gate J1
  (2, 11, 'departure', '2026-03-15 13:00:00'),
  (2, 33, 'arrival',   '2026-03-15 19:30:00'),
  -- 6E-301: departing DEL gate A2
  (3, 2,  'departure', '2026-03-16 06:30:00'),
  (3, 19, 'arrival',   '2026-03-16 09:30:00'),
  -- 6E-402: departing BLR gate F1, arriving BOM gate C2
  (4, 21, 'departure', '2026-03-16 10:00:00'),
  (4, 10, 'arrival',   '2026-03-16 12:00:00'),
  -- EK-501: departed DXB gate G1, arrived DEL gate B1
  (5, 25, 'departure', '2026-03-15 01:00:00'),
  (5, 5,  'arrival',   '2026-03-15 07:00:00'),
  -- EK-602: departing DEL gate B2
  (6, 6,  'departure', '2026-03-15 22:00:00'),
  (6, 26, 'arrival',   '2026-03-16 01:00:00'),
  -- 6E-511: departed BOM gate C2, arrived DEL gate A4
  (8, 10, 'departure', '2026-03-15 08:00:00'),
  (8, 4,  'arrival',   '2026-03-15 10:45:00');

-- =============================================================================
-- 11. RUNWAY ASSIGNMENTS
-- =============================================================================
INSERT INTO runway_assignment (flight_id, runway_id, dep_arr_flag, assigned_time) VALUES
  (1, 1,  'departure', '2026-03-15 05:55:00'),   -- AI-101 dep DEL-09L
  (1, 3,  'arrival',   '2026-03-15 08:00:00'),   -- AI-101 arr BOM-09
  (2, 3,  'departure', '2026-03-15 13:55:00'),   -- AI-202 dep BOM-09
  (2, 9,  'arrival',   '2026-03-15 20:15:00'),   -- AI-202 arr LHR-09L
  (3, 1,  'departure', '2026-03-16 07:25:00'),   -- 6E-301 dep DEL-09L
  (3, 5,  'arrival',   '2026-03-16 09:50:00'),   -- 6E-301 arr BLR-09L
  (4, 5,  'departure', '2026-03-16 12:10:00'),   -- 6E-402 dep BLR-09L
  (4, 3,  'arrival',   '2026-03-16 12:20:00'),   -- 6E-402 arr BOM-09
  (5, 7,  'departure', '2026-03-15 01:55:00'),   -- EK-501 dep DXB-12L
  (5, 2,  'arrival',   '2026-03-15 07:35:00'),   -- EK-501 arr DEL-27R
  (6, 2,  'departure', '2026-03-15 22:55:00'),   -- EK-602 dep DEL-27R
  (6, 7,  'arrival',   '2026-03-16 01:20:00'),   -- EK-602 arr DXB-12L
  (8, 3,  'departure', '2026-03-15 08:55:00'),   -- 6E-511 dep BOM-09
  (8, 2,  'arrival',   '2026-03-15 10:50:00');   -- 6E-511 arr DEL-27R

-- =============================================================================
-- 12. PERSONS — PASSENGERS (10 passengers)
-- =============================================================================
INSERT INTO person (full_name, dob, gender, phone, email, address) VALUES
  ('Aarav Sharma',      '1990-05-14', 'male',   '+919876543210', 'aarav.sharma@gmail.com',   'A-12, vasant Kunj, New Delhi'),
  ('Priya Nair',        '1985-11-22', 'female', '+919123456789', 'priya.nair@gmail.com',     '24 Marine drive, Mumbai'),
  ('Rohan Mehta',       '1998-03-07', 'male',   '+919988776655', 'rohan.mehta@outlook.com',  '56 MG Road, bengaluru'),
  ('Sneha Iyer',        '2000-07-30', 'female', '+919765432100', 'sneha.iyer@yahoo.com',     '10 Anna Nagar, Chennai'),
  ('Karan Verma',       '1975-12-01', 'male',   '+919654321098', 'karan.verma@gmail.com',    '88 Sector 21, chandigarh'),
  ('Ananya Bose',       '1993-09-15', 'female', '+919543210987', 'ananya.bose@gmail.com',    '14 Park Street, Kolkata'),
  ('Mohammed Al-Rashid','1980-04-20', 'male',   '+971501234567', 'malrashid@email.ae',       'Villa 5, jumeirah, Dubai'),
  ('Sarah Thompson',    '1995-06-18', 'female', '+447712345678', 'sarah.t@email.co.uk',      '22 Baker Street,  London'),
  ('Vikram Singh',      '1988-08-25', 'male',   '+919432109876', 'vikram.singh@gmail.com',   '3 Civil lines, Jaipur'),
  ('Deepika Rao',       '1992-01-11', 'female', '+919321098765', 'deepika.rao@gmail.com',    '7 Banjara Hills, Hyderabad');

INSERT INTO passenger (person_id, passport_no, nationality, frequent_flyer_no) VALUES
  (1,  'J4521890', 'Indian',  'AI-FF-10001'),
  (2,  'N8834521', 'Indian',  '6E-FF-20002'),
  (3,  'M2267431', 'Indian',  NULL),
  (4,  'P5512233', 'Indian',  NULL),
  (5,  'K8821144', 'Indian',  'AI-FF-10005'),
  (6,  'B3312567', 'Indian',  '6E-FF-20006'),
  (7,  'AE1234567','Emirati', 'EK-FF-30007'),
  (8,  'GB9876543','British', 'EK-FF-30008'),
  (9,  'J1199874', 'Indian',  NULL),
  (10, 'H7723451', 'Indian',  'AI-FF-10010');

-- =============================================================================
-- 13. PERSONS — CREW MEMBERS (8 crew)
-- =============================================================================
INSERT INTO person (full_name, dob, gender, phone, email, address) VALUES
  ('Capt. Rajesh Kumar',    '1970-02-10', 'male',   '+919811223344', 'rajesh.kumar@airindia.in',  'B-4 Air india Colony, Delhi'),
  ('Capt. Sunita Pillai',   '1975-07-25', 'female', '+919822334455', 'sunita.pillai@airindia.in', 'C-9 Staff Quarters,  Mumbai'),
  ('Amit Joshi',            '1983-11-05', 'male',   '+919833445566', 'amit.joshi@goindigo.in',    '11 Dwarka, Delhi'),
  ('Pooja Desai',           '1989-04-14', 'female', '+919844556677', 'pooja.desai@goindigo.in',   '22 Bandra, Mumbai'),
  ('Capt. Ahmed Al-Mansoori','1968-09-30','male',   '+971502345678', 'ahmed.m@emirates.com',      'Staff Villa, dubai'),
  ('Fatima Hassan',         '1985-03-12', 'female', '+971503456789', 'fatima.h@emirates.com',     'Staff Residence, Dubai'),
  ('James Patel',           '1980-06-22', 'male',   '+919855667788', 'james.patel@airindia.in',   'D-3 Air India colony, Delhi'),
  ('Kavitha Menon',         '1987-12-18', 'female', '+919866778899', 'kavitha.m@goindigo.in',     '5 koramangala, Bengaluru');

INSERT INTO crew_member (person_id, license_no, role, experience_yrs, certifications, airline_id) VALUES
  (11, 'DGCA-CPL-11001', 'captain',        22, 'B787, B777, ATPL',             1),  -- Air India captain
  (12, 'DGCA-CPL-11002', 'captain',        17, 'B787, B777, ATPL',             1),  -- Air India captain
  (13, 'DGCA-CPL-22001', 'first_officer',  10, 'A320neo, A321neo, CPL',        2),  -- IndiGo FO
  (14, 'DGCA-CAB-22002', 'cabin_lead',      8, 'Emergency Procedures, FRMS',   2),  -- IndiGo cabin lead
  (15, 'GCAA-CPL-33001', 'captain',        28, 'A380, B777, ATPL, IATA',       3),  -- Emirates captain
  (16, 'GCAA-CAB-33002', 'cabin_lead',     12, 'Emergency Procedures, FRMS',   3),  -- Emirates cabin lead
  (17, 'DGCA-CPL-11003', 'first_officer',   7, 'B787, CPL',                    1),  -- Air India FO
  (18, 'DGCA-CAB-22003', 'cabin_crew',      4, 'Safety Procedures',            2);  -- IndiGo cabin crew

-- =============================================================================
-- 14. PERSONS — STAFF (4 airport staff)
-- =============================================================================
INSERT INTO person (full_name, dob, gender, phone, email, address) VALUES
  ('Manish Grover',  '1982-03-15', 'male',   '+919877889900', 'manish.grover@del.airport.in',  'E-7 Staff colony, Delhi'),
  ('Rekha Sharma',   '1990-09-08', 'female', '+919788990011', 'rekha.sharma@bom.airport.in',   'F-3 Staff Quarters, Mumbai'),
  ('Suresh Pillai',  '1978-12-20', 'male',   '+919699001122', 'suresh.p@blr.airport.in',       'G-1 Airport Colony,  Bengaluru'),
  ('Nadia Al-Farsi', '1988-05-17', 'female', '+971504567890', 'nadia.f@dxb.airport.ae',        'Staff Building 3, Dubai');

INSERT INTO staff (person_id, employee_id, job_title, department, shift_start, shift_end, employment_type, airport_id) VALUES
  (19, 'DEL-ST-001', 'Gate Manager',        'Operations',         '06:00', '14:00', 'full_time', 1),
  (20, 'BOM-ST-002', 'Check-in Supervisor', 'Passenger Services', '14:00', '22:00', 'full_time', 2),
  (21, 'BLR-ST-003', 'Baggage Handler',     'Ground Handling',    '22:00', '06:00', 'full_time', 3),
  (22, 'DXB-ST-004', 'Terminal Supervisor', 'Operations',         '08:00', '20:00', 'contract',  4);

-- =============================================================================
-- 15. CREW ASSIGNMENTS
-- =============================================================================
INSERT INTO crew_assignment (person_id, flight_id, duty_role) VALUES
  -- AI-101 (flight 1): Air India DEL->BOM
  (11, 1, 'captain'),       -- Capt. Rajesh Kumar
  (17, 1, 'first_officer'), -- James Patel as FO
  -- AI-202 (flight 2): Air India BOM->LHR
  (12, 2, 'captain'),       -- Capt. Sunita Pillai
  (17, 2, 'first_officer'), -- James Patel
  -- 6E-301 (flight 3): IndiGo DEL->BLR
  (13, 3, 'first_officer'), -- Amit Joshi
  (14, 3, 'cabin_lead'),    -- Pooja Desai
  (18, 3, 'cabin_crew'),    -- Kavitha Menon
  -- 6E-402 (flight 4): IndiGo BLR->BOM
  (13, 4, 'first_officer'),
  (14, 4, 'cabin_lead'),
  -- EK-501 (flight 5): Emirates DXB->DEL
  (15, 5, 'captain'),       -- Capt. Ahmed
  (16, 5, 'cabin_lead'),    -- Fatima Hassan
  -- EK-602 (flight 6): Emirates DEL->DXB
  (15, 6, 'captain'),
  (16, 6, 'cabin_lead'),
  -- 6E-511 (flight 8): IndiGo BOM->DEL
  (13, 8, 'first_officer'),
  (18, 8, 'cabin_crew');

-- =============================================================================
-- 16. BOOKINGS  (12 bookings)
-- =============================================================================
INSERT INTO booking (booking_date, total_amount, status, booking_channel, passenger_id, flight_id) VALUES
  -- Flight AI-101 (DEL->BOM)
  ('2026-02-10 10:30:00', 5500.00,  'confirmed', 'online',  1, 1),   -- Aarav on AI-101
  ('2026-02-12 14:00:00', 6200.00,  'confirmed', 'agent',   5, 1),   -- Karan on AI-101
  -- Flight AI-202 (BOM->LHR)
  ('2026-01-20 09:00:00', 45000.00, 'confirmed', 'online',  2, 2),   -- Priya on AI-202
  ('2026-01-22 11:00:00', 85000.00, 'confirmed', 'counter', 7, 2),   -- Mohammed on AI-202
  -- Flight 6E-301 (DEL->BLR)
  ('2026-03-01 08:00:00', 3200.00,  'confirmed', 'online',  3, 3),   -- Rohan on 6E-301
  ('2026-03-02 09:00:00', 3800.00,  'confirmed', 'online',  6, 3),   -- Ananya on 6E-301
  -- Flight 6E-402 (BLR->BOM)
  ('2026-03-05 10:00:00', 4100.00,  'confirmed', 'online',  4, 4),   -- Sneha on 6E-402
  -- Flight EK-501 (DXB->DEL)
  ('2026-02-28 12:00:00', 32000.00, 'confirmed', 'online',  8, 5),   -- Sarah on EK-501
  -- Flight EK-602 (DEL->DXB)
  ('2026-03-10 15:00:00', 28000.00, 'confirmed', 'online',  9, 6),   -- Vikram on EK-602
  ('2026-03-11 16:00:00', 55000.00, 'confirmed', 'agent',   7, 6),   -- Mohammed on EK-602
  -- Flight 6E-511 (BOM->DEL)
  ('2026-03-08 07:00:00', 3600.00,  'confirmed', 'online',  10, 8),  -- Deepika on 6E-511
  -- AI-305 (cancelled)
  ('2026-03-01 11:00:00', 0.00,     'cancelled', 'online',  1, 7);   -- Aarav cancelled booking

-- =============================================================================
-- 17. TICKETS  (one per booking, with seat assignments)
-- seat_id reference: aircraft 1 seats start at 1, aircraft 2 at 13, etc.
-- aircraft 1 (flight 1,2,7): seats 1-12
-- aircraft 2 (flight 2 uses aircraft 2): seats 13-24  -- AI-202 uses aircraft 2
-- aircraft 3 (flight 3,4,8): seats 25-36
-- aircraft 5 (flight 5): seats 49-60
-- aircraft 6 (flight 6): seats 61-72
-- =============================================================================
INSERT INTO ticket (boarding_group, fare_amount, meal_preference, checked_bags_allowed, booking_id, seat_id) VALUES
  ('A', 5500.00,  'veg',     1, 1,  5),   -- Aarav on AI-101, seat 20A (seat_id=5, aircraft 1)
  ('B', 6200.00,  'non_veg', 1, 2,  8),   -- Karan on AI-101, seat 21A (seat_id=8, aircraft 1)
  ('A', 45000.00, 'veg',     2, 3,  15),  -- Priya on AI-202, seat 10A business (seat_id=15, aircraft 2)
  ('A', 85000.00, 'non_veg', 2, 4,  13),  -- Mohammed on AI-202, seat 1A first (seat_id=13, aircraft 2)
  ('B', 3200.00,  'veg',     1, 5,  29),  -- Rohan on 6E-301, seat 5B (seat_id=29, aircraft 3)
  ('B', 3800.00,  'vegan',   1, 6,  31),  -- Ananya on 6E-301, seat 5C (seat_id=31, aircraft 3)
  ('C', 4100.00,  'non_veg', 1, 7,  32),  -- Sneha on 6E-402, seat 6A (aircraft 3)
  ('A', 32000.00, 'none',    2, 8,  58),  -- Sarah on EK-501, seat 10A business (aircraft 5, seat_id=58 approx)
  ('B', 28000.00, 'non_veg', 1, 9,  65),  -- Vikram on EK-602, seat 10A business (aircraft 6)
  ('A', 55000.00, 'non_veg', 2, 10, 61),  -- Mohammed on EK-602, seat 1A first (aircraft 6)
  ('C', 3600.00,  'veg',     1, 11, 35),  -- Deepika on 6E-511, seat 15A (aircraft 3)
  (NULL, 0.00,    NULL,      0, 12, NULL); -- Cancelled booking, no seat

-- =============================================================================
-- 18. BAGGAGE  (checked bags for relevant tickets)
-- =============================================================================
INSERT INTO baggage (weight_kg, dimensions, bag_type, status, ticket_id) VALUES
  (20.50, '55x40x20 cm', 'checked',   'delivered',    1),   -- Aarav
  (18.00, '60x40x25 cm', 'checked',   'delivered',    2),   -- Karan
  (22.00, '65x45x25 cm', 'checked',   'in_transit',   3),   -- Priya (flight in air)
  (25.00, '70x50x30 cm', 'checked',   'in_transit',   4),   -- Mohammed
  (15.50, '50x35x20 cm', 'checked',   'loaded',       6),   -- Ananya on 6E-301
  (17.00, '55x40x22 cm', 'checked',   'loaded',       7),   -- Sneha on 6E-402
  (23.00, '65x45x28 cm', 'checked',   'delivered',    8),   -- Sarah
  (30.00, '70x55x35 cm', 'fragile',   'checked_in',   9),   -- Vikram (fragile equipment)
  (19.00, '60x42x25 cm', 'checked',   'checked_in',   10),  -- Mohammed on EK-602
  (12.00, '45x35x18 cm', 'checked',   'delivered',    11),  -- Deepika
  -- Rohan: no checked bag (only cabin baggage)
  -- One missing bag scenario
  (21.00, '58x40x22 cm', 'checked',   'missing',      5);   -- Rohan's bag went missing

-- =============================================================================
-- 19. PAYMENTS
-- =============================================================================
INSERT INTO payment (amount, method, payment_date, status, gateway_ref, currency, booking_id) VALUES
  (5500.00,  'upi',         '2026-02-10 10:35:00', 'paid',     'UPI-AV-001-2026', 'INR', 1),
  (6200.00,  'credit_card', '2026-02-12 14:10:00', 'paid',     'CC-AV-002-2026',  'INR', 2),
  (45000.00, 'credit_card', '2026-01-20 09:15:00', 'paid',     'CC-AV-003-2026',  'INR', 3),
  (85000.00, 'net_banking', '2026-01-22 11:20:00', 'paid',     'NB-AV-004-2026',  'INR', 4),
  (3200.00,  'upi',         '2026-03-01 08:05:00', 'paid',     'UPI-AV-005-2026', 'INR', 5),
  (3800.00,  'upi',         '2026-03-02 09:10:00', 'paid',     'UPI-AV-006-2026', 'INR', 6),
  (4100.00,  'credit_card', '2026-03-05 10:15:00', 'paid',     'CC-AV-007-2026',  'INR', 7),
  (32000.00, 'credit_card', '2026-02-28 12:20:00', 'paid',     'CC-AV-008-2026',  'INR', 8),
  (28000.00, 'upi',         '2026-03-10 15:10:00', 'paid',     'UPI-AV-009-2026', 'INR', 9),
  (55000.00, 'net_banking', '2026-03-11 16:20:00', 'paid',     'NB-AV-010-2026',  'INR', 10),
  (3600.00,  'credit_card', '2026-03-08 07:10:00', 'paid',     'CC-AV-011-2026',  'INR', 11),
  -- Partial refund on cancelled booking
  (0.00,     'cash',        '2026-03-01 11:05:00', 'refunded', NULL,               'INR', 12);

-- =============================================================================
-- 20. CARGO SHIPMENTS  (4 shipments on different flights)
-- =============================================================================
INSERT INTO cargo_shipment (tracking_no, sender_name, sender_contact, receiver_name,
                            receiver_contact, weight_kg, volume_m3, declared_value,
                            description, status, flight_id) VALUES
  ('AV-CARGO-10001', 'TechExport Pvt Ltd', '+912244556677', 'London Electronics Ltd',
   '+447700900123', 480.00, 2.800, 950000.00,
   'Electronic components and circuit boards', 'in_transit', 2),  -- on AI-202 BOM->LHR

  ('AV-CARGO-10002', 'Dubai Spices LLC', '+971505678901', 'delhi Imports Pvt Ltd',
   '+911123334455', 220.00, 1.500, 85000.00,
   'Mixed spices and Dry goods', 'delivered', 5),                 -- on EK-501 DXB->DEL arrived

  ('AV-CARGO-10003', 'Bangalore Textiles', '+918012345678', 'Mumbai Fashion House',
   '+912299887766', 95.00, 0.800, 45000.00,
   'Silk fabric rolls', 'loaded', 4),                             -- on 6E-402 BLR->BOM

  ('AV-CARGO-10004', 'Global Pharma DEL', '+911098765432', 'Emirates Medical Supplies',
   '+971506789012', 60.00, 0.400, 300000.00,
   'Temperature-controlled Pharmaceutical samples', 'booked', 6); -- on EK-602 DEL->DXB

-- =============================================================================
-- 21. BAGGAGE CLAIM  (for arrived flights)
-- =============================================================================
INSERT INTO baggage_claim (belt_number, open_time, close_time, status, flight_id, terminal_id) VALUES
  ('Belt-3', '2026-03-15 08:30:00', '2026-03-15 09:30:00', 'closed', 1, 3),  -- AI-101 arrived BOM T1
  ('Belt-7', '2026-03-15 08:00:00', '2026-03-15 09:00:00', 'closed', 5, 2),  -- EK-501 arrived DEL T3
  ('Belt-2', '2026-03-15 11:20:00', '2026-03-15 12:20:00', 'closed', 8, 1);  -- 6E-511 arrived DEL T1

-- =============================================================================
-- 22. AIRCRAFT MAINTENANCE LOGS
-- =============================================================================
INSERT INTO aircraft_maintenance (start_date, end_date, maint_type, description,
                                   cost, performed_by, status, aircraft_id) VALUES
  ('2026-03-01', '2026-03-05', 'routine',  'Scheduled A-check: engine inspection, hydraulics, avionics',
   850000.00, 'Air India MRO, Delhi', 'completed', 1),
  ('2026-03-12', NULL,         'repair',   'Landing gear sensor replacement — VT-IZB grounded',
   230000.00, 'IndiGo Maintenance team', 'ongoing', 4),
  ('2025-11-10', '2025-11-25', 'overhaul', 'Full D-check overhaul — structural inspection',
   4500000.00, 'Lufthansa Technik Hamburg', 'completed', 5),
  ('2026-02-20', '2026-02-22', 'routine',  'Routine A-check: cabin pressurisation, brakes',
   620000.00, 'Emirates engineering, Dubai', 'completed', 6);

-- =============================================================================
-- 23. RUNWAY MAINTENANCE LOGS
-- =============================================================================
INSERT INTO runway_maintenance (start_date, end_date, reason, description,
                                 performed_by, status, runway_id) VALUES
  ('2026-03-10', NULL,         'Resurfacing',     'Full asphalt resurfacing — BOM-27 closed until further notice',
   'AAI Maintenance Team', 'ongoing', 4),
  ('2026-01-15', '2026-01-18', 'Crack repair',    'Surface crack repair and seal coating on DEL-09L',
   'GMDA Contractors', 'completed', 1),
  ('2025-12-01', '2025-12-10', 'Lighting upgrade','LED runway lighting system installation on LHR-27R',
   'BAA engineering', 'completed', 10);

