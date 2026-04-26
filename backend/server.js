const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const jwt = require('jsonwebtoken');
const cors = require('cors');
const bodyParser = require('body-parser');
const path = require('path');

const app = express();
const PORT = 5000;
const SECRET_KEY = "kunci_rahasia_hampers_ramadhan";

// Koneksi Database
const dbPath = path.resolve(__dirname, 'hampers.db');
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) console.error('Gagal koneksi DB:', err.message);
  else console.log('Terhubung ke SQLite: hampers.db');
});

app.use(cors());
app.use(bodyParser.json());

// Inisialisasi Tabel
db.serialize(() => {
  // Tabel Users
  db.run(`CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    role TEXT DEFAULT 'user'
  )`);

  // Tabel Hampers
  db.run(`CREATE TABLE IF NOT EXISTS hampers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    description TEXT,
    price REAL NOT NULL,
    stock INTEGER DEFAULT 0,
    image_url TEXT,
    category TEXT DEFAULT 'Umum',
    is_featured INTEGER DEFAULT 0
  )`);

  // Buat Admin Default jika belum ada
  db.get("SELECT * FROM users WHERE email = 'admin@hampers.id'", (err, row) => {
    if (!row) {
      db.run("INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)", 
        ['Administrator', 'admin@hampers.id', 'admin123', 'admin']);
    }
  });
});

// Middleware Auth
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];
  if (!token) return res.status(401).json({ success: false, message: "Akses ditolak" });

  jwt.verify(token, SECRET_KEY, (err, user) => {
    if (err) return res.status(403).json({ success: false, message: "Token tidak valid" });
    req.user = user;
    next();
  });
};

// --- API AUTH ---

app.post('/api/auth/register', (req, res) => {
  const { name, email, password } = req.body;
  db.run("INSERT INTO users (name, email, password) VALUES (?, ?, ?)", [name, email, password], function(err) {
    if (err) return res.status(400).json({ success: false, message: "Email sudah terdaftar" });
    res.json({ success: true, message: "Registrasi berhasil, silakan login" });
  });
});

app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;
  db.get("SELECT * FROM users WHERE email = ? AND password = ?", [email, password], (err, user) => {
    if (!user) return res.status(401).json({ success: false, message: "Email atau Password salah" });
    
    const accessToken = jwt.sign({ id: user.id, email: user.email, role: user.role }, SECRET_KEY, { expiresIn: '24h' });
    res.json({
      success: true,
      message: "Selamat datang kembali",
      data: {
        accessToken,
        user: { id: user.id, name: user.name, email: user.email, role: user.role }
      }
    });
  });
});

app.post('/api/auth/logout', (req, res) => {
  res.json({ success: true, message: "Logout berhasil" });
});

// --- API HAMPERS ---

app.get('/api/categories', (req, res) => {
  db.all("SELECT DISTINCT category FROM hampers WHERE category IS NOT NULL", (err, rows) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    const categories = rows.map(row => row.category);
    res.json({ success: true, data: categories });
  });
});

app.get('/api/hampers', (req, res) => {
  const { category, search } = req.query;
  let query = "SELECT * FROM hampers WHERE 1=1";
  let params = [];

  if (category) {
    query += " AND category = ?";
    params.push(category);
  }
  if (search) {
    query += " AND name LIKE ?";
    params.push(`%${search}%`);
  }

  db.all(query, params, (err, rows) => {
    if (err) return res.status(500).json({ success: false, message: err.message });
    res.json({ success: true, data: rows });
  });
});

app.post('/api/hampers', authenticateToken, (req, res) => {
  if (req.user.role !== 'admin') return res.status(403).json({ success: false, message: "Hanya admin" });
  
  const { name, description, price, stock, image_url, category, is_featured } = req.body;
  db.run(`INSERT INTO hampers (name, description, price, stock, image_url, category, is_featured) 
          VALUES (?, ?, ?, ?, ?, ?, ?)`, 
          [name, description, price, stock, image_url, category, is_featured ? 1 : 0], 
          function(err) {
    if (err) return res.status(500).json({ success: false, message: err.message });
    res.json({ success: true, message: "Hampers berhasil ditambahkan" });
  });
});

app.put('/api/hampers/:id', authenticateToken, (req, res) => {
  if (req.user.role !== 'admin') return res.status(403).json({ success: false, message: "Hanya admin" });
  
  const { name, description, price, stock, image_url, category, is_featured } = req.body;
  db.run(`UPDATE hampers SET name=?, description=?, price=?, stock=?, image_url=?, category=?, is_featured=? WHERE id=?`, 
          [name, description, price, stock, image_url, category, is_featured ? 1 : 0, req.params.id], 
          function(err) {
    if (err) return res.status(500).json({ success: false, message: err.message });
    res.json({ success: true, message: "Hampers berhasil diperbarui" });
  });
});

app.delete('/api/hampers/:id', authenticateToken, (req, res) => {
  if (req.user.role !== 'admin') return res.status(403).json({ success: false, message: "Hanya admin" });
  db.run("DELETE FROM hampers WHERE id = ?", req.params.id, function(err) {
    if (err) return res.status(500).json({ success: false, message: err.message });
    res.json({ success: true, message: "Hampers berhasil dihapus" });
  });
});

app.listen(PORT, () => {
  console.log(`Server Backend berjalan di: http://localhost:${PORT}`);
  console.log(`Akun Admin Default: admin@hampers.id / admin123`);
});
