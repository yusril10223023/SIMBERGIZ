# Entity Relationship & Arsitektur — SIMBERGIZ

```mermaid
erDiagram
    %% ========================
    %% WILAYAH 1
    %% ========================
    wilayah1_data_penerima {
        VARCHAR_16 nik PK
        VARCHAR_100 nama
        VARCHAR_20 kategori
        TEXT alamat
        VARCHAR_50 wilayah
        VARCHAR_20 status
    }

    wilayah1_menu_makanan {
        VARCHAR_20 kode_menu PK
        VARCHAR_100 nama_menu
        DECIMAL_8_2 kalori
        DECIMAL_8_2 protein
        DECIMAL_8_2 karbohidrat
        DECIMAL_8_2 lemak
        VARCHAR_20 status_validasi
    }

    wilayah1_stok_bahan {
        VARCHAR_20 kode_bahan PK
        VARCHAR_100 nama_bahan
        DECIMAL_10_2 jumlah_stok
        VARCHAR_10 satuan
        DATE tanggal_exp
        VARCHAR_20 status
    }

    %% ========================
    %% WILAYAH 2
    %% ========================
    wilayah2_data_penerima {
        VARCHAR_16 nik PK
        VARCHAR_100 nama
        VARCHAR_20 kategori
        TEXT alamat
        VARCHAR_50 wilayah
        VARCHAR_20 status
    }

    wilayah2_menu_makanan {
        VARCHAR_20 kode_menu PK
        VARCHAR_100 nama_menu
        DECIMAL_8_2 kalori
        DECIMAL_8_2 protein
        DECIMAL_8_2 karbohidrat
        DECIMAL_8_2 lemak
        VARCHAR_20 status_validasi
    }

    wilayah2_stok_bahan {
        VARCHAR_20 kode_bahan PK
        VARCHAR_100 nama_bahan
        DECIMAL_10_2 jumlah_stok
        VARCHAR_10 satuan
        DATE tanggal_exp
        VARCHAR_20 status
    }

    %% ========================
    %% WILAYAH 3
    %% ========================
    wilayah3_data_penerima {
        VARCHAR_16 nik PK
        VARCHAR_100 nama
        VARCHAR_20 kategori
        TEXT alamat
        VARCHAR_50 wilayah
        VARCHAR_20 status
    }

    wilayah3_menu_makanan {
        VARCHAR_20 kode_menu PK
        VARCHAR_100 nama_menu
        DECIMAL_8_2 kalori
        DECIMAL_8_2 protein
        DECIMAL_8_2 karbohidrat
        DECIMAL_8_2 lemak
        VARCHAR_20 status_validasi
    }

    wilayah3_stok_bahan {
        VARCHAR_20 kode_bahan PK
        VARCHAR_100 nama_bahan
        DECIMAL_10_2 jumlah_stok
        VARCHAR_10 satuan
        DATE tanggal_exp
        VARCHAR_20 status
    }

    %% ========================
    %% PRIMARY — FOREIGN TABLES
    %% ========================
    primary_foreign_penerima_w1 {
        VARCHAR_16 nik
        VARCHAR_100 nama
        VARCHAR_20 kategori
        TEXT alamat
        VARCHAR_50 wilayah
        VARCHAR_20 status
    }

    primary_foreign_penerima_w2 {
        VARCHAR_16 nik
        VARCHAR_100 nama
        VARCHAR_20 kategori
        TEXT alamat
        VARCHAR_50 wilayah
        VARCHAR_20 status
    }

    primary_foreign_penerima_w3 {
        VARCHAR_16 nik
        VARCHAR_100 nama
        VARCHAR_20 kategori
        TEXT alamat
        VARCHAR_50 wilayah
        VARCHAR_20 status
    }

    primary_foreign_menu_w1 {
        VARCHAR_20 kode_menu
        VARCHAR_100 nama_menu
        DECIMAL_8_2 kalori
        DECIMAL_8_2 protein
        DECIMAL_8_2 karbohidrat
        DECIMAL_8_2 lemak
        VARCHAR_20 status_validasi
    }

    primary_foreign_menu_w2 {
        VARCHAR_20 kode_menu
        VARCHAR_100 nama_menu
        DECIMAL_8_2 kalori
        DECIMAL_8_2 protein
        DECIMAL_8_2 karbohidrat
        DECIMAL_8_2 lemak
        VARCHAR_20 status_validasi
    }

    primary_foreign_menu_w3 {
        VARCHAR_20 kode_menu
        VARCHAR_100 nama_menu
        DECIMAL_8_2 kalori
        DECIMAL_8_2 protein
        DECIMAL_8_2 karbohidrat
        DECIMAL_8_2 lemak
        VARCHAR_20 status_validasi
    }

    primary_foreign_stok_w1 {
        VARCHAR_20 kode_bahan
        VARCHAR_100 nama_bahan
        DECIMAL_10_2 jumlah_stok
        VARCHAR_10 satuan
        DATE tanggal_exp
        VARCHAR_20 status
    }

    primary_foreign_stok_w2 {
        VARCHAR_20 kode_bahan
        VARCHAR_100 nama_bahan
        DECIMAL_10_2 jumlah_stok
        VARCHAR_10 satuan
        DATE tanggal_exp
        VARCHAR_20 status
    }

    primary_foreign_stok_w3 {
        VARCHAR_20 kode_bahan
        VARCHAR_100 nama_bahan
        DECIMAL_10_2 jumlah_stok
        VARCHAR_10 satuan
        DATE tanggal_exp
        VARCHAR_20 status
    }

    %% ========================
    %% VIEWS
    %% ========================
    view_v_global_penerima {
        VARCHAR wilayah
        VARCHAR_16 nik
        VARCHAR_100 nama
        VARCHAR_20 kategori
        TEXT alamat
        VARCHAR_20 status
    }

    view_v_global_menu_gizi {
        VARCHAR wilayah
        VARCHAR_20 kode_menu
        VARCHAR_100 nama_menu
        DECIMAL_8_2 kalori
        DECIMAL_8_2 protein
        DECIMAL_8_2 karbohidrat
        DECIMAL_8_2 lemak
        VARCHAR_20 status_validasi
    }

    view_v_global_stok_bahan {
        VARCHAR wilayah
        VARCHAR_20 kode_bahan
        VARCHAR_100 nama_bahan
        DECIMAL_10_2 jumlah_stok
        VARCHAR_10 satuan
        DATE tanggal_exp
        VARCHAR_20 status
    }

    %% FDW Mappings
    wilayah1_data_penerima ||--|| primary_foreign_penerima_w1 : "fdw"
    wilayah1_menu_makanan ||--|| primary_foreign_menu_w1 : "fdw"
    wilayah1_stok_bahan ||--|| primary_foreign_stok_w1 : "fdw"

    wilayah2_data_penerima ||--|| primary_foreign_penerima_w2 : "fdw"
    wilayah2_menu_makanan ||--|| primary_foreign_menu_w2 : "fdw"
    wilayah2_stok_bahan ||--|| primary_foreign_stok_w2 : "fdw"

    wilayah3_data_penerima ||--|| primary_foreign_penerima_w3 : "fdw"
    wilayah3_menu_makanan ||--|| primary_foreign_menu_w3 : "fdw"
    wilayah3_stok_bahan ||--|| primary_foreign_stok_w3 : "fdw"

    %% View Compositions
    primary_foreign_penerima_w1 ||--|| view_v_global_penerima : "union"
    primary_foreign_penerima_w2 ||--|| view_v_global_penerima : "union"
    primary_foreign_penerima_w3 ||--|| view_v_global_penerima : "union"

    primary_foreign_menu_w1 ||--|| view_v_global_menu_gizi : "union"
    primary_foreign_menu_w2 ||--|| view_v_global_menu_gizi : "union"
    primary_foreign_menu_w3 ||--|| view_v_global_menu_gizi : "union"

    primary_foreign_stok_w1 ||--|| view_v_global_stok_bahan : "union"
    primary_foreign_stok_w2 ||--|| view_v_global_stok_bahan : "union"
    primary_foreign_stok_w3 ||--|| view_v_global_stok_bahan : "union"
```

## Pipeline Flow

```mermaid
flowchart LR
    subgraph Wilayah1[" Wilayah 1"]
        P1["penerima.data_penerima"]
        M1["gizi.menu_makanan"]
        S1["distribusi.stok_bahan"]
    end

    subgraph Wilayah2[" Wilayah 2"]
        P2["penerima.data_penerima"]
        M2["gizi.menu_makanan"]
        S2["distribusi.stok_bahan"]
    end

    subgraph Wilayah3[" Wilayah 3"]
        P3["penerima.data_penerima"]
        M3["gizi.menu_makanan"]
        S3["distribusi.stok_bahan"]
    end

    subgraph Primary[" Node Primary (postgres_fdw)"]
        vP["v_global_penerima"]
        vM["v_global_menu_gizi"]
        vS["v_global_stok_bahan"]
    end

    P1 -->|FDW| vP; P2 -->|FDW| vP; P3 -->|FDW| vP
    M1 -->|FDW| vM; M2 -->|FDW| vM; M3 -->|FDW| vM
    S1 -->|FDW| vS; S2 -->|FDW| vS; S3 -->|FDW| vS

    subgraph Dashboard[" Streamlit Dashboard"]
        D["Dashboard SIMBERGIZ"]
    end

    vP -->|SQL| D; vM -->|SQL| D; vS -->|SQL| D
```
