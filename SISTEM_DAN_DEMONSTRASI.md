# SIMBERGIZ — Sistem, Alur, dan Demonstrasi

## 1. Apa Itu SIMBERGIZ?

**SIMBERGIZ** (Sistem Informasi Makan Bergizi Gratis) adalah sistem database terdistribusi multi-node untuk mengelola program Makan Bergizi Gratis (MBG) secara nasional. Sistem ini dirancang agar:

- **Server tidak tumbang** saat diakses serentak dari seluruh Indonesia
- **Data lokal** bisa diakses cepat tanpa membebani server pusat
- **Data nasional** tetap bisa dilihat secara agregat di satu titik

### Tiga Domain Utama

| Domain | Fungsi | Contoh Data |
|--------|--------|-------------|
| **Penerima Manfaat** | Pendataan warga penerima bantuan | NIK, nama, kategori (Anak Sekolah / Ibu Hamil / Lansia), alamat |
| **Standar Gizi** | Penyusunan menu dengan komposisi gizi | Kalori, protein, karbohidrat, lemak, status validasi |
| **Distribusi Logistik** | Manajemen stok bahan baku | Stok, satuan, tanggal kadaluarsa, status ketersediaan |

---

## 2. Arsitektur Sistem

### 2.1. Topologi Multi-Node

```
                    ┌─────────────────────────────────────────┐
                    │            Node Primary                 │
                    │         (simbergiz-pg-primary)          │
                    │  ┌───────────────────────────────────┐  │
                    │  │  postgres_fdw                     │  │
                    │  │  ┌────────────┐ ┌──────────────┐  │  │
                    │  │  │ Foreign    │ │ Global Views  │  │  │
                    │  │  │ Tables (9) │ │ (UNION ALL)   │  │  │
                    │  │  └────────────┘ └──────────────┘  │  │
                    │  └───────────────────────────────────┘  │
                    └──────────┬──────────┬──────────┬────────┘
                               │          │          │
              ┌────────────────┼──────────┼──────────┼────────────────┐
              │                │          │          │                │
     ┌────────▼────────┐ ┌────▼──────────▼──┐ ┌─────▼─────────┐     │
     │   Wilayah 1     │ │    Wilayah 2     │ │   Wilayah 3   │     │
     │ pg-wilayah1     │ │  pg-wilayah2     │ │ pg-wilayah3   │     │
     │ db_wilayah_1    │ │  db_wilayah_2    │ │ db_wilayah_3  │     │
     │                 │ │                  │ │               │     │
     │ • data_penerima │ │ • data_penerima  │ │ • data_penerima│    │
     │ • menu_makanan  │ │ • menu_makanan   │ │ • menu_makanan │     │
     │ • stok_bahan    │ │ • stok_bahan     │ │ • stok_bahan   │     │
     └────────┬────────┘ └────────┬─────────┘ └────────┬──────┘     │
              │                   │                     │            │
              └───────────────────┼─────────────────────┘            │
                                  │                                  │
                    ┌─────────────▼──────────────┐                   │
                    │     Redis Cache            │                   │
                    │  (simbergiz-redis-cache)   │                   │
                    │  TTL 60 detik              │                   │
                    └─────────────┬──────────────┘                   │
                                  │                                  │
                    ┌─────────────▼──────────────┐                   │
                    │  Streamlit Dashboard       │                   │
                    │  (simbergiz-dashboard)     │                   │
                    │  http://localhost:8501      │                   │
                    └────────────────────────────┘                   │
                                                                     │
                    ┌────────────────────────────┐                   │
                    │  Nginx Gateway (TCP stream) │◄──────────────────┘
                    │  simbergiz-nginx-gateway   │
                    │  5430 → pg-primary         │
                    │  5431 → pg-wilayah1        │
                    │  5432 → pg-wilayah2        │
                    │  5433 → pg-wilayah3        │
                    └────────────────────────────┘
```

### 2.2. Teknologi Kunci: `postgres_fdw`

**Foreign Data Wrapper (FDW)** adalah fitur PostgreSQL yang memungkinkan suatu server database mengakses tabel di server database lain seolah-olah tabel itu lokal. Cara kerjanya:

```sql
-- 1. Aktifkan extension
CREATE EXTENSION postgres_fdw;

-- 2. Daftarkan server remote
CREATE SERVER server_wilayah1
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'pg-wilayah1', port '5432', dbname 'db_wilayah_1');

-- 3. Mapping user
CREATE USER MAPPING FOR admin
    SERVER server_wilayah1
    OPTIONS (user 'admin', password 'secretpassword');

-- 4. Buat foreign table (tabel virtual yang指向 tabel remote)
CREATE FOREIGN TABLE fts_wilayah1_penerima (
    nik VARCHAR(16), nama VARCHAR(100), ...
)
SERVER server_wilayah1
OPTIONS (schema_name 'penerima', table_name 'data_penerima');
```

### 2.3. Alur Data

```
Wilayah 1 ──┬──► Foreign Table w1 ──┐
Wilayah 2 ──┼──► Foreign Table w2 ──┼──► Global View (UNION ALL) ──► Dashboard
Wilayah 3 ──┘──► Foreign Table w3 ──┘
                     (9 foreign tables)     (3 global views)
```

Data mengalir **real-time** — setiap perubahan di tabel wilayah langsung terlihat di global view tanpa perlu sinkronisasi batch.

### 2.4. Tujuh Container Docker

| Container | Image | Fungsi |
|-----------|-------|--------|
| `simbergiz-pg-primary` | postgres:15-alpine | Node pusat, agregator FDW |
| `simbergiz-pg-wilayah1` | postgres:15-alpine | Database wilayah 1 |
| `simbergiz-pg-wilayah2` | postgres:15-alpine | Database wilayah 2 |
| `simbergiz-pg-wilayah3` | postgres:15-alpine | Database wilayah 3 |
| `simbergiz-redis-cache` | redis:7-alpine | Cache query dashboard (TTL 60s) |
| `simbergiz-nginx-gateway` | nginx:alpine | TCP stream proxy (4 port) |
| `simbergiz-dashboard` | python:3.10-slim | Streamlit dashboard |

---

## 3. Use Case Diagram

```mermaid
flowchart TB
    %% Actors
    Administrasi["👤 Administrasi Staff\n(Monitoring)"]
    Op1["👤 Operator\nWilayah 1"]
    Op2["👤 Operator\nWilayah 2"]
    Op3["👤 Operator\nWilayah 3"]
    Gizi["👤 Ahli Gizi"]
    Admin["👤 Admin Pusat"]
    System["⚙️ Sistem"]

    %% Use Cases
    UC1("(Melihat Data\nPenerima Manfaat)")
    UC2("(Melihat Standar\nGizi & Menu)")
    UC3("(Melihat Stok\nBahan Distribusi)")
    UC4("(Menyegarkan\nSeluruh Data)")
    UC5("(Mendata Penerima\nBaru)")
    UC6("(Menyusun &\nMemvalidasi Menu)")
    UC7("(Mencatat Stok\nBahan)")
    UC8("(Mengakses Data\nTeragregasi)")
    UC9("(Mengagregasi 3 Node\nvia postgres_fdw)")
    UC10("(Menyimpan Cache\nHasil Query)")
    UC11("(Menampilkan Grafik\nSebaran Penerima)")

    %% Hubungan Actor → Use Case
    Administrasi --> UC1
    Administrasi --> UC2
    Administrasi --> UC3
    Administrasi --> UC4
    UC1 -.->|extend| UC11

    Op1 --> UC5
    Op1 --> UC7

    Op2 --> UC5
    Op2 --> UC7

    Op3 --> UC5
    Op3 --> UC7

    Gizi --> UC6

    Admin --> UC8

    System --> UC9
    System --> UC10
    UC9 -.->|include| UC8

    %% Boundary boxes
    subgraph Wilayah["🏢 Node Wilayah 1/2/3"]
        UC5
        UC6
        UC7
    end

    subgraph Dashboard["📊 Dashboard\n(Streamlit)"]
        UC1
        UC2
        UC3
        UC4
        UC11
    end

    subgraph Primary["🗄️ Node Primary\n(db_primary)"]
        UC8
        UC9
    end

    subgraph Cache["⚡ Redis Cache"]
        UC10
    end
```

### Aktor & Perannya

| Aktor | Peran |
|-------|-------|
| **Administrasi Staff** | Memantau data penerima, menu gizi, dan stok bahan via dashboard |
| **Operator Wilayah** | Mendata penerima baru dan mencatat stok bahan di wilayah masing-masing |
| **Ahli Gizi** | Menyusun menu makanan dan memvalidasi komposisi gizi |
| **Admin Pusat** | Mengakses data teragregasi dari seluruh wilayah |
| **Sistem** | Mengagregasi data via FDW dan mengelola cache Redis |

---

## 4. Activity Diagrams

### 4.1. Alur Monitoring Dashboard oleh Administrasi Staff

```mermaid
flowchart TB
    Start((Mulai))
    Buka["Buka Dashboard\nhttp://localhost:8501"]
    PilihTab{"Pilih Tab"}
    Tab1["Tab: Data Penerima"]
    Tab2["Tab: Standar Gizi"]
    Tab3["Tab: Stok Bahan"]

    Start --> Buka
    Buka --> PilihTab
    PilihTab -->|Tab 1| Tab1
    PilihTab -->|Tab 2| Tab2
    PilihTab -->|Tab 3| Tab3

    subgraph CacheCheck["Cek & Query Data"]
        CekCache{"Cache Redis\nada?"}
        CekCache -->|Ya| AmbilCache["Ambil dari Redis\n(JSON → DataFrame)"]
        CekCache -->|Tidak| QueryHub["Query ke pg-primary\nvia psycopg2"]
        QueryHub --> SimpanCache["Simpan ke Redis\nTTL 60 detik"]
    end

    Tab1 --> CekCache
    Tab2 --> CekCache
    Tab3 --> CekCache
    AmbilCache --> Tampil["Tampilkan Tabel\n& Grafik"]
    SimpanCache --> Tampil

    Tampil --> Refresh{"Klik tombol\n'Segarkan' ?"}
    Refresh -->|Ya| Invalidate["Hapus 3 key Redis\ncache:penerima\ncache:menu_gizi\ncache:stok_bahan"]
    Invalidate --> Reload["st.rerun()"]
    Reload --> PilihTab
    Refresh -->|Tidak| Selesai((Selesai))
```

### 4.2. Alur Pendataan Penerima oleh Operator Wilayah

```mermaid
flowchart TB
    Start((Mulai))
    Login["Operator login\nke database wilayah"]
    PilihAksi{"Pilih kegiatan"}
    Daftar["Daftarkan penerima\nbaru"]
    UbahStatus["Ubah status penerima\n(Aktif / Nonaktif)"]
    CatatStok["Catat stok\nbahan baru"]

    Start --> Login
    Login --> PilihAksi
    PilihAksi -->|Input penerima baru| Daftar
    PilihAksi -->|Update status| UbahStatus
    PilihAksi -->|Tambah stok| CatatStok

    Daftar --> InsertDB["INSERT INTO\npenerima.data_penerima"]
    UbahStatus --> UpdateDB["UPDATE penerima\n.data_penerima"]
    CatatStok --> InsertStok["INSERT INTO\ndistribusi.stok_bahan"]

    InsertDB --> Sukses["✅ Data tersimpan\ndi node wilayah"]
    UpdateDB --> Sukses
    InsertStok --> Sukses

    Sukses --> Propagasi["Data otomatis muncul\ndi Node Primary via FDW\n(real-time, tanpa sinkronisasi)"]
    Propagasi --> Dashboard["Dashboard membaca\nsaat refresh/selanjutnya"]
    Dashboard --> Selesai((Selesai))
```

### 4.3. Alur Agregasi Data via postgres_fdw

```mermaid
flowchart TB
    Start((Mulai))
    InitPrimary["pg-primary menjalankan\ninit-primary.sql"]
    CekWilayah{"pg-wilayah1, 2, 3\nsudah siap?"}
    Retry["PostgreSQL retry\notomatis saat restart"]
    Ext["CREATE EXTENSION\npostgres_fdw"]
    Server["CREATE SERVER\nserver_wilayah1, 2, 3"]
    Mapping["CREATE USER MAPPING\nadmin → admin"]
    Foreign["CREATE FOREIGN TABLE\n9 foreign tables\n(3 skema × 3 wilayah)"]
    View["CREATE OR REPLACE VIEW\n3 global views\n(UNION ALL)"]
    Siap["Node Primary siap\nmelayani query agregat"]
    Dashboard["Streamlit Dashboard\nquery 3 global views"]
    ReturnData["Return data dari\nseluruh wilayah\ndalam 1 tabel"]

    Start --> InitPrimary
    InitPrimary --> CekWilayah
    CekWilayah -->|Belum siap| Retry
    Retry --> CekWilayah
    CekWilayah -->|Siap| Ext
    Ext --> Server
    Server --> Mapping
    Mapping --> Foreign
    Foreign --> View
    View --> Siap
    Siap --> Dashboard
    Dashboard --> ReturnData
    ReturnData --> Selesai((Selesai))
```

### 4.4. Alur Siklus Program Makan Bergizi (End-to-End)

```mermaid
flowchart TB
    Start((Mulai)) --> Regis["Ahli Gizi menyusun\nmenu + nilai gizi"]
    Regis --> Validasi{"Menu\ndivalidasi?"}
    Validasi -->|Tidak| Revisi["Revisi komposisi\ngizi"]
    Revisi --> Regis
    Validasi -->|Ya| Tervalidasi["✅ Menu Tervalidasi\ndisimpan ke gizi.menu_makanan"]

    Tervalidasi --> DataPenerima["Operator mendata\npenerima manfaat\nper wilayah"]
    DataPenerima --> SimpanPenerima["Disimpan ke\npenerima.data_penerima"]

    SimpanPenerima --> Stok["Mitra penyedia\nmencatat stok bahan"]
    Stok --> SimpanStok["Disimpan ke\ndistribusi.stok_bahan"]

    SimpanStok --> FDW["postgres_fdw\nmengagregasi data\ndari 3 node wilayah"]
    FDW --> ViewGlobal["Global Views:\nv_global_penerima\nv_global_menu_gizi\nv_global_stok_bahan"]

    ViewGlobal --> Dashboard["Dashboard menampilkan\ndata nasional\nterintegrasi"]
    Dashboard --> Distribusi["Distribusi makanan\nke titik sasaran"]
    Distribusi --> Monitoring["Administrasi Staff memantau\nreal-time via dashboard"]
    Monitoring --> Selesai((Selesai))
```

---

## 5. Alur Demonstrasi

### 3.1. Persiapan

```powershell
# Hapus container lama jika ada bentrok nama
docker compose down -v

# Jalankan semua container
docker compose up -d

# Tunggu semua siap
docker ps --format "table {{.Names}}\t{{.Status}}"
```

Semua container harus `Up`.

### 3.2. Demo 1: Data Terdistribusi di Tiap Wilayah

Tiap wilayah punya data **unik** yang hanya disimpan di database lokalnya:

```powershell
# Wilayah 1 — 3 penerima, 3 menu, 3 stok
docker exec simbergiz-pg-wilayah1 psql -U admin -d db_wilayah_1 `
  -c "SELECT kategori, COUNT(*) FROM penerima.data_penerima GROUP BY kategori;"

# Wilayah 2 — 3 penerima, 2 menu, 2 stok
docker exec simbergiz-pg-wilayah2 psql -U admin -d db_wilayah_2 `
  -c "SELECT kategori, COUNT(*) FROM penerima.data_penerima GROUP BY kategori;"

# Wilayah 3 — 4 penerima, 3 menu, 3 stok
docker exec simbergiz-pg-wilayah3 psql -U admin -d db_wilayah_3 `
  -c "SELECT kategori, COUNT(*) FROM penerima.data_penerima GROUP BY kategori;"
```

### 3.3. Demo 2: FDW Menyatukan Data

Di node primary, foreign table "mengintip" data dari 3 wilayah:

```powershell
# Cek foreign servers dan foreign tables
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "\des+"
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "\det+"

# Global view — semua penerima dari 3 wilayah dalam 1 query
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "SELECT * FROM v_global_penerima;"
```

**Hasil yang diharapkan:** 10 baris (3+3+4) dari seluruh wilayah.

| wilayah | nik | nama | kategori | status |
|---------|-----|------|----------|--------|
| Wilayah 1 | 32010100010001 | Ahmad Fauzi | Anak Sekolah | Aktif |
| Wilayah 1 | 32010100010002 | Siti Nurhaliza | Ibu Hamil | Aktif |
| ... | ... | ... | ... | ... |
| Wilayah 3 | 32030100030004 | Agus Wijaya | Anak Sekolah | Nonaktif |

### 3.4. Demo 3: Dashboard Streamlit

Buka browser: **http://localhost:8501**

Tiga tab dashboard:

| Tab | Isi | Visualisasi |
|-----|-----|-------------|
| **Penerima Manfaat** | Tabel + bar chart per kategori | Jumlah per kategori (Anak Sekolah / Ibu Hamil / Lansia) |
| **Standar Gizi** | Tabel menu + perbandingan gizi | Bar chart kalori, protein, karbohidrat, lemak per menu |
| **Stok Bahan** | Tabel stok per wilayah | Bar chart status (Tersedia / Habis / Kadaluarsa) |

Fitur **"Segarkan"** di sidebar → menghapus cache Redis, memaksa reload data langsung dari database.

### 3.5. Demo 4: Propagasi Data Real-time

Tambah data baru di Wilayah 1, lalu buktikan langsung muncul di view global:

```powershell
# Tambah penerima baru di Wilayah 1
docker exec simbergiz-pg-wilayah1 psql -U admin -d db_wilayah_1 -c "
INSERT INTO penerima.data_penerima VALUES
('32999999990001', 'Budi Test', 'Anak Sekolah', 'Jl. Demo No. 1', 'Wilayah 1', 'Aktif');
"

# Cek langsung muncul di view global (tanpa refresh, tanpa delay)
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "
SELECT * FROM v_global_penerima WHERE nik = '32999999990001';
"

# Bersihkan data uji
docker exec simbergiz-pg-wilayah1 psql -U admin -d db_wilayah_1 -c "
DELETE FROM penerima.data_penerima WHERE nik = '32999999990001';
"
```

Data muncul secara **real-time** — ini bukti postgres_fdw bekerja tanpa replikasi atau batch job.

### 3.6. Demo 5: Simulasi Gangguan (Node Wilayah Down)

```powershell
# Matikan Wilayah 2
docker stop simbergiz-pg-wilayah2

# Query view global — gagal untuk data Wilayah 2
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "SELECT * FROM v_global_penerima;"
```

Query akan error saat menjangkau foreign table Wilayah 2 — bukti FDW benar-benar melakukan koneksi live ke server remote.

```powershell
# Hidupkan kembali
docker start simbergiz-pg-wilayah2
```

### 3.7. Demo 6: Akses Eksternal via Nginx

Nginx bertindak sebagai **TCP stream gateway** — akses dari luar Docker network:

```powershell
# Akses node primary dari host (port 5430)
psql -h localhost -p 5430 -U admin -d db_primary -c "SELECT COUNT(*) FROM v_global_penerima;"

# Akses langsung ke Wilayah 1 (port 5431)
psql -h localhost -p 5431 -U admin -d db_wilayah_1 -c "SELECT * FROM penerima.data_penerima;"
```

| Port | Tujuan | Kegunaan |
|------|--------|----------|
| 5430 | `simbergiz-pg-primary` | Dashboard & admin pusat |
| 5431 | `simbergiz-pg-wilayah1` | Operator wilayah 1 |
| 5432 | `simbergiz-pg-wilayah2` | Operator wilayah 2 |
| 5433 | `simbergiz-pg-wilayah3` | Operator wilayah 3 |

### 3.8. Demo 7: Redis Cache

Dashboard menggunakan Redis untuk menyimpan hasil query (TTL 60 detik):

```powershell
# Cek cache dari dalam container Redis
docker exec simbergiz-redis-cache redis-cli keys "*"

# Lihat isi cache penerima
docker exec simbergiz-redis-cache redis-cli get "cache:penerima"
```

Klik tombol **"Segarkan"** di dashboard → cache dihapus (`DEL cache:penerima cache:menu_gizi cache:stok_bahan`) → query ulang ke database.

---

## 6. Skenario Pengujian Lengkap

### 6.1. Verifikasi Data Awal

| View | Wilayah 1 | Wilayah 2 | Wilayah 3 | Total (View) |
|------|-----------|-----------|-----------|--------------|
| `v_global_penerima` | 3 baris | 3 baris | 4 baris | **10 baris** |
| `v_global_menu_gizi` | 3 baris | 2 baris | 3 baris | **8 baris** |
| `v_global_stok_bahan` | 3 baris | 2 baris | 3 baris | **8 baris** |

### 6.2. Urutan Demo yang Disarankan

1. **Start containers** — `docker compose up -d`
2. **Cek data lokal** — bukti data tersebar di 3 wilayah
3. **Cek FDW** — `\des+`, `\det+`, query foreign table
4. **Cek global views** — data dari 3 wilayah muncul dalam 1 tabel
5. **Buka dashboard** — http://localhost:8501
6. **Propagasi real-time** — insert di wilayah, muncul langsung di view
7. **Simulasi gangguan** — stop container wilayah, query gagal
8. **Akses nginx** — `psql -h localhost -p 543X`
9. **Redis cache** — cek keys, refresh dashboard

---

## 7. Troubleshooting

| Masalah | Penyebab | Solusi |
|---------|----------|--------|
| `init-primary.sql` error FDW | Wilayah belum siap | `docker compose restart simbergiz-pg-primary` (PG retry otomatis) |
| Container name conflict | Sisa container lama | `docker rm -f simbergiz-*` lalu `docker compose up -d` |
| Dashboard error | Cache Redis stale | Klik "Segarkan" atau `docker exec simbergiz-redis-cache redis-cli FLUSHALL` |
| Port 5430-5433 sudah dipakai | Aplikasi lain | Nonaktifkan aplikasi atau ganti port di `docker-compose.yml` |
| Data tidak muncul | Perlu restart ulang | `docker compose down -v && docker compose up -d` (hapus volume + seed ulang) |
