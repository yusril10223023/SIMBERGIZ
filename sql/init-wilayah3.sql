-- Wilayah 3: Database Wilayah 3
-- Domain SIMBERGIZ: Penerima Manfaat, Standar Gizi, Distribusi Logistik

CREATE SCHEMA IF NOT EXISTS penerima;
CREATE TABLE penerima.data_penerima (
    nik VARCHAR(16) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    kategori VARCHAR(20) NOT NULL CHECK (kategori IN ('Anak Sekolah', 'Ibu Hamil', 'Lansia')),
    alamat TEXT NOT NULL,
    wilayah VARCHAR(50) NOT NULL DEFAULT 'Wilayah 3',
    status VARCHAR(20) NOT NULL DEFAULT 'Aktif' CHECK (status IN ('Aktif', 'Nonaktif'))
);

INSERT INTO penerima.data_penerima VALUES
('32030100030001', 'Citra Lestari', 'Anak Sekolah', 'Jl. Anggrek No. 2, Kec. Surabaya', 'Wilayah 3', 'Aktif'),
('32030100030002', 'Hendra Gunawan', 'Lansia', 'Jl. Mawar No. 8, Kec. Surabaya', 'Wilayah 3', 'Aktif'),
('32030100030003', 'Fitri Handayani', 'Ibu Hamil', 'Jl. Melati No. 12, Kec. Surabaya', 'Wilayah 3', 'Aktif'),
('32030100030004', 'Agus Wijaya', 'Anak Sekolah', 'Jl. Kenanga No. 5, Kec. Surabaya', 'Wilayah 3', 'Nonaktif');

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
('MNU-W3-001', 'Nasi Goreng Telur', 480.00, 20.00, 60.00, 15.00, 'Tervalidasi'),
('MNU-W3-002', 'Sayur Bening Tahu', 320.00, 18.00, 50.00, 6.00, 'Tervalidasi'),
('MNU-W3-003', 'Puding Susu', 280.00, 12.00, 40.00, 8.00, 'Menunggu');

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
('BHN-W3-001', 'Telur Ayam', 500.00, 'butir', '2026-09-10', 'Tersedia'),
('BHN-W3-002', 'Tempe', 300.00, 'kg', '2026-08-01', 'Tersedia'),
('BHN-W3-003', 'Susu UHT', 200.00, 'liter', '2026-10-15', 'Tersedia');
