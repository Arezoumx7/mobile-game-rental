const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');

const app = express();
app.use(cors());
app.use(express.json());

// Sesuaikan konfigurasi MySQL / HeidiSQL Anda di sini
const pool = mysql.createPool({
  host: 'localhost',
  port: 3308,
  user: 'root',
  password: '',
  database: 'board_game_rental',
});

// Register / Add User baru
app.post('/api/users/register', async (req, res) => {
  try {
    const { name, email, password, role = 'user', phone, address, store_name } = req.body;
    if (!name || !email || !password) {
      return res.status(400).json({ message: 'Nama, email, dan password wajib diisi' });
    }
    const id = `${role}-${Date.now()}`;
    await pool.query(
      `INSERT INTO users (id, name, email, password_hash, role, phone, address, store_name)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [id, name, email, password, role, phone || null, address || null, store_name || null]
    );
    res.status(201).json({ id, name, email, role, phone, address, store_name });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// Login User
app.post('/api/users/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const [rows] = await pool.query(
      'SELECT id, name, email, role, phone, address, latitude, longitude, store_name FROM users WHERE email = ? AND password_hash = ?',
      [email, password]
    );
    if (rows.length === 0) {
      return res.status(401).json({ message: 'Email atau password salah' });
    }
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// Ambil semua user
app.get('/api/users', async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT id, name, email, role, phone, address, latitude, longitude, store_name FROM users'
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

const PORT = 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`API Board Game Rental berjalan di http://0.0.0.0:${PORT}`);
});
