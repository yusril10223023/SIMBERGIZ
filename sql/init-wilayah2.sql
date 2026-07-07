-- Wilayah 2: Database Wilayah 2
-- Domain SIMBERGIZ: Penerima Manfaat, Standar Gizi, Distribusi Logistik

CREATE SCHEMA IF NOT EXISTS penerima;
CREATE TABLE penerima.data_penerima (
    nik VARCHAR(16) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    kategori VARCHAR(20) NOT NULL CHECK (kategori IN ('Anak Sekolah', 'Ibu Hamil', 'Lansia')),
    alamat TEXT NOT NULL,
    wilayah VARCHAR(50) NOT NULL DEFAULT 'Wilayah 2',
    status VARCHAR(20) NOT NULL DEFAULT 'Aktif' CHECK (status IN ('Aktif', 'Nonaktif'))
);

INSERT INTO penerima.data_penerima VALUES
('32020100020001', 'Budi Santoso', 'Anak Sekolah', 'Jl. Pahlawan No. 3, Kec. Bandung', 'Wilayah 2', 'Aktif'),
('32020100020002', 'Dewi Sartika', 'Ibu Hamil', 'Jl. Gatot Subroto No. 7, Kec. Bandung', 'Wilayah 2', 'Aktif'),
('32020100020003', 'Eko Prasetyo', 'Lansia', 'Jl. Ahmad Yani No. 15, Kec. Bandung', 'Wilayah 2', 'Nonaktif');

CREATE SCHEMA IF NOT EXISTS gizi;
CREATE TABLE gizi.menu_makanan (
    kode_menu VARCHAR(20) PRIMARY KEY,
    nama_menu VARCHAR(100) NOT NULL,
    kalori DECIMAL(8,2) NOT NULL,
    protein DECIMAL(8,2) NOT NULL,
    karbohidrat DECIMAL(8,2) NOT NULL,
    lemak DECIMAL(8,2) NOT NULL,
    status_validasi VARCHAR(20) NOT NULL DEFAULT 'Menunggu' CHECK (status_validasi IN ('Tervalidasi', 'Menunggu'))
);

INSERT INTO gizi.menu_makanan VALUES
('MNU-W2-001', 'Nasi Rendang Telur', 520.00, 30.00, 55.00, 18.00, 'Tervalidasi'),
('MNU-W2-002', 'Sop Ikan Tahu', 380.00, 22.00, 40.00, 8.00, 'Tervalidasi');

CREATE SCHEMA IF NOT EXISTS distribusi;
CREATE TABLE distribusi.stok_bahan (
    kode_bahan VARCHAR(20) PRIMARY KEY,
    nama_bahan VARCHAR(100) NOT NULL,
    jumlah_stok DECIMAL(10,2) NOT NULL,
    satuan VARCHAR(10) NOT NULL,
    tanggal_exp DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Tersedia' CHECK (status IN ('Tersedia', 'Habis', 'Kadaluarsa'))
);

INSERT INTO distribusi.stok_bahan VALUES
('BHN-W2-001', 'Beras Merah', 350.00, 'kg', '2026-11-30', 'Tersedia'),
('BHN-W2-002', 'Ikan Segar', 150.00, 'kg', '2026-07-20', 'Kadaluarsa');
