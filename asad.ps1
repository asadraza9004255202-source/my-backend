# AsadBoost Auto-Setup Script
# Run this with: powershell -ExecutionPolicy Bypass -File setup.ps1

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

Write-Host "Setting up project in: $root"

New-Item -ItemType Directory -Force -Path "$root\public" | Out-Null

$content_server_js = @'
const express = require("express");
const { DatabaseSync } = require("node:sqlite");
const cors = require("cors");
const path = require("path");

const app = express();
const PORT = process.env.PORT || 3000;

// ---------- Database setup ----------
// Uses Node's built-in SQLite (node:sqlite) — no native compilation needed.
const db = new DatabaseSync(path.join(__dirname, "requests.db"));

db.exec(`
  CREATE TABLE IF NOT EXISTS requests (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL,
    email TEXT NOT NULL,
    package TEXT NOT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  )
`);

// ---------- Middleware ----------
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, "public")));

// ---------- Routes ----------

// Save a new request (username + email + package only — NO password)
app.post("/api/requests", (req, res) => {
  const { username, email, package: pkg } = req.body;

  if (!username || typeof username !== "string" || !username.trim()) {
    return res.status(400).json({ error: "Username is required." });
  }
  if (!email || typeof email !== "string" || !email.trim()) {
    return res.status(400).json({ error: "Email is required." });
  }
  const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailPattern.test(email.trim())) {
    return res.status(400).json({ error: "Please enter a valid email." });
  }
  if (!pkg || typeof pkg !== "string" || !pkg.trim()) {
    return res.status(400).json({ error: "Package is required." });
  }

  const cleanUsername = username.trim().slice(0, 50);
  const cleanEmail = email.trim().slice(0, 100);
  const cleanPackage = pkg.trim().slice(0, 50);

  const stmt = db.prepare(
    "INSERT INTO requests (username, email, package) VALUES (?, ?, ?)"
  );
  const info = stmt.run(cleanUsername, cleanEmail, cleanPackage);

  res.status(201).json({
    id: info.lastInsertRowid,
    username: cleanUsername,
    email: cleanEmail,
    package: cleanPackage,
  });
});

// List all saved requests (for practice/admin viewing)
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

'@
Set-Content -Path "$root\server.js" -Value $content_server_js -NoNewline

$content_package_json = @'
{
  "name": "asadboost-backend",
  "version": "1.0.0",
  "description": "Practice project - Node.js + Express + SQLite backend (no password collection)",
  "main": "server.js",
  "engines": {
    "node": ">=22.5.0"
  },
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "cors": "^2.8.5",
    "express": "^4.19.2"
  }
}

'@
Set-Content -Path "$root\package.json" -Value $content_package_json -NoNewline

$content_public_index_html = @'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AsadBoost — Practice Project</title>

<style>
*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

body{
    min-height:100vh;
    background:
        radial-gradient(circle at 10% 10%,#7c3cff30,transparent 30%),
        radial-gradient(circle at 90% 80%,#ff315830,transparent 30%),
        #050507;
    color:white;
    font-family:Arial,sans-serif;
}

.navbar{
    height:70px;
    padding:0 7%;
    display:flex;
    justify-content:space-between;
    align-items:center;
    position:sticky;
    top:0;
    z-index:10;
    background:#050507cc;
    backdrop-filter:blur(18px);
    border-bottom:1px solid #ffffff12;
}

.logo{
    font-size:25px;
    font-weight:900;
    background:linear-gradient(90deg,#ff3158,#a855f7,#267cff);
    -webkit-background-clip:text;
    color:transparent;
}

.nav-links{
    display:flex;
    gap:30px;
    list-style:none;
}

.nav-links a{
    color:#aaa;
    text-decoration:none;
    font-size:12px;
    font-weight:bold;
}

.nav-links a:hover{
    color:white;
}

.hero{
    min-height:450px;
    display:flex;
    justify-content:center;
    align-items:center;
    text-align:center;
    padding:60px 20px;
}

.hero-content{
    max-width:850px;
}

.badge{
    display:inline-block;
    padding:9px 16px;
    border:1px solid #ffffff18;
    border-radius:50px;
    color:#aaa;
    font-size:11px;
    margin-bottom:25px;
}

h1{
    font-size:clamp(40px,7vw,72px);
    line-height:.95;
    letter-spacing:-3px;
    background:linear-gradient(110deg,#fff,#a855f7,#ff3158,#fff);
    background-size:220%;
    -webkit-background-clip:text;
    color:transparent;
    animation:gradient 5s linear infinite;
}

@keyframes gradient{
    to{background-position:220% center}
}

.hero p{
    color:#888;
    margin:25px auto;
    max-width:550px;
    line-height:1.8;
}

.hero-btn{
    padding:15px 25px;
    border:0;
    border-radius:12px;
    background:linear-gradient(90deg,#ff3158,#7c3cff);
    color:white;
    font-weight:bold;
    cursor:pointer;
    transition:.3s;
}

.hero-btn:hover{
    transform:translateY(-4px);
    box-shadow:0 15px 40px #7c3cff40;
}

.packages{
    width:min(1100px,90%);
    margin:auto;
    padding:70px 0;
}

.section-title{
    text-align:center;
    margin-bottom:40px;
}

.section-title span{
    color:#ff3158;
    font-size:11px;
    letter-spacing:3px;
}

.section-title h2{
    font-size:38px;
    margin-top:10px;
}

.section-title p{
    color:#666;
    font-size:13px;
    margin-top:10px;
}

.package-grid{
    display:grid;
    grid-template-columns:repeat(3,1fr);
    gap:20px;
}

.card{
    min-height:300px;
    padding:30px;
    border-radius:22px;
    border:1px solid #ffffff15;
    background:linear-gradient(145deg,#ffffff0d,#ffffff03);
    transition:.35s;
    display:flex;
    flex-direction:column;
}

.card:hover{
    transform:translateY(-10px);
    border-color:#7c3cff88;
    box-shadow:0 25px 70px #00000080;
}

.icon{
    width:52px;
    height:52px;
    display:grid;
    place-items:center;
    border-radius:15px;
    background:#ffffff0d;
    font-size:23px;
    margin-bottom:20px;
}

.card h3{
    color:#888;
    font-size:12px;
    letter-spacing:2px;
}

.number{
    font-size:48px;
    font-weight:900;
    margin-top:10px;
}

.number span{
    color:#666;
    font-size:12px;
}

.description{
    color:#777;
    font-size:12px;
    margin:15px 0 25px;
}

.select-btn{
    margin-top:auto;
    padding:14px;
    border:1px solid #ffffff18;
    border-radius:12px;
    background:#ffffff08;
    color:white;
    font-weight:bold;
    cursor:pointer;
}

.select-btn:hover{
    background:white;
    color:black;
}

.modal{
    position:fixed;
    inset:0;
    z-index:100;
    display:flex;
    justify-content:center;
    align-items:center;
    padding:20px;
    background:#000000d9;
    backdrop-filter:blur(15px);
    opacity:0;
    visibility:hidden;
    transition:.3s;
}

.modal.active{
    opacity:1;
    visibility:visible;
}

.modal-box{
    width:min(430px,100%);
    padding:35px;
    border-radius:25px;
    background:linear-gradient(145deg,#18181d,#09090c);
    border:1px solid #ffffff18;
    box-shadow:0 30px 100px #000;
    transform:scale(.9);
    transition:.3s;
}

.modal.active .modal-box{
    transform:scale(1);
}

.close{
    float:right;
    width:35px;
    height:35px;
    border:0;
    border-radius:50%;
    background:#ffffff0d;
    color:white;
    font-size:20px;
    cursor:pointer;
}

.modal-icon{
    font-size:35px;
    margin:15px 0;
}

.modal h2{
    margin-bottom:8px;
}

.subtitle{
    color:#777;
    font-size:12px;
    margin-bottom:25px;
}

.subtitle strong{
    color:#ff3158;
}

.group{
    margin-bottom:17px;
}

.group label{
    display:block;
    color:#aaa;
    font-size:11px;
    font-weight:bold;
    margin-bottom:8px;
}

.group input{
    width:100%;
    padding:14px;
    border:1px solid #ffffff18;
    border-radius:12px;
    outline:none;
    background:#ffffff08;
    color:white;
}

.group input:focus{
    border-color:#7c3cff;
}

.continue{
    width:100%;
    padding:14px;
    border:0;
    border-radius:12px;
    background:linear-gradient(90deg,#ff3158,#7c3cff);
    color:white;
    font-weight:bold;
    cursor:pointer;
}

.continue:disabled{
    opacity:.6;
    cursor:not-allowed;
}

.error-msg{
    color:#ff6b81;
    font-size:11px;
    margin-top:10px;
    display:none;
}

.note{
    color:#555;
    font-size:9px;
    text-align:center;
    margin-top:15px;
}

footer{
    padding:40px;
    text-align:center;
    color:#444;
    font-size:10px;
    border-top:1px solid #ffffff0d;
}

@media(max-width:800px){
    .package-grid{
        grid-template-columns:1fr;
    }
}

@media(max-width:500px){
    .nav-links{
        display:none;
    }

    .logo{
        margin:auto;
    }

    .modal-box{
        padding:25px 20px;
    }
}
</style>
</head>

<body>

<nav class="navbar">
    <div class="logo">asadraza</div>

    <ul class="nav-links">
        <li><a href="#home">HOME</a></li>
        <li><a href="#followers">FOLLOWERS</a></li>
        <li><a href="#likes">LIKES</a></li>
        <li><a href="admin.html">ADMIN</a></li>
    </ul>
</nav>

<section class="hero" id="home">
    <div class="hero-content">
        <div class="badge">✦ PRACTICE PROJECT — NODE.JS + SQLITE BACKEND</div>

        <h1>
            Grow Your<br>
            Social Presence
        </h1>

        <p>
            Choose a package and submit your username — this demo
            saves data to a real SQLite database via an Express API.
            No password is collected anywhere.
        </p>

        <button class="hero-btn" onclick="scrollToPackages()">
            Explore Packages ↓
        </button>
    </div>
</section>

<section class="packages" id="followers">

    <div class="section-title">
        <span>01 — FOLLOWERS</span>
        <h2>Choose Followers</h2>
        <p>Practice packages</p>
    </div>

    <div class="package-grid">

        <div class="card" data-package="500 Followers">
            <div class="icon">👥</div>
            <h3>STARTER</h3>
            <div class="number">500 <span>followers</span></div>
            <p class="description">Starter package.</p>
            <button class="select-btn">Select Package</button>
        </div>

        <div class="card" data-package="1000 Followers">
            <div class="icon">🔥</div>
            <h3>GROWTH</h3>
            <div class="number">1K <span>followers</span></div>
            <p class="description">Growth package.</p>
            <button class="select-btn">Select Package</button>
        </div>

        <div class="card" data-package="2000 Followers">
            <div class="icon">🚀</div>
            <h3>PRO</h3>
            <div class="number">2K <span>followers</span></div>
            <p class="description">Advanced package.</p>
            <button class="select-btn">Select Package</button>
        </div>

    </div>
</section>

<section class="packages" id="likes">

    <div class="section-title">
        <span>02 — LIKES</span>
        <h2>Choose Likes</h2>
        <p>Practice packages</p>
    </div>

    <div class="package-grid">

        <div class="card" data-package="500 Likes">
            <div class="icon">❤️</div>
            <h3>STARTER</h3>
            <div class="number">500 <span>likes</span></div>
            <p class="description">Starter package.</p>
            <button class="select-btn">Select Package</button>
        </div>

        <div class="card" data-package="1000 Likes">
            <div class="icon">💖</div>
            <h3>GROWTH</h3>
            <div class="number">1K <span>likes</span></div>
            <p class="description">Growth package.</p>
            <button class="select-btn">Select Package</button>
        </div>

        <div class="card" data-package="2000 Likes">
            <div class="icon">💎</div>
            <h3>PRO</h3>
            <div class="number">2K <span>likes</span></div>
            <p class="description">Advanced package.</p>
            <button class="select-btn">Select Package</button>
        </div>

    </div>
</section>

<!-- FORM (username only — no password) -->

<div class="modal" id="modal">

    <div class="modal-box">

        <button class="close" id="close">×</button>

        <div class="modal-icon">📝</div>

        <h2>Continue</h2>

        <p class="subtitle">
            Selected:
            <strong id="selected">—</strong>
        </p>

        <form id="packageForm">

            <div class="group">
                <label>USERNAME</label>

                <input
                    type="text"
                    id="username"
                    placeholder="Enter username"
                    required
                >
            </div>

            <div class="group">
                <label>EMAIL</label>

                <input
                    type="email"
                    id="email"
                    placeholder="Enter email"
                    required
                >
            </div>

            <button class="continue" type="submit" id="submitBtn">
                Continue →
            </button>

            <p class="error-msg" id="errorMsg"></p>

        </form>

        <p class="note">
            This is a practice/demo project. Only a username and package
            choice are saved — no password is ever requested or stored.
        </p>

    </div>
</div>

<footer>
    © 2026 AsadBoost — Practice Project (Node.js + Express + SQLite)
</footer>

<script>
const modal = document.getElementById("modal");
const close = document.getElementById("close");
const selected = document.getElementById("selected");
const username = document.getElementById("username");
const email = document.getElementById("email");
const form = document.getElementById("packageForm");
const submitBtn = document.getElementById("submitBtn");
const errorMsg = document.getElementById("errorMsg");

let currentPackage = "";

document.querySelectorAll(".card").forEach(card => {

    card.querySelector(".select-btn").addEventListener("click", () => {

        currentPackage = card.dataset.package;

        selected.textContent = currentPackage;

        errorMsg.style.display = "none";

        modal.classList.add("active");

        setTimeout(() => {
            username.focus();
        },300);
    });

});

close.onclick = () => {
    modal.classList.remove("active");
};

modal.addEventListener("click", e => {
    if(e.target === modal){
        modal.classList.remove("active");
    }
});

document.addEventListener("keydown", e => {
    if(e.key === "Escape"){
        modal.classList.remove("active");
    }
});

form.addEventListener("submit", async e => {

    e.preventDefault();

    const name = username.value.trim();
    const mail = email.value.trim();

    if(!name || !mail){
        return;
    }

    submitBtn.disabled = true;
    submitBtn.textContent = "Saving...";
    errorMsg.style.display = "none";

    try {
        const res = await fetch("/api/requests", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
                username: name,
                email: mail,
                package: currentPackage
            })
        });

        if(!res.ok){
            const data = await res.json();
            throw new Error(data.error || "Something went wrong.");
        }

        const data = await res.json();

        const url =
            "confirmation.html" +
            "?username=" +
            encodeURIComponent(data.username) +
            "&email=" +
            encodeURIComponent(data.email) +
            "&package=" +
            encodeURIComponent(data.package);

        window.location.href = url;

    } catch(err){
        errorMsg.textContent = err.message;
        errorMsg.style.display = "block";
        submitBtn.disabled = false;
        submitBtn.textContent = "Continue →";
    }
});

function scrollToPackages(){

    document
        .getElementById("followers")
        .scrollIntoView({
            behavior:"smooth"
        });
}
</script>

</body>
</html>

'@
Set-Content -Path "$root\public\index.html" -Value $content_public_index_html -NoNewline

$content_public_admin_html = @'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin — Saved Requests</title>
<style>
*{margin:0;padding:0;box-sizing:border-box;}
body{
    min-height:100vh;
    background:#050507;
    color:white;
    font-family:Arial,sans-serif;
    padding:40px 20px;
}
h1{
    text-align:center;
    background:linear-gradient(90deg,#ff3158,#a855f7,#267cff);
    -webkit-background-clip:text;
    color:transparent;
    margin-bottom:30px;
}
table{
    width:min(800px,100%);
    margin:auto;
    border-collapse:collapse;
    border:1px solid #ffffff15;
    border-radius:12px;
    overflow:hidden;
}
th,td{
    padding:14px;
    text-align:left;
    border-bottom:1px solid #ffffff10;
    font-size:13px;
}
th{
    background:#ffffff08;
    color:#aaa;
    font-size:11px;
    letter-spacing:1px;
}
tr:hover td{
    background:#ffffff05;
}
.del{
    background:#ff315820;
    border:1px solid #ff315850;
    color:#ff6b81;
    padding:6px 12px;
    border-radius:8px;
    cursor:pointer;
    font-size:11px;
}
.empty{
    text-align:center;
    color:#666;
    margin-top:40px;
    font-size:13px;
}
a{
    display:block;
    text-align:center;
    margin-top:30px;
    color:#a855f7;
    font-size:13px;
}
</style>
</head>
<body>

<h1>Saved Requests (Database)</h1>

<table id="tbl" style="display:none">
    <thead>
        <tr>
            <th>ID</th>
            <th>USERNAME</th>
            <th>EMAIL</th>
            <th>PACKAGE</th>
            <th>CREATED AT</th>
            <th></th>
        </tr>
    </thead>
    <tbody id="tbody"></tbody>
</table>

<p class="empty" id="empty">No requests saved yet.</p>

<a href="index.html">← Back to Home</a>

<script>
async function load(){
    const res = await fetch("/api/requests");
    const rows = await res.json();

    const tbody = document.getElementById("tbody");
    const tbl = document.getElementById("tbl");
    const empty = document.getElementById("empty");

    tbody.innerHTML = "";

    if(rows.length === 0){
        tbl.style.display = "none";
        empty.style.display = "block";
        return;
    }

    tbl.style.display = "table";
    empty.style.display = "none";

    rows.forEach(r => {
        const tr = document.createElement("tr");
        tr.innerHTML = `
            <td>${r.id}</td>
            <td>@${r.username}</td>
            <td>${r.email}</td>
            <td>${r.package}</td>
            <td>${r.created_at}</td>
            <td><button class="del" onclick="del(${r.id})">Delete</button></td>
        `;
        tbody.appendChild(tr);
    });
}

async function del(id){
    await fetch("/api/requests/" + id, { method: "DELETE" });
    load();
}

load();
</script>

</body>
</html>

'@
Set-Content -Path "$root\public\admin.html" -Value $content_public_admin_html -NoNewline

$content_public_confirmation_html = @'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Request Confirmed</title>

<style>
*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

body{
    min-height:100vh;
    display:flex;
    justify-content:center;
    align-items:center;
    padding:20px;
    background:
        radial-gradient(circle at 20% 20%,#7c3cff40,transparent 30%),
        radial-gradient(circle at 80% 80%,#ff315830,transparent 30%),
        #050507;
    color:white;
    font-family:Arial,sans-serif;
}

.box{
    width:min(480px,100%);
    padding:40px 28px;
    text-align:center;
    border:1px solid #ffffff15;
    border-radius:28px;
    background:linear-gradient(145deg,#ffffff0d,#ffffff03);
    box-shadow:0 30px 100px #000;
    animation:show .7s ease;
}

@keyframes show{
    from{
        opacity:0;
        transform:translateY(40px) scale(.9);
    }
    to{
        opacity:1;
        transform:translateY(0) scale(1);
    }
}

.check{
    width:80px;
    height:80px;
    display:grid;
    place-items:center;
    margin:auto;
    border-radius:50%;
    background:linear-gradient(135deg,#25d366,#267cff);
    font-size:40px;
}

h1{
    margin-top:25px;
    font-size:30px;
}

.main{
    margin-top:12px;
    color:#888;
    line-height:1.7;
    font-size:14px;
}

.username{
    color:#ff3158;
    font-weight:bold;
}

.package{
    margin-top:25px;
    padding:16px;
    border-radius:13px;
    background:#ffffff08;
    color:#888;
}

.package strong{
    color:white;
}

.status{
    margin-top:25px;
    padding:16px;
    border-radius:13px;
    background:#25d3660d;
    border:1px solid #25d36625;
    color:#72e69a;
    font-size:12px;
    line-height:1.7;
}

.back{
    display:inline-block;
    margin-top:25px;
    padding:14px 27px;
    border-radius:12px;
    background:linear-gradient(90deg,#ff3158,#7c3cff);
    color:white;
    text-decoration:none;
    font-weight:bold;
    font-size:13px;
}
</style>
</head>

<body>

<div class="box">

    <div class="check">✓</div>

    <h1>Request Saved</h1>

    <p class="main">
        Your request for
        <span class="username" id="username">@username</span>
        has been saved to the database.
    </p>

    <div class="package">
        Selected Package:
        <strong id="package">—</strong>
    </div>

    <div class="package">
        Email:
        <strong id="email">—</strong>
    </div>

    <div class="status">
        ✓ Saved via POST /api/requests<br>
        View all saved entries on the <a href="admin.html" style="color:#72e69a">admin page</a>.
    </div>

    <a href="index.html" class="back">
        ← Back to Home
    </a>

</div>

<script>
const params = new URLSearchParams(location.search);

document.getElementById("username").textContent =
    "@" + (params.get("username") || "unknown");

document.getElementById("package").textContent =
    params.get("package") || "—";

document.getElementById("email").textContent =
    params.get("email") || "—";
</script>

</body>
</html>

'@
Set-Content -Path "$root\public\confirmation.html" -Value $content_public_confirmation_html -NoNewline


# Remove old database so the new email column takes effect
if (Test-Path "$root
equests.db") {
    Remove-Item "$root
equests.db" -Force
    Write-Host "Removed old database (schema changed - new email column added)"
}

Write-Host "Files created successfully!"
Write-Host ""
Write-Host "Now run:"
Write-Host "  npm install"
Write-Host "  npm start"
