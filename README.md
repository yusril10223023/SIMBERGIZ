# SIMBERGIZ — Sistem Informasi Makan Bergizi Gratis

Sistem database terdistribusi multi-node untuk mengelola program **Makan Bergizi Gratis (MBG)** secara nasional.

## Domain

1. **Penerima Manfaat** — Pendataan anak sekolah, ibu hamil, dan lansia penerima bantuan
2. **Standar Gizi** — Penyusunan menu makanan dengan kalkulasi otomatis nilai gizi
3. **Distribusi Logistik** — Manajemen stok bahan baku dan pengiriman

## Arsitektur Multi-Node

| Node | Container | Database | Port Eksternal |
|------|-----------|----------|----------------|
| Primary | `simbergiz-pg-primary` | `db_primary` (agregator FDW) | `5430` |
| Wilayah 1 | `simbergiz-pg-wilayah1` | `db_wilayah_1` | `5431` |
| Wilayah 2 | `simbergiz-pg-wilayah2` | `db_wilayah_2` | `5432` |
| Wilayah 3 | `simbergiz-pg-wilayah3` | `db_wilayah_3` | `5433` |

Teknologi: `postgres_fdw` — setiap node wilayah bisa diakses seolah-olah tabel lokal di node primary.

## Prasyarat

```powershell
docker compose up -d
docker ps --format "table {{.Names}}\t{{.Status}}"
```

## Verifikasi Data per Wilayah

### Wilayah 1
```powershell
docker exec simbergiz-pg-wilayah1 psql -U admin -d db_wilayah_1 -c "SELECT * FROM penerima.data_penerima;"
docker exec simbergiz-pg-wilayah1 psql -U admin -d db_wilayah_1 -c "SELECT * FROM gizi.menu_makanan;"
docker exec simbergiz-pg-wilayah1 psql -U admin -d db_wilayah_1 -c "SELECT * FROM distribusi.stok_bahan;"
```

### Wilayah 2
```powershell
docker exec simbergiz-pg-wilayah2 psql -U admin -d db_wilayah_2 -c "SELECT * FROM penerima.data_penerima;"
docker exec simbergiz-pg-wilayah2 psql -U admin -d db_wilayah_2 -c "SELECT * FROM gizi.menu_makanan;"
docker exec simbergiz-pg-wilayah2 psql -U admin -d db_wilayah_2 -c "SELECT * FROM distribusi.stok_bahan;"
```

### Wilayah 3
```powershell
docker exec simbergiz-pg-wilayah3 psql -U admin -d db_wilayah_3 -c "SELECT * FROM penerima.data_penerima;"
docker exec simbergiz-pg-wilayah3 psql -U admin -d db_wilayah_3 -c "SELECT * FROM gizi.menu_makanan;"
docker exec simbergiz-pg-wilayah3 psql -U admin -d db_wilayah_3 -c "SELECT * FROM distribusi.stok_bahan;"
```

## Cek FDW di Node Primary

```powershell
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "\dx"   # postgres_fdw terdaftar?
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "\des+" # foreign servers?
c" # foreign tables?
```

## Cek View Agregat Nasional

```powershell
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "SELECT * FROM v_global_penerima;"
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "SELECT * FROM v_global_menu_gizi;"
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "SELECT * FROM v_global_stok_bahan;"
```

## Dashboard

Buka `http://localhost:8501` di browser.

## Akses Eksternal via Nginx Gateway

```powershell
psql -h localhost -p 5430 -U admin -d db_primary
psql -h localhost -p 5431 -U admin -d db_wilayah_1
psql -h localhost -p 5432 -U admin -d db_wilayah_2
psql -h localhost -p 5433 -U admin -d db_wilayah_3
```
