-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 29, 2026 at 12:21 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `oseanografi`
--

-- --------------------------------------------------------

--
-- Table structure for table `api_token`
--

CREATE TABLE `api_token` (
  `id_token` int(11) NOT NULL,
  `nama` varchar(100) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `hak` enum('perangkat','pembaca','admin') NOT NULL,
  `id_perangkat` varchar(50) DEFAULT NULL,
  `aktif` tinyint(1) NOT NULL DEFAULT 1,
  `kedaluwarsa` datetime DEFAULT NULL,
  `dibuat_pada` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Dumping data for table `api_token`
--

INSERT INTO `api_token` (`id_token`, `nama`, `token_hash`, `hak`, `id_perangkat`, `aktif`, `kedaluwarsa`, `dibuat_pada`) VALUES
(1, 'Demo - Smart Buoy 01', '4d4095039789eef30100be88928d65416a53c877e8ab7c27411faa353809aaec', 'perangkat', 'BUOY-01', 1, NULL, '2026-11-28 08:37:55'),
(2, 'Demo - Dashboard', '282d3e89292e4b926e9fb4293bd7cd21d53c4bc4e67cb5ab44f6e16db5f38540', 'pembaca', NULL, 1, NULL, '2026-11-28 08:37:55'),
(3, 'Demo - Admin', '8fb2d0ce2dca6ee5dadc6594bd640fc1e12b1764bf1fa9674243efeaa5b779d2', 'admin', NULL, 1, NULL, '2026-11-28 08:37:55'),
(11, 'Admin Postman', '57d04c9ce010e964171d6274ef79b25cb01ed250f63d7a3ebd416422c42d3977', 'admin', NULL, 1, NULL, '2026-11-29 09:39:55');

-- --------------------------------------------------------

--
-- Table structure for table `data_sensor`
--

CREATE TABLE `data_sensor` (
  `id` int(11) NOT NULL,
  `id_perangkat` varchar(50) NOT NULL,
  `suhu_air` decimal(5,2) NOT NULL,
  `tinggi_gelombang` decimal(5,2) NOT NULL,
  `tegangan_baterai` decimal(5,2) NOT NULL,
  `waktu_rekam` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `data_sensor`
--

INSERT INTO `data_sensor` (`id`, `id_perangkat`, `suhu_air`, `tinggi_gelombang`, `tegangan_baterai`, `waktu_rekam`) VALUES
(1, 'BUOY-01', 28.40, 0.60, 12.30, '2026-11-29 09:46:13');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `api_token`
--
ALTER TABLE `api_token`
  ADD PRIMARY KEY (`id_token`),
  ADD UNIQUE KEY `uq_api_token_hash` (`token_hash`);

--
-- Indexes for table `data_sensor`
--
ALTER TABLE `data_sensor`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_waktu_rekam` (`waktu_rekam`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `api_token`
--
ALTER TABLE `api_token`
  MODIFY `id_token` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `data_sensor`
--
ALTER TABLE `data_sensor`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
