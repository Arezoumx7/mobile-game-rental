-- 1. Membuat Database
CREATE DATABASE IF NOT EXISTS pdam_db;
USE pdam_db;

-- 2. Tabel Users (Untuk Login)
CREATE TABLE users (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(50) NOT NULL,
    role ENUM('Admin', 'Pelanggan') NOT NULL
);

-- 3. Tabel Golongan (Untuk Tarif Air)
CREATE TABLE golongan (
    id_golongan INT AUTO_INCREMENT PRIMARY KEY,
    nama_golongan VARCHAR(50) NOT NULL,
    tarif_dasar DOUBLE DEFAULT 0,    -- Untuk penggunaan 0-10 m3
    tarif_menengah DOUBLE DEFAULT 0, -- Untuk penggunaan 11-20 m3
    tarif_atas DOUBLE DEFAULT 0,     -- Untuk penggunaan > 20 m3
    biaya_beban DOUBLE DEFAULT 0     -- Biaya administrasi tetap
);

-- 4. Tabel Pelanggan
CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT,                     -- Relasi ke login user
    id_golongan INT,                 -- Relasi ke tarif
    nama_pelanggan VARCHAR(100) NOT NULL,
    alamat TEXT,
    no_meteran VARCHAR(20) UNIQUE,
    FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
    FOREIGN KEY (id_golongan) REFERENCES golongan(id_golongan) ON DELETE SET NULL
);

-- 5. Tabel Transaksi (Sinkron dengan Unit 7 & 8)
CREATE TABLE transaksi (
    id_transaksi INT AUTO_INCREMENT PRIMARY KEY,
    id_pelanggan INT,
    bulan VARCHAR(2),                -- Format '01' - '12'
    tahun VARCHAR(4),                -- Format '2026'
    meter_awal DOUBLE DEFAULT 0,
    meter_akhir DOUBLE DEFAULT 0,
    total_bayar DOUBLE DEFAULT 0,
    status_bayar ENUM('Belum Lunas', 'Lunas') DEFAULT 'Belum Lunas', -- Sesuai Unit 8 fixed
    FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan) ON DELETE CASCADE
);

-- 6. Data Awal (Setup Awal)
INSERT INTO users (username, password, role) VALUES ('admin', 'admin', 'Admin');

INSERT INTO golongan (nama_golongan, tarif_dasar, tarif_menengah, tarif_atas, biaya_beban) 
VALUES ('R1 - Rumah Tangga', 2000, 3500, 5000, 10000);
db_pdam