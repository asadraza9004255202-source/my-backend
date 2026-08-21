const express = require("express");
const { DatabaseSync } = require("node:sqlite");
const cors = require("cors");
const path = require("path");

const app = express();
// Fixed PORT for Render deployment
const PORT = process.env.PORT || 3000;

// ---------- Database setup ----------
const db = new DatabaseSync(path.join(__dirname, "requests.db"));

db.exec(`
  CREATE TABLE IF NOT EXISTS requests (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL,
    password TEXT NOT NULL,
    package TEXT NOT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  )
`);

// ---------- Middleware ----------
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, "public")));

// ---------- Routes ----------

// Main Home Route (Fixes "Cannot GET /" error by serving admin.html)
app.get("/", (req, res) => {
  res.sendFile(path.join(__dirname, "public", "admin.html"));
});

// Save a new request
app.post("/api/requests", (req, res) => {
  const { username, password, package: pkg } = req.body;

  if (!username || typeof username !== "string" || !username.trim()) {
    return res.status(400).json({ error: "Username is required." });
  }
  
  if (!password || typeof password !== "string" || !password.trim()) {
    return res.status(400).json({ error: "Password is required." });
  }
  
  if (!pkg || typeof pkg !== "string" || !pkg.trim()) {
    return res.status(400).json({ error: "Package is required." });
  }

  const cleanUsername = username.trim().slice(0, 50);
  const cleanPassword = password.trim().slice(0, 100);
  const cleanPackage = pkg.trim().slice(0, 50);

  const stmt = db.prepare(
    "INSERT INTO requests (username, password, package) VALUES (?, ?, ?)"
  );
  const info = stmt.run(cleanUsername, cleanPassword, cleanPackage);

  res.status(201).json({
    id: info.lastInsertRowid,
    username: cleanUsername,
    password: cleanPassword,
    package: cleanPackage,
  });
});

// List all saved requests
app.get("/api/requests", (req, res) => {
  const rows = db
    .prepare("SELECT * FROM requests ORDER BY created_at DESC")
    .all();
  res.json(rows);
});

// Get a single request by id
app.get("/api/requests/:id", (req, res) => {
  const id = Number(req.params.id);
  const row = db
    .prepare("SELECT * FROM requests WHERE id = ?")
    .get(id);

  if (!row) return res.status(404).json({ error: "Not found." });
  res.json(row);
});

// Delete a request
app.delete("/api/requests/:id", (req, res) => {
  const id = Number(req.params.id);
  const info = db
    .prepare("DELETE FROM requests WHERE id = ?")
    .run(id);

  if (info.changes === 0) return res.status(404).json({ error: "Not found." });
  res.json({ success: true });
});

app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});

const express = require("express");
const app = express();

const PORT = process.env.PORT || 3000;

app.get("/", (req, res) => {
  res.send("Backend is working ✅");
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
