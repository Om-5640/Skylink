-- =============================================================================
-- AeroVault — Airport Management System
-- PostgreSQL DDL Script — Milestone 3
-- Course: IT214 Database Management System, DAIICT, Autumn 2026
-- Schema: aerovault
-- Tables: 24  |  Total attributes: ~88
-- =============================================================================

DROP SCHEMA IF EXISTS aerovault CASCADE;
create schema aerovault;
set search_path to  aerovault ;

-- =============================================================================
-- SECTION 1: AIRPORT INFRASTRUCTURE
-- =============================================================================

create table airport(
airport_id    SERIAL       PRIMARY KEY,
name          varchar(100)    NOT NULL,
city           varchar(100)    NOT NULL ,
country        varchar(100)    NOT NULL,
iata_code     char(3)         NOT NULL UNIQUE ,
icao_code       char(4)         NOT NULL UNIQUE ,
timezone        varchar(50)     NOT NULL,
elevation_ft    INT
);

CREATE TABLE terminal (
terminal_id   SERIAL        PRIMARY KEY,
terminal_name    varchar(50)     NOT NULL,
terminal_type     varchar(15)     NOT NULL CHECK (terminal_type in ('domestic','international','both')),
no_of_floors      INT           NOT NULL CHECK (no_of_floors > 0),
no_of_gates       INT           NOT NULL CHECK (no_of_gates >= 0),
airport_id        INT           NOT NULL REFERENCES airport(airport_id) ON DELETE restrict
);

create table gate(
gate_id      SERIAL       PRIMARY KEY,
gate_number     varchar(10)     NOT NULL,
gate_type       varchar(15)     NOT NULL CHECK (gate_type in ('domestic','international')),
status          varchar(15)     NOT NULL CHECK (status in ('open','closed','maintenance')),
terminal_id       INT           NOT NULL REFERENCES terminal(terminal_id) ON DELETE restrict ,
UNIQUE (terminal_id, gate_number)
);

create table runway(
runway_id       SERIAL          PRIMARY KEY,
runway_code     varchar (10)     NOT NULL UNIQUE,
length_m     decimal(8,2)    NOT NULL CHECK (length_m > 0),
width_m       decimal(6,2)    NOT NULL CHECK (width_m > 0),
surface_type    VARCHAR(30)     NOT NULL,
status          VARCHAR(15)     NOT NULL CHECK (status in ('active','maintenance','closed')),
airport_id      INT             NOT NULL REFERENCES airport(airport_id) ON DELETE RESTRICT
);

-- =============================================================================
-- SECTION 2: AIRLINE AND AIRCRAFT
-- =============================================================================

CREATE TABLE airline (
    airline_id      SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    iata_code       CHAR(2)         NOT NULL UNIQUE,
    icao_code       CHAR(3)         NOT NULL UNIQUE,
    country         VARCHAR(100)    NOT NULL,
    contact_email   VARCHAR(150),
    contact_phone   VARCHAR(20),
    founded_year    SMALLINT        CHECK (founded_year BETWEEN 1900 AND 2100)
);

create table aircraft (
aircraft_id         SERIAL          PRIMARY KEY,
registration_no    varchar(20)     NOT NULL UNIQUE,
model              varchar(50)     NOT NULL,
manufacturer       varchar(50)     NOT NULL,
total_seats           INT             NOT NULL CHECK (total_seats > 0),
year_manufactured    smallint        CHECK (year_manufactured BETWEEN 1900 and 2100),
status              varchar(15)     NOT NULL CHECK (status in ('active','maintenance','retired')),
airline_id            INT             NOT NULL REFERENCES airline(airline_id) ON DELETE RESTRICT
);

create table seat(
seat_id       SERIAL          PRIMARY KEY,
seat_number       varchar(5)      NOT NULL,
travel_class      varchar(10)     NOT NULL CHECK (travel_class iN ('economy','business','first')) ,
is_window       boolean         NOT NULL DEFAULT FALSE,
is_aisle        boolean         NOT NULL DEFAULT FALSE,
aircraft_id     INT        NOT NULL REFERENCES aircraft(aircraft_id) ON DELETE CASCADE,
UNIQUE (aircraft_id, seat_number)
);

-- =============================================================================
-- SECTION 3: PERSONS — ISA HIERARCHY (superclass + 3 subclasses)
-- =============================================================================

create table person (
    person_id   SERIAL       PRIMARY KEY,
    full_name   varchar(100)    NOT NULL,
    dob      DATE,
    gender      varchar(10)    CHECK (gender in  ('male','female','other')),
    phone    varchar(20),
    email       varchar(150)    NOT NULL UNIQUE ,
    address     TEXT
);

-- Subclass 1: PASSENGER
CREATE TABLE passenger (
    person_id           INT             PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
    passport_no         VARCHAR(20)     NOT NULL UNIQUE,
    nationality         VARCHAR(50)     NOT NULL,
    frequent_flyer_no   VARCHAR(30)
);

-- Subclass 2: CREW_MEMBER
create table crew_member(
person_id    INT    PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
license_no    varchar(30)     NOT NULL UNIQUE,
role varchar(20) NOT NULL 
CHECK (role IN ('captain','first_officer','cabin_lead','cabin_crew')),
experience_yrs  INT          NOT NULL CHECK (experience_yrs >= 0),
certifications  TEXT,
airline_id      INT       NOT NULL REFERENCES airline(airline_id) ON DELETE restrict
);

-- Subclass 3: STAFF
create table staff(
    person_id         INT       PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
    employee_id   varchar(20)     NOT NULL UNIQUE,
    job_title      varchar(50)     NOT NULL,
    department     varchar(50)     NOT NULL,
    shift_start       TIME,
    shift_end         TIME,
    employment_type     varchar(15)     NOT NULL CHECK (employment_type IN ('full_time','part_time','contract')),
    airport_id          INT             NOT NULL REFERENCES airport(airport_id) ON DELETE restrict
);

-- =============================================================================
-- SECTION 4: FLIGHT
-- =============================================================================

create table flight(
flight_id       SERIAL      PRIMARY KEY,
flight_number     varchar(10)    NOT NULL UNIQUE,
sched_dep_time    timestamp     NOT NULL,
sched_arr_time    timestamp       NOT NULL,
actual_dep_time   timestamp,
actual_arr_time   timestamp,
status       varchar(15)     NOT NULL CHECK (status in ('scheduled','boarding','departed','arrived','delayed','cancelled')),
duration_mins     INT           CHECK (duration_mins > 0),
airline_id          INT     NOT NULL REFERENCES airline(airline_id)   ON DELETE RESTRICT,
aircraft_id         INT      NOT NULL REFERENCES aircraft(aircraft_id) ON DELETE RESTRICT,
dep_airport_id      INT     NOT NULL REFERENCES airport(airport_id)   ON DELETE RESTRICT,
arr_airport_id      INT     NOT NULL REFERENCES airport(airport_id)   ON DELETE RESTRICT,
constraint chk_airports_differ check (dep_airport_id <> arr_airport_id),
constraint chk_arr_after_dep   check (sched_arr_time > sched_dep_time)
);

-- =============================================================================
-- SECTION 5: BOOKING AND TICKET CHAIN
-- =============================================================================

CREATE TABLE booking(
booking_id          SERIAL          PRIMARY KEY,
booking_date     timestamp       NOT NULL DEFAULT CURRENT_TIMESTAMP,
total_amount      DECIMAL(10,2)   NOT NULL check (total_amount >= 0),
status    VARCHAR(15)     NOT NULL CHECK (status IN ('confirmed','pending','cancelled')),
booking_channel  VARCHAR(15)     NOT NULL check (booking_channel in ('online','counter','agent')),
passenger_id      INT             NOT NULL REFERENCES passenger(person_id) ON DELETE restrict,
flight_id         INT             NOT NULL REFERENCES flight(flight_id)    ON DELETE restrict
);

-- TICKET is a weak entity; identified by booking_id + ticket_id
-- seat_id captures the OCCUPIES relationship (TICKET M:1 SEAT)
CREATE TABLE ticket (
ticket_id               SERIAL          PRIMARY KEY,
boarding_group          VARCHAR(5),
fare_amount             DECIMAL(10,2)   NOT NULL CHECK (fare_amount >= 0),
meal_preference         VARCHAR(15)     CHECK (meal_preference IN ('veg','non_veg','vegan','none')),
checked_bags_allowed    INT             NOT NULL DEFAULT 1 CHECK (checked_bags_allowed >= 0),
booking_id              INT             NOT NULL REFERENCES booking(booking_id) ON DELETE CASCADE,
seat_id                 INT             REFERENCES seat(seat_id) ON DELETE RESTRICT
);

-- BAGGAGE is a weak entity; identified by ticket_id + baggage_id
create table baggage(
    baggage_id  SERIAL    PRIMARY KEY,
    weight_kg   DECIMAL(5,2)    NOT NULL CHECK (weight_kg > 0),
    dimensions  varchar(30),
    bag_type    varchar(15)   NOT NULL CHECK (bag_type in ('checked','fragile','oversized')),
    status      varchar(20)  NOT NULL CHECK (status in ('checked_in','loaded','in_transit','delivered','missing')),
    ticket_id   INT     NOT NULL REFERENCES ticket(ticket_id) ON DELETE CASCADE
);

-- PAYMENT is a weak entity; identified by booking_id + payment_id
create table payment(
payment_id   SERIAL      PRIMARY KEY,
amount     DECIMAL(10,2)  NOT NULL CHECK (amount > 0),
method      varchar(15)     NOT NULL CHECK (method in ('credit_card','upi','net_banking','cash')) ,
payment_date   timestamp       NOT NULL DEFAULT CURRENT_TIMESTAMP,
status      varchar(10)     NOT NULL CHECK (status in ('paid','pending','refunded','failed')) ,
gateway_ref   varchar(50),
currency      char(3)         NOT NULL DEFAULT 'INR',
booking_id      INT    NOT NULL REFERENCES booking(booking_id) ON DELETE CASCADE
);

-- =============================================================================
-- SECTION 6: CARGO AND BAGGAGE CLAIM
-- =============================================================================

create table cargo_shipment(
shipment_id     SERIAL          PRIMARY KEY,
tracking_no     varchar(30)     NOT NULL UNIQUE ,
sender_name     varchar(100)    NOT NULL,
sender_contact  varchar(100),
receiver_name    varchar(100)    NOT NULL ,
receiver_contact varchar(100),
weight_kg     DECIMAL(8,2)    NOT NULL CHECK (weight_kg > 0),
volume_m3     DECIMAL(6,3),
declared_value     DECIMAL(12,2)   CHECK (declared_value >= 0 ),
description       TEXT,
status       varchar(15)     NOT NULL CHECK (status in ('booked','loaded','in_transit','delivered')),
flight_id           INT             NOT NULL REFERENCES flight(flight_id) ON DELETE RESTRICT
);

CREATE TABLE baggage_claim (
    claim_id        SERIAL          PRIMARY KEY,
    belt_number     VARCHAR(10)     NOT NULL,
    open_time       TIMESTAMP       NOT NULL,
    close_time      TIMESTAMP,
    status          VARCHAR(10)     NOT NULL CHECK (status IN ('active','closed')),
    flight_id       INT             UNIQUE REFERENCES flight(flight_id) ON DELETE SET NULL,   -- 1:1
    terminal_id     INT             NOT NULL REFERENCES terminal(terminal_id) ON DELETE RESTRICT,
    CONSTRAINT chk_close_after_open CHECK (close_time IS NULL OR close_time > open_time)
);

-- =============================================================================
-- SECTION 7: MAINTENANCE LOGS
-- =============================================================================

create table aircraft_maintenance(
log_id     SERIAL      PRIMARY KEY,
start_date      DATE            NOT NULL,
end_date        DATE,
maint_type    varchar(15)     NOT NULL CHECK (maint_type in ('routine','repair','overhaul')),
description     TEXT,
cost            DECIMAL(12,2)   CHECK (cost >= 0),
performed_by  varchar(100),
status        varchar(15)     NOT NULL CHECK (status in ('ongoing','completed')),
aircraft_id     INT             NOT NULL REFERENCES aircraft(aircraft_id) ON DELETE RESTRICT,
constraint chk_maint_dates check (end_date IS NULL OR end_date >= start_date)
);

create table runway_maintenance(
    log_id    SERIAL      PRIMARY KEY,
    start_date   DATE       NOT NULL,
    end_date    DATE,
    reason    varchar(100),
    description     TEXT,
    performed_by  varchar(100),
    status        varchar(15)     NOT NULL CHECK (status in ('ongoing','completed')),
    runway_id       INT             NOT NULL REFERENCES runway(runway_id) ON DELETE restrict ,
    constraint chk_rwmaint_dates check (end_date IS NULL OR end_date >= start_date)
);

-- =============================================================================
-- SECTION 8: M:N JUNCTION TABLES (from M:N relationships in ERD)
-- =============================================================================

-- OPERATES_AT: AIRLINE M:N AIRPORT
CREATE TABLE airline_airport (
    airline_id      INT             NOT NULL REFERENCES airline(airline_id)  ON DELETE CASCADE,
    airport_id      INT             NOT NULL REFERENCES airport(airport_id)  ON DELETE CASCADE,
    start_date      DATE,
    status          VARCHAR(15)     NOT NULL CHECK (status IN ('active','suspended')),
    PRIMARY KEY (airline_id, airport_id)
);

-- crew_assignment: CREW_MEMBER M:N flight
create table crew_assignment(
person_id      Int      NOT NULL REFERENCES crew_member(person_id) ON DELETE restrict,
flight_id     Int    NOT NULL REFERENCES flight(flight_id)      ON DELETE restrict,
duty_role   varchar(20)     NOT NULL CHECK (duty_role IN ('captain','first_officer','cabin_lead','cabin_crew')),
PRIMARY KEY (person_id, flight_id)
);

-- assigned-gate: flight M:N gate
create table gate_assignment(
    flight_id    Int     NOT NULL REFERENCES flight(flight_id) ON DELETE CASCADE,
    gate_id      Int       NOT NULL REFERENCES gate(gate_id)     ON DELETE restrict ,
    dep_arr_flag    varchar(10)     NOT NULL CHECK (dep_arr_flag in ('departure','arrival')),
    assigned_time   timestamp       NOT NULL,
    PRIMARY KEY (flight_id, gate_id, dep_arr_flag)
);

-- assigned-runway: flight M:N runway
create table runway_assignment(
flight_id     Int     NOT NULL REFERENCES flight(flight_id)  ON DELETE CASCADE,
runway_id     Int   NOT NULL REFERENCES runway(runway_id)  ON DELETE restrict ,
dep_arr_flag    varchar(10)     NOT NULL CHECK (dep_arr_flag in ('departure','arrival')),
assigned_time   timestamp       NOT NULL,
PRIMARY KEY (flight_id, runway_id, dep_arr_flag)
);

-- =============================================================================
-- END OF DDL SCRIPT
-- Total tables: 24
-- =============================================================================
