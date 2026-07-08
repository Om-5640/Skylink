const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

// Database config is read from environment variables (see .env.example).
// Never hard-code credentials in source that gets pushed to GitHub.
const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'postgres',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD,
});

const PORT = process.env.PORT || 3000;

app.post('/api/query', async (req, res) => {
  // 1. Get a dedicated client from the pool
  const client = await pool.connect();

  try {
    // 2. Set the schema for this specific client session
    await client.query('SET search_path TO aerovault');

    // 3. Execute the user's raw SQL
    const result = await client.query(req.body.sql);

    // 4. Handle cases where multiple statements were passed (e.g. "SELECT 1; SELECT 2;")
    const finalResult = Array.isArray(result) ? result[result.length - 1] : result;

    // 5. Send back the format the frontend expects
    res.json({
      rows: finalResult.rows || [],
      fields: finalResult.fields || [],
    });

  } catch (err) {
    // Send the PostgreSQL error back to display in the error toast
    res.status(400).json({ error: err.message });
  } finally {
    // ALWAYS release the client back to the pool, even on error
    client.release();
  }
});

app.listen(PORT, () => console.log(`SkyLink backend running on http://localhost:${PORT}`));
