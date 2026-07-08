# SkyLink — Airport Management System

A relational database system for managing airport operations, built as the semester
project for **IT214 – Database Management Systems** at Dhirubhai Ambani University.
The project models a full airport domain — infrastructure, airlines, flights,
passengers, bookings, baggage, cargo, crew, and maintenance — in **PostgreSQL**,
and ships with a browser-based SQL console for running queries against the live
database.

The database schema is named `aerovault`; SkyLink is the name of the application
built on top of it.

## Features

- **24-table normalized schema** covering airport infrastructure, flight operations,
  ticketing, and staffing, with primary/foreign keys, `CHECK` constraints, and
  referential-integrity rules throughout.
- **65 retrieval queries** across 13 real-world scenarios (crew compliance, revenue,
  baggage tracking, gate scheduling, and more), using joins, aggregation, set
  operations, and subqueries.
- **Web-based SQL console** — a single-page frontend that sends SQL to the backend
  and renders results in a table, with error reporting for invalid queries.
- **Node.js + Express API** that executes queries against PostgreSQL through a
  connection pool.

## Tech Stack

| Layer      | Technology                          |
| ---------- | ----------------------------------- |
| Database   | PostgreSQL                          |
| Backend    | Node.js, Express, `pg`              |
| Frontend   | HTML, CSS, JavaScript (single page) |

## Entity–Relationship Diagram

![ER Diagram](docs/er_diagram.png)

The full ER diagram is also available as a PDF in [`docs/er_diagram.pdf`](docs/er_diagram.pdf).

## Project Structure

```
DBMS-SkyLink/
├── backend/                # Express API that runs SQL against PostgreSQL
│   ├── server.js
│   ├── package.json
│   └── .env.example        # copy to .env and add your DB credentials
├── frontend/
│   └── skylink_final.html  # the SQL console (open in a browser)
├── database/
│   ├── schema.sql          # DDL — creates the aerovault schema and 24 tables
│   ├── data.sql            # sample data (INSERT statements)
│   └── queries.sql         # the 65 retrieval queries
└── docs/
    ├── er_diagram.png
    ├── er_diagram.pdf
    └── project_report.pdf
```

## Getting Started

### Prerequisites

- [PostgreSQL](https://www.postgresql.org/download/) installed and running
- [Node.js](https://nodejs.org/) (v18 or newer)

### 1. Set up the database

Create the schema, load the tables, then insert the sample data:

```bash
psql -U postgres -f database/schema.sql
psql -U postgres -f database/data.sql
```

### 2. Configure and start the backend

```bash
cd backend
npm install
cp .env.example .env      # then edit .env with your PostgreSQL password
npm start
```

The API starts on `http://localhost:3000`.

### 3. Open the frontend

Open `frontend/skylink_final.html` in your browser, type any SQL query, and run it
against the database. The `database/queries.sql` file is a good place to start.

## Team

- Jhanvi Barot — 202401076
- Om Pandya — 202401136
- Het Lathiya — 202401104
- Rushiraj Navar — 202401127
