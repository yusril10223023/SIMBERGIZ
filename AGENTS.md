# SIMBERGIZ — Agent Guide

## Stack
- 7 containers on `simbergiz_network`: 4× PostgreSQL 15 + nginx:alpine (TCP stream) + redis:7-alpine + python:3.10-slim (Streamlit)
- PostgreSQL FDW (`postgres_fdw`) links 3 wilayah DBs into one primary aggregator
- Dashboard connects to `pg-primary:5432` directly (internal Docker network, not via nginx)

## Container names (all prefixed `simbergiz-`)
Actual names differ from docker-compose service names — use these for `docker exec`:
- `simbergiz-pg-wilayah1`, `simbergiz-pg-wilayah2`, `simbergiz-pg-wilayah3`
- `simbergiz-pg-primary`, `simbergiz-redis-cache`, `simbergiz-nginx-gateway`, `simbergiz-dashboard`

## Commands
```powershell
docker compose up -d                    # start all
docker compose down -v                  # full teardown including volumes (re-runs init SQL)
docker compose down                     # stop only, data survives
docker exec simbergiz-pg-primary psql -U admin -d db_primary -c "SELECT * FROM v_global_penerima;"
```

## Init SQL — each mounts as single file
| File | Container | Runs only on first DB creation |
|------|-----------|--------------------------------|
| `sql/init-wilayah1.sql` | `pg-wilayah1` → `/docker-entrypoint-initdb.d/init.sql` |
| `sql/init-wilayah2.sql` | `pg-wilayah2` → ... |
| `sql/init-wilayah3.sql` | `pg-wilayah3` → ... |
| `sql/init-primary.sql` | `pg-primary` → ... |

`init-primary.sql` (FDW setup) may fail if wilayah DBs aren't ready — PG auto-retries init on container restart. To force re-run: `docker compose down -v && docker compose up`.

## Database schemas (identical across 3 wilayah DBs)

| Schema | Table | Domain |
|--------|-------|--------|
| `penerima` | `data_penerima` | NIK, nama, kategori (Anak Sekolah|Ibu Hamil|Lansia), alamat, status |
| `gizi` | `menu_makanan` | kode_menu, kalori, protein, karbohidrat, lemak, status_validasi |
| `distribusi` | `stok_bahan` | kode_bahan, jumlah_stok, satuan, tanggal_exp, status |

## Primary views (dashboard queries these)
- `v_global_penerima` — `SELECT wilayah, nik, nama, kategori, alamat, status FROM v_global_penerima;`
- `v_global_menu_gizi` — `SELECT wilayah, kode_menu, nama_menu, kalori, protein, karbohidrat, lemak, status_validasi ...;`
- `v_global_stok_bahan` — `SELECT wilayah, kode_bahan, nama_bahan, jumlah_stok, satuan, tanggal_exp, status ...;`

Each view UNIONs all 3 wilayah with `'Wilayah N'` AS wilayah.

## Dashboard quirks (`dashboard/app.py`)
- Redis cache keys: `cache:penerima`, `cache:menu_gizi`, `cache:stok_bahan` (TTL 60s)
- `get_redis()` returns `None` silently on failure — falls back to live PG query
- `st.bar_chart` y-axis must be numeric — groupby+count before charting
- Sidebar "Segarkan" button calls `invalidate_cache()` then `st.rerun()`

## Nginx (TCP stream, not HTTP)
- Ports: `5430→primary`, `5431→wilayah1`, `5432→wilayah2`, `5433→wilayah3`
- External access: `psql -h localhost -p 5430 -U admin -d db_primary`

## Named volumes (data persistence)
- `pg_primary_data`, `pg_wilayah1_data`, `pg_wilayah2_data`, `pg_wilayah3_data`
- Use `docker compose down -v` to wipe and re-seed

## No tests, no CI, no lint/typecheck
This is a learning/demo project. Only command: `docker compose up`.
