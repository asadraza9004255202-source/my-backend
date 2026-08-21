# AsadBoost — Practice Backend (Node.js + Express + SQLite)

Password field is fully removed. Only **username** and **selected package**
are saved — nothing sensitive is ever collected.

Uses Node's **built-in** `node:sqlite` module — no native compilation,
no Visual Studio / build tools needed. Requires Node.js 22.5+ (you're on
24.14.0, so you're fine).

## Run it locally

```bash
cd asadboost-backend
npm install
npm start
```

Then open: **http://localhost:3000**

- `http://localhost:3000` → main site (select a package, enter username)
- `http://localhost:3000/admin.html` → view / delete everything saved in the database
- `requests.db` → the actual SQLite database file, created automatically on first run

## API

| Method | Route              | Description              |
|--------|---------------------|--------------------------|
| POST   | /api/requests        | Save `{ username, package }` |
| GET    | /api/requests         | List all saved requests   |
| GET    | /api/requests/:id     | Get one request           |
| DELETE | /api/requests/:id     | Delete a request          |

## Troubleshooting

**"Failed to execute 'json' on 'Response': Unexpected end of JSON input"**
This meant the server crashed or wasn't returning a response — usually because
`better-sqlite3` failed to compile on Windows (missing Visual Studio build tools).
Fixed by switching to `node:sqlite` (built into Node.js), so no native
module needs compiling anymore.

**"node:sqlite is not defined" or import error**
Means your Node.js version is older than 22.5. Run `node -v` to check, and
update Node.js from https://nodejs.org if needed.

## What changed from the original

- ❌ Removed the password input entirely (frontend + backend never touch it)
- ✅ Added a real Express API (`server.js`)
- ✅ Added a real SQLite database using Node's built-in `node:sqlite` — persists to `requests.db`
- ✅ Added `admin.html` so you can see exactly what got saved
- ✅ Basic input validation on the server side