-- =========================================================
-- Database API Sensor Oseanografi
-- Import lewat phpMyAdmin (tab Import) atau DBeaver.
-- Aman dijalankan pada database yang sudah ada: memakai IF NOT EXISTS,
-- sehingga tabel data_sensor beserta isinya TIDAK dihapus.
-- =========================================================
CREATE DATABASE IF NOT EXISTS oseanografi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE oseanografi;

-- ---------------------------------------------------------
-- Tabel data sensor (disusun dari kolom yang dipakai api_sensor.php).
-- Jika tabel Anda sudah ada, bagian ini otomatis dilewati.
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS data_sensor (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    id_perangkat     VARCHAR(50)  NOT NULL,
    suhu_air         DECIMAL(5,2) NOT NULL,
    tinggi_gelombang DECIMAL(5,2) NOT NULL,
    tegangan_baterai DECIMAL(5,2) NOT NULL,
    waktu_rekam      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_waktu_rekam (waktu_rekam)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Tabel TOKEN API (BARU)
--   token_hash  : SHA-256 dari token. Token asli tidak pernah disimpan.
--   hak         : perangkat = hanya kirim data (POST) untuk id_perangkat-nya sendiri
--                 pembaca   = hanya melihat data (GET)
--                 admin     = semua method (GET, POST, PUT, DELETE)
--   aktif       : 0 = token dicabut
--   kedaluwarsa : NULL = tidak pernah kedaluwarsa
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS api_token (
    id_token     INT AUTO_INCREMENT PRIMARY KEY,
    nama         VARCHAR(100) NOT NULL,
    token_hash   CHAR(64)     NOT NULL,
    hak          ENUM('perangkat','pembaca','admin') NOT NULL,
    id_perangkat VARCHAR(50)  NULL,
    aktif        TINYINT(1)   NOT NULL DEFAULT 1,
    kedaluwarsa  DATETIME     NULL,
    dibuat_pada  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_api_token_hash UNIQUE (token_hash),
    CONSTRAINT ck_token_perangkat CHECK (hak <> 'perangkat' OR id_perangkat IS NOT NULL)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Token demo (hanya hash yang ditulis di sini; token aslinya diberikan terpisah).
-- Untuk produksi, hapus baris ini dan buat token sendiri dengan:  php server/buat_token.php
-- ---------------------------------------------------------
INSERT INTO api_token (nama, token_hash, hak, id_perangkat) VALUES
('Demo - Smart Buoy 01', '4d4095039789eef30100be88928d65416a53c877e8ab7c27411faa353809aaec', 'perangkat', 'BUOY-01'),
('Demo - Dashboard',     '282d3e89292e4b926e9fb4293bd7cd21d53c4bc4e67cb5ab44f6e16db5f38540', 'pembaca',   NULL),
('Demo - Admin',         '8fb2d0ce2dca6ee5dadc6594bd640fc1e12b1764bf1fa9674243efeaa5b779d2', 'admin',     NULL);
