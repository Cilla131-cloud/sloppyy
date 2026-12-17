-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 16 Des 2026 pada 14.19
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `sloppyy`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `bahan`
--

CREATE TABLE `bahan` (
  `bahan_ID` int(11) NOT NULL,
  `nama_bahan` varchar(100) NOT NULL,
  `satuan` varchar(50) NOT NULL,
  `quantity` decimal(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `bahan_setengah_jadi`
--

CREATE TABLE `bahan_setengah_jadi` (
  `bsj_ID` int(11) NOT NULL,
  `nama_bsj` varchar(100) NOT NULL,
  `satuan` varchar(50) NOT NULL,
  `quantity` decimal(10,2) NOT NULL DEFAULT 0.00,
  `safety_stock` decimal(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `customer`
--

CREATE TABLE `customer` (
  `no_telepon` varchar(20) NOT NULL,
  `nama_customer` varchar(50) NOT NULL,
  `alamat` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `invoice`
--

CREATE TABLE `invoice` (
  `invoice_ID` int(11) NOT NULL,
  `tanggal_invoice` datetime NOT NULL DEFAULT current_timestamp(),
  `harga_total` decimal(10,2) NOT NULL DEFAULT 0.00,
  `quantity` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `menu`
--

CREATE TABLE `menu` (
  `menu_ID` int(11) NOT NULL,
  `nama_menu` varchar(100) NOT NULL,
  `harga` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `menu_bahan`
--

CREATE TABLE `menu_bahan` (
  `menu_id` int(11) NOT NULL,
  `bahan_id` int(11) NOT NULL,
  `quantity` decimal(10,2) NOT NULL,
  `satuan` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `menu_bahan_setengah_jadi`
--

CREATE TABLE `menu_bahan_setengah_jadi` (
  `id` int(11) NOT NULL,
  `menu_id` int(11) NOT NULL,
  `semi_id` int(11) NOT NULL,
  `qty_per_porsi` decimal(10,2) NOT NULL DEFAULT 1.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `opname`
--

CREATE TABLE `opname` (
  `opname_ID` int(11) NOT NULL,
  `nama_bahan_cek` varchar(100) DEFAULT NULL,
  `stok_awal` decimal(10,2) DEFAULT NULL,
  `stok_akhir` decimal(10,2) NOT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `bahan_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Trigger `opname`
--
DELIMITER $$
CREATE TRIGGER `trg_opname_ai` AFTER INSERT ON `opname` FOR EACH ROW BEGIN
    UPDATE bahan SET quantity = NEW.stok_akhir
    WHERE bahan_id = NEW.bahan_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_opname_bi` BEFORE INSERT ON `opname` FOR EACH ROW BEGIN
    DECLARE v_stok DECIMAL(10,2);
    DECLARE v_nama VARCHAR(100);
    SELECT quantity, nama_bahan INTO v_stok, v_nama
    FROM bahan WHERE bahan_id = NEW.bahan_id;
    SET NEW.stok_awal = v_stok;
    SET NEW.nama_bahan_cek = v_nama;
    SET NEW.quantity = NEW.stok_akhir - v_stok;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `payment`
--

CREATE TABLE `payment` (
  `payment_ID` int(11) NOT NULL,
  `metode` varchar(30) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `tanggal` datetime NOT NULL DEFAULT current_timestamp(),
  `invoice_ID` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `produksi_semi_bahan`
--

CREATE TABLE `produksi_semi_bahan` (
  `id` int(11) NOT NULL,
  `semi_id` int(11) NOT NULL,
  `qty_dibuat` decimal(10,2) NOT NULL,
  `bahan_id` int(11) DEFAULT NULL,
  `qty_bahan_pakai` decimal(10,2) NOT NULL DEFAULT 0.00,
  `tanggal` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `sistem_po`
--

CREATE TABLE `sistem_po` (
  `PO_ID` int(11) NOT NULL,
  `tanggal_order` date NOT NULL,
  `tanggal_pengambilan` date NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `no_telepon` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `sub_invoice`
--

CREATE TABLE `sub_invoice` (
  `invoice_ID` int(11) NOT NULL,
  `menu_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Trigger `sub_invoice`
--
DELIMITER $$
CREATE TRIGGER `trg_sub_invoice_ad` AFTER DELETE ON `sub_invoice` FOR EACH ROW BEGIN
    UPDATE bahan b
    JOIN menu_bahan mb ON mb.bahan_id = b.bahan_id
    SET b.quantity = b.quantity + (mb.quantity * OLD.quantity)
    WHERE mb.menu_id = OLD.menu_id;
    UPDATE invoice
    SET harga_total = harga_total - OLD.subtotal,
        quantity = quantity - OLD.quantity
    WHERE invoice_id = OLD.invoice_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_sub_invoice_ai` AFTER INSERT ON `sub_invoice` FOR EACH ROW BEGIN
    UPDATE bahan b
    JOIN menu_bahan mb ON mb.bahan_id = b.bahan_id
    SET b.quantity = b.quantity - (mb.quantity * NEW.quantity)
    WHERE mb.menu_id = NEW.menu_id;
    UPDATE invoice
    SET harga_total = harga_total + NEW.subtotal,
        quantity = quantity + NEW.quantity
    WHERE invoice_id = NEW.invoice_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_sub_invoice_bi` BEFORE INSERT ON `sub_invoice` FOR EACH ROW BEGIN
    DECLARE v_harga DECIMAL(10,2);
    DECLARE v_kurang INT;
    SELECT harga INTO v_harga FROM menu WHERE menu_id = NEW.menu_id;
    SET NEW.subtotal = v_harga * NEW.quantity;
    SELECT COUNT(*) INTO v_kurang
    FROM menu_bahan mb
    JOIN bahan b ON b.bahan_id = mb.bahan_id
    WHERE mb.menu_id = NEW.menu_id
      AND b.quantity < mb.quantity * NEW.quantity;
    IF v_kurang > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stok bahan tidak cukup untuk menu ini';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `sub_po`
--

CREATE TABLE `sub_po` (
  `menu_ID` int(11) NOT NULL,
  `PO_ID` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `subtotal` decimal(10,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Trigger `sub_po`
--
DELIMITER $$
CREATE TRIGGER `trg_sub_po_bi` BEFORE INSERT ON `sub_po` FOR EACH ROW BEGIN
    DECLARE v_harga DECIMAL(10,2);
    SELECT harga INTO v_harga FROM menu WHERE menu_id = NEW.menu_id;
    SET NEW.subtotal = v_harga * NEW.quantity;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `supplier`
--

CREATE TABLE `supplier` (
  `supplier_ID` int(11) NOT NULL,
  `nama_supplier` varchar(100) NOT NULL,
  `alamat` varchar(250) DEFAULT NULL,
  `no_telepon` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `supply`
--

CREATE TABLE `supply` (
  `supplier_id` int(11) NOT NULL,
  `bahan_id` int(11) NOT NULL,
  `tanggal` datetime NOT NULL DEFAULT current_timestamp(),
  `quantity` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Trigger `supply`
--
DELIMITER $$
CREATE TRIGGER `trg_supply_ai` AFTER INSERT ON `supply` FOR EACH ROW BEGIN
    UPDATE bahan SET quantity = quantity + NEW.quantity
    WHERE bahan_id = NEW.bahan_id;
END
$$
DELIMITER ;

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `bahan`
--
ALTER TABLE `bahan`
  ADD PRIMARY KEY (`bahan_ID`);

--
-- Indeks untuk tabel `bahan_setengah_jadi`
--
ALTER TABLE `bahan_setengah_jadi`
  ADD PRIMARY KEY (`bsj_ID`);

--
-- Indeks untuk tabel `customer`
--
ALTER TABLE `customer`
  ADD PRIMARY KEY (`no_telepon`);

--
-- Indeks untuk tabel `invoice`
--
ALTER TABLE `invoice`
  ADD PRIMARY KEY (`invoice_ID`);

--
-- Indeks untuk tabel `menu`
--
ALTER TABLE `menu`
  ADD PRIMARY KEY (`menu_ID`);

--
-- Indeks untuk tabel `menu_bahan`
--
ALTER TABLE `menu_bahan`
  ADD PRIMARY KEY (`menu_id`,`bahan_id`),
  ADD KEY `bahan_id` (`bahan_id`);

--
-- Indeks untuk tabel `menu_bahan_setengah_jadi`
--
ALTER TABLE `menu_bahan_setengah_jadi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `menu_id` (`menu_id`),
  ADD KEY `semi_id` (`semi_id`);

--
-- Indeks untuk tabel `opname`
--
ALTER TABLE `opname`
  ADD PRIMARY KEY (`opname_ID`),
  ADD KEY `bahan_id` (`bahan_id`);

--
-- Indeks untuk tabel `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`payment_ID`),
  ADD UNIQUE KEY `invoice_ID` (`invoice_ID`);

--
-- Indeks untuk tabel `produksi_semi_bahan`
--
ALTER TABLE `produksi_semi_bahan`
  ADD PRIMARY KEY (`id`),
  ADD KEY `semi_id` (`semi_id`),
  ADD KEY `bahan_id` (`bahan_id`);

--
-- Indeks untuk tabel `sistem_po`
--
ALTER TABLE `sistem_po`
  ADD PRIMARY KEY (`PO_ID`),
  ADD KEY `no_telepon` (`no_telepon`);

--
-- Indeks untuk tabel `sub_invoice`
--
ALTER TABLE `sub_invoice`
  ADD PRIMARY KEY (`invoice_ID`,`menu_id`),
  ADD KEY `menu_id` (`menu_id`);

--
-- Indeks untuk tabel `sub_po`
--
ALTER TABLE `sub_po`
  ADD PRIMARY KEY (`menu_ID`,`PO_ID`),
  ADD KEY `PO_ID` (`PO_ID`);

--
-- Indeks untuk tabel `supplier`
--
ALTER TABLE `supplier`
  ADD PRIMARY KEY (`supplier_ID`);

--
-- Indeks untuk tabel `supply`
--
ALTER TABLE `supply`
  ADD PRIMARY KEY (`supplier_id`,`bahan_id`,`tanggal`),
  ADD KEY `bahan_id` (`bahan_id`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `bahan`
--
ALTER TABLE `bahan`
  MODIFY `bahan_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `bahan_setengah_jadi`
--
ALTER TABLE `bahan_setengah_jadi`
  MODIFY `bsj_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `invoice`
--
ALTER TABLE `invoice`
  MODIFY `invoice_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `menu`
--
ALTER TABLE `menu`
  MODIFY `menu_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `menu_bahan_setengah_jadi`
--
ALTER TABLE `menu_bahan_setengah_jadi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `opname`
--
ALTER TABLE `opname`
  MODIFY `opname_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `payment`
--
ALTER TABLE `payment`
  MODIFY `payment_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `produksi_semi_bahan`
--
ALTER TABLE `produksi_semi_bahan`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `sistem_po`
--
ALTER TABLE `sistem_po`
  MODIFY `PO_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `supplier`
--
ALTER TABLE `supplier`
  MODIFY `supplier_ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `menu_bahan`
--
ALTER TABLE `menu_bahan`
  ADD CONSTRAINT `menu_bahan_ibfk_1` FOREIGN KEY (`menu_id`) REFERENCES `menu` (`menu_ID`) ON DELETE CASCADE,
  ADD CONSTRAINT `menu_bahan_ibfk_2` FOREIGN KEY (`bahan_id`) REFERENCES `bahan` (`bahan_ID`);

--
-- Ketidakleluasaan untuk tabel `menu_bahan_setengah_jadi`
--
ALTER TABLE `menu_bahan_setengah_jadi`
  ADD CONSTRAINT `menu_bahan_setengah_jadi_ibfk_1` FOREIGN KEY (`menu_id`) REFERENCES `menu` (`menu_ID`) ON DELETE CASCADE,
  ADD CONSTRAINT `menu_bahan_setengah_jadi_ibfk_2` FOREIGN KEY (`semi_id`) REFERENCES `bahan_setengah_jadi` (`bsj_ID`);

--
-- Ketidakleluasaan untuk tabel `opname`
--
ALTER TABLE `opname`
  ADD CONSTRAINT `opname_ibfk_1` FOREIGN KEY (`bahan_id`) REFERENCES `bahan` (`bahan_ID`);

--
-- Ketidakleluasaan untuk tabel `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `payment_ibfk_1` FOREIGN KEY (`invoice_ID`) REFERENCES `invoice` (`invoice_ID`);

--
-- Ketidakleluasaan untuk tabel `produksi_semi_bahan`
--
ALTER TABLE `produksi_semi_bahan`
  ADD CONSTRAINT `produksi_semi_bahan_ibfk_1` FOREIGN KEY (`semi_id`) REFERENCES `bahan_setengah_jadi` (`bsj_ID`),
  ADD CONSTRAINT `produksi_semi_bahan_ibfk_2` FOREIGN KEY (`bahan_id`) REFERENCES `bahan` (`bahan_ID`);

--
-- Ketidakleluasaan untuk tabel `sistem_po`
--
ALTER TABLE `sistem_po`
  ADD CONSTRAINT `sistem_po_ibfk_1` FOREIGN KEY (`no_telepon`) REFERENCES `customer` (`no_telepon`);

--
-- Ketidakleluasaan untuk tabel `sub_invoice`
--
ALTER TABLE `sub_invoice`
  ADD CONSTRAINT `sub_invoice_ibfk_1` FOREIGN KEY (`invoice_ID`) REFERENCES `invoice` (`invoice_ID`),
  ADD CONSTRAINT `sub_invoice_ibfk_2` FOREIGN KEY (`menu_id`) REFERENCES `menu` (`menu_ID`);

--
-- Ketidakleluasaan untuk tabel `sub_po`
--
ALTER TABLE `sub_po`
  ADD CONSTRAINT `sub_po_ibfk_1` FOREIGN KEY (`menu_ID`) REFERENCES `menu` (`menu_ID`),
  ADD CONSTRAINT `sub_po_ibfk_2` FOREIGN KEY (`PO_ID`) REFERENCES `sistem_po` (`PO_ID`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `supply`
--
ALTER TABLE `supply`
  ADD CONSTRAINT `supply_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `supplier` (`supplier_ID`),
  ADD CONSTRAINT `supply_ibfk_2` FOREIGN KEY (`bahan_id`) REFERENCES `bahan` (`bahan_ID`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
