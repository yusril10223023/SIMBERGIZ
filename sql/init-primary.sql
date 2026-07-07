-- Node Primary: Aggregator dengan postgres_fdw
-- Menghubungkan 3 Node Wilayah SIMBERGIZ

CREATE EXTENSION IF NOT EXISTS postgres_fdw;

-- Server asing untuk Wilayah 1
CREATE SERVER server_wilayah1
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'pg-wilayah1', port '5432', dbname 'db_wilayah_1');

-- Server asing untuk Wilayah 2
CREATE SERVER server_wilayah2
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'pg-wilayah2', port '5432', dbname 'db_wilayah_2');

-- Server asing untuk Wilayah 3
CREATE SERVER server_wilayah3
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'pg-wilayah3', port '5432', dbname 'db_wilayah_3');

-- User mapping
CREATE USER MAPPING FOR admin SERVER server_wilayah1 OPTIONS (user 'admin', password 'secretpassword');
CREATE USER MAPPING FOR admin SERVER server_wilayah2 OPTIONS (user 'admin', password 'secretpassword');
CREATE USER MAPPING FOR admin SERVER server_wilayah3 OPTIONS (user 'admin', password 'secretpassword');

-- ==========================================
-- FOREIGN TABLE: Penerima Manfaat
-- ==========================================

CREATE FOREIGN TABLE fts_wilayah1_penerima (
    nik VARCHAR(16),
    nama VARCHAR(100),
    kategori VARCHAR(20),
    alamat TEXT,
    wilayah VARCHAR(50),
    status VARCHAR(20)
)
SERVER server_wilayah1
OPTIONS (schema_name 'penerima', table_name 'data_penerima');

CREATE FOREIGN TABLE fts_wilayah2_penerima (
    nik VARCHAR(16),
    nama VARCHAR(100),
    kategori VARCHAR(20),
    alamat TEXT,
    wilayah VARCHAR(50),
    status VARCHAR(20)
)
SERVER server_wilayah2
OPTIONS (schema_name 'penerima', table_name 'data_penerima');

CREATE FOREIGN TABLE fts_wilayah3_penerima (
    nik VARCHAR(16),
    nama VARCHAR(100),
    kategori VARCHAR(20),
    alamat TEXT,
    wilayah VARCHAR(50),
    status VARCHAR(20)
)
SERVER server_wilayah3
OPTIONS (schema_name 'penerima', table_name 'data_penerima');

-- ==========================================
-- FOREIGN TABLE: Standar Gizi / Menu
-- ==========================================

CREATE FOREIGN TABLE fts_wilayah1_menu (
    kode_menu VARCHAR(20),
    nama_menu VARCHAR(100),
    kalori DECIMAL(8,2),
    protein DECIMAL(8,2),
    karbohidrat DECIMAL(8,2),
    lemak DECIMAL(8,2),
    status_validasi VARCHAR(20)
)
SERVER server_wilayah1
OPTIONS (schema_name 'gizi', table_name 'menu_makanan');

CREATE FOREIGN TABLE fts_wilayah2_menu (
    kode_menu VARCHAR(20),
    nama_menu VARCHAR(100),
    kalori DECIMAL(8,2),
    protein DECIMAL(8,2),
    karbohidrat DECIMAL(8,2),
    lemak DECIMAL(8,2),
    status_validasi VARCHAR(20)
)
SERVER server_wilayah2
OPTIONS (schema_name 'gizi', table_name 'menu_makanan');

CREATE FOREIGN TABLE fts_wilayah3_menu (
    kode_menu VARCHAR(20),
    nama_menu VARCHAR(100),
    kalori DECIMAL(8,2),
    protein DECIMAL(8,2),
    karbohidrat DECIMAL(8,2),
    lemak DECIMAL(8,2),
    status_validasi VARCHAR(20)
)
SERVER server_wilayah3
OPTIONS (schema_name 'gizi', table_name 'menu_makanan');

-- ==========================================
-- FOREIGN TABLE: Distribusi Stok Bahan
-- ==========================================

CREATE FOREIGN TABLE fts_wilayah1_stok (
    kode_bahan VARCHAR(20),
    nama_bahan VARCHAR(100),
    jumlah_stok DECIMAL(10,2),
    satuan VARCHAR(10),
    tanggal_exp DATE,
    status VARCHAR(20)
)
SERVER server_wilayah1
OPTIONS (schema_name 'distribusi', table_name 'stok_bahan');

CREATE FOREIGN TABLE fts_wilayah2_stok (
    kode_bahan VARCHAR(20),
    nama_bahan VARCHAR(100),
    jumlah_stok DECIMAL(10,2),
    satuan VARCHAR(10),
    tanggal_exp DATE,
    status VARCHAR(20)
)
SERVER server_wilayah2
OPTIONS (schema_name 'distribusi', table_name 'stok_bahan');

CREATE FOREIGN TABLE fts_wilayah3_stok (
    kode_bahan VARCHAR(20),
    nama_bahan VARCHAR(100),
    jumlah_stok DECIMAL(10,2),
    satuan VARCHAR(10),
    tanggal_exp DATE,
    status VARCHAR(20)
)
SERVER server_wilayah3
OPTIONS (schema_name 'distribusi', table_name 'stok_bahan');

-- ==========================================
-- VIEW AGREGAT GLOBAL
-- ==========================================

CREATE OR REPLACE VIEW v_global_penerima AS
    SELECT 'Wilayah 1' AS wilayah, nik, nama, kategori, alamat, status
    FROM fts_wilayah1_penerima
UNION ALL
    SELECT 'Wilayah 2' AS wilayah, nik, nama, kategori, alamat, status
    FROM fts_wilayah2_penerima
UNION ALL
    SELECT 'Wilayah 3' AS wilayah, nik, nama, kategori, alamat, status
    FROM fts_wilayah3_penerima;

CREATE OR REPLACE VIEW v_global_menu_gizi AS
    SELECT 'Wilayah 1' AS wilayah, kode_menu, nama_menu, kalori, protein, karbohidrat, lemak, status_validasi
    FROM fts_wilayah1_menu
UNION ALL
    SELECT 'Wilayah 2' AS wilayah, kode_menu, nama_menu, kalori, protein, karbohidrat, lemak, status_validasi
    FROM fts_wilayah2_menu
UNION ALL
    SELECT 'Wilayah 3' AS wilayah, kode_menu, nama_menu, kalori, protein, karbohidrat, lemak, status_validasi
    FROM fts_wilayah3_menu;

CREATE OR REPLACE VIEW v_global_stok_bahan AS
    SELECT 'Wilayah 1' AS wilayah, kode_bahan, nama_bahan, jumlah_stok, satuan, tanggal_exp, status
    FROM fts_wilayah1_stok
UNION ALL
    SELECT 'Wilayah 2' AS wilayah, kode_bahan, nama_bahan, jumlah_stok, satuan, tanggal_exp, status
    FROM fts_wilayah2_stok
UNION ALL
    SELECT 'Wilayah 3' AS wilayah, kode_bahan, nama_bahan, jumlah_stok, satuan, tanggal_exp, status
    FROM fts_wilayah3_stok;
