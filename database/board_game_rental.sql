CREATE DATABASE IF NOT EXISTS board_game_rental;
USE board_game_rental;

CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(64) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin', 'owner', 'user') NOT NULL DEFAULT 'user',
  phone VARCHAR(30),
  address TEXT,
  latitude DOUBLE,
  longitude DOUBLE,
  store_name VARCHAR(120),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS board_games (
  id VARCHAR(64) PRIMARY KEY,
  owner_id VARCHAR(64) NOT NULL,
  title VARCHAR(150) NOT NULL,
  description TEXT,
  category VARCHAR(60) NOT NULL,
  min_players INT NOT NULL DEFAULT 2,
  max_players INT NOT NULL DEFAULT 4,
  duration_minutes INT NOT NULL DEFAULT 60,
  price_per_day DECIMAL(12,2) NOT NULL,
  deposit_amount DECIMAL(12,2) NOT NULL,
  purchase_price DECIMAL(12,2) NOT NULL DEFAULT 0,
  is_indoor_recommended BOOLEAN NOT NULL DEFAULT TRUE,
  is_available BOOLEAN NOT NULL DEFAULT TRUE,
  FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS rentals (
  id VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  owner_id VARCHAR(64) NOT NULL,
  board_game_id VARCHAR(64) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  returned_date DATE NULL,
  rental_price_total DECIMAL(12,2) NOT NULL,
  deposit_amount DECIMAL(12,2) NOT NULL,
  shipping_fee DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_paid DECIMAL(12,2) NOT NULL,
  status ENUM('pending', 'active', 'returned', 'overdue', 'cancelled') NOT NULL DEFAULT 'pending',
  notes TEXT,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (owner_id) REFERENCES users(id),
  FOREIGN KEY (board_game_id) REFERENCES board_games(id)
);

-- Seed data awal
INSERT IGNORE INTO users (id, name, email, password_hash, role, phone, address, latitude, longitude, store_name) VALUES
('admin-1', 'Admin Sistem', 'admin@boardgamerental.id', 'admin123', 'admin', '081111111111', NULL, NULL, NULL, NULL),
('owner-1', 'Budi Santoso', 'budi@meeplehouse.id', 'owner123', 'owner', '081234567890', 'Jl. Soekarno Hatta No. 45, Malang', -7.9467, 112.6157, 'Meeple House Malang'),
('user-1', 'Andi Wijaya', 'andi@student.ub.ac.id', 'user123', 'user', '085612345678', 'Jl. Veteran No. 10, Malang', -7.9553, 112.6145, NULL);
