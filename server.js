/**
 * server.js
 *
 * Entry point for the Express.js backend.
 * Serves a minimal REST API backed by a PostgreSQL database
 * and delivers the frontend HTML file as the root route.
 *
 * Environment variables (all optional – defaults are provided for local dev):
 *   DB_HOST         PostgreSQL host           (default: localhost)
 *   DB_USER         Database username         (default: postgres)
 *   DB_PASSWORD     Database password         (default: empty string)
 *   DB_NAME         Database name             (default: fintech)
 *   DB_PORT         PostgreSQL port           (default: 5432)
 *   PORT            HTTP server port          (default: 3000)
 */

const express = require("express");
const { Pool } = require("pg");
const cors = require("cors");
const path = require("path");

// ── App setup ────────────────────────────────────────────────────────────────

const app = express();

app.use(cors());
app.use(express.json());

// ── Database connection pool ─────────────────────────────────────────────────

const dbPool = new Pool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "postgres",
  password: process.env.DB_PASSWORD || "",
  database: process.env.DB_NAME || "fintech",
  port: Number(process.env.DB_PORT) || 5432,
});

// ── Routes ───────────────────────────────────────────────────────────────────

/**
 * GET /api/health
 * Liveness/readiness probe used by ECS and EKS health checks.
 */
app.get("/api/health", (_req, res) => {
  res.json({ status: "ok" });
});

/**
 * GET /
 * Serves the single-page frontend.
 */
app.get("/", (_req, res) => {
  res.sendFile(path.join(__dirname, "index.html"));
});

/**
 * GET /api/users
 * Returns all rows from the users table.
 */
app.get("/api/users", async (_req, res) => {
  try {
    const queryResult = await dbPool.query("SELECT * FROM users");
    res.json(queryResult.rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

/**
 * POST /api/users
 * Creates a new user record.
 * Body: { name: string }
 */
app.post("/api/users", async (req, res) => {
  const { name } = req.body;
  try {
    const queryResult = await dbPool.query(
      "INSERT INTO users(name) VALUES($1) RETURNING *",
      [name]
    );
    res.json(queryResult.rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ── Start server ─────────────────────────────────────────────────────────────

const httpPort = Number(process.env.PORT) || 3000;
app.listen(httpPort, () => {
  console.log(`Backend running on port ${httpPort}`);
});
