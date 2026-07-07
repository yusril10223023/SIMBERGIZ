-- Wilayah 1: Database Wilayah 1
-- Domain SIMBERGIZ: Penerima Manfaat, Standar Gizi, Distribusi Logistik

CREATE SCHEMA IF NOT EXISTS penerima;
CREATE TABLE penerima.data_penerima (
    nik VARCHAR(16) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    kategori VARCHAR(20) NOT NULL CHECK (kategori IN ('Anak Sekolah', 'Ibu Hamil', 'Lansia')),
    alamat TEXT NOT NULL,
    wilayah VARCHAR(50) NOT NULL DEFAULT 'Wilayah 1',
    status VARCHAR(20) NOT NULL DEFAULT 'Aktif' CHECK (status IN ('Aktif', 'Nonaktif'))
);

INSERT INTO penerima.data_penerima VALUES
('32010100010001', 'Ahmad Fauzi', 'Anak Sekolah', 'Jl. Merdeka No. 1, Kec. Cimahi', 'Wilayah 1', 'Aktif'),
('32010100010002', 'Siti Nurhaliza', 'Ibu Hamil', 'Jl. Diponegoro No. 5, Kec. Cimahi', 'Wilayah 1', 'Aktif'),
('32010100010003', 'Mulyono', 'Lansia', 'Jl. Sudirman No. 10, Kec. Cimahi', 'Wilayah 1', 'Aktif');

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
('MNU-W1-001', 'Nasi Ayam Sayur', 450.00, 25.00, 50.00, 12.00, 'Tervalidasi'),
('MNU-W1-002', 'Nasi Ikan Tempe', 420.00, 28.00, 45.00, 10.00, 'Tervalidasi'),
('MNU-W1-003', 'Bubur Kacang Hijau', 350.00, 15.00, 60.00, 5.00, 'Menunggu');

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
('BHN-W1-001', 'Beras Premium', 500.00, 'kg', '2026-12-31', 'Tersedia'),
('BHN-W1-002', 'Daging Ayam', 200.00, 'kg', '2026-08-15', 'Tersedia'),
('BHN-W1-003', 'Minyak Goreng', 100.00, 'liter', '2027-01-01', 'Tersedia');
