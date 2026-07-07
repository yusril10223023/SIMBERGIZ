import streamlit as st
import pandas as pd
import psycopg2
import json
import redis

CACHE_TTL = 60

st.set_page_config(page_title="SIMBERGIZ - Dashboard Nasional", layout="wide", page_icon="")
st.title("SIMBERGIZ - Sistem Informasi Makan Bergizi Gratis")
st.markdown("Dashboard Monitoring Nasional — **Penerima Manfaat** | **Standar Gizi** | **Distribusi Logistik**")
st.markdown("---")

def get_connection():
    return psycopg2.connect(
        host="pg-primary",
        database="db_primary",
        user="admin",
        password="secretpassword",
        port="5432"
    )

def get_redis():
    try:
        return redis.Redis(host="redis-cache", port=6379, decode_responses=True, socket_connect_timeout=2)
    except Exception:
        return None

def get_cached_dataframe(cache_key, query, ttl=CACHE_TTL):
    r = get_redis()
    if r is not None:
        try:
            cached = r.get(cache_key)
            if cached is not None:
                return pd.read_json(cached, orient="records")
        except Exception:
            pass

    conn = get_connection()
    df = pd.read_sql(query, conn)
    conn.close()

    if r is not None:
        try:
            r.setex(cache_key, ttl, df.to_json(orient="records"))
        except Exception:
            pass

    return df

def invalidate_cache():
    r = get_redis()
    if r is not None:
        try:
            r.delete("cache:penerima", "cache:menu_gizi", "cache:stok_bahan")
        except Exception:
            pass

tab1, tab2, tab3 = st.tabs([
    "1. Data Penerima Manfaat",
    "2. Standar Gizi & Menu Makanan",
    "3. Stok Bahan Distribusi"
])

with tab1:
    st.subheader("Pendataan Penerima Bantuan Makanan Bergizi Gratis")
    try:
        df_penerima = get_cached_dataframe(
            "cache:penerima",
            "SELECT wilayah, nik, nama, kategori, alamat, status FROM v_global_penerima ORDER BY wilayah, nik;"
        )
        if df_penerima.empty:
            st.info("Belum ada data penerima manfaat.")
        else:
            col1, col2 = st.columns([2, 1])
            with col1:
                st.dataframe(df_penerima, use_container_width=True, hide_index=True)
            with col2:
                summary_kategori = df_penerima.groupby('kategori').size().reset_index(name='Jumlah')
                st.bar_chart(data=summary_kategori, x='kategori', y='Jumlah', color='#2ecc71')
                summary_status = df_penerima.groupby('status').size().reset_index(name='Jumlah')
                st.metric("Total Penerima", len(df_penerima))
    except Exception as e:
        st.error(f"Gagal mengambil data penerima: {e}")

with tab2:
    st.subheader("Standar Gizi - Menu Makanan Tervalidasi")
    try:
        df_menu = get_cached_dataframe(
            "cache:menu_gizi",
            "SELECT wilayah, kode_menu, nama_menu, kalori, protein, karbohidrat, lemak, status_validasi FROM v_global_menu_gizi ORDER BY wilayah;"
        )
        if df_menu.empty:
            st.info("Belum ada menu makanan.")
        else:
            col_table, col_chart = st.columns([1, 1])
            with col_table:
                st.dataframe(df_menu, use_container_width=True, hide_index=True)
            with col_chart:
                st.markdown("**Perbandingan Kandungan Gizi per Menu**")
                chart_data = df_menu.melt(
                    id_vars=['nama_menu'],
                    value_vars=['kalori', 'protein', 'karbohidrat', 'lemak'],
                    var_name='nutrisi',
                    value_name='kandungan'
                )
                st.bar_chart(data=chart_data, x='nama_menu', y='kandungan', color='nutrisi')
    except Exception as e:
        st.error(f"Gagal mengambil data menu: {e}")

with tab3:
    st.subheader("Stok Bahan Baku Distribusi per Wilayah")
    try:
        df_stok = get_cached_dataframe(
            "cache:stok_bahan",
            "SELECT wilayah, kode_bahan, nama_bahan, jumlah_stok, satuan, tanggal_exp, status FROM v_global_stok_bahan ORDER BY wilayah, status;"
        )
        if df_stok.empty:
            st.warning("Stok bahan kosong.")
        else:
            col1, col2 = st.columns([2, 1])
            with col1:
                st.dataframe(df_stok, use_container_width=True, hide_index=True)
            with col2:
                summary_stok = df_stok.groupby('status').size().reset_index(name='Jumlah')
                st.bar_chart(data=summary_stok, x='status', y='Jumlah', color='#e67e22')
                total_stok = df_stok[df_stok['status'] == 'Tersedia']['jumlah_stok'].sum()
                st.metric("Total Stok Tersedia", f"{total_stok:,.0f}")
    except Exception as e:
        st.error(f"Gagal mengambil data stok: {e}")

st.sidebar.header("Panel Kontrol")
st.sidebar.markdown("Database Terdistribusi Multi-Node")
if st.sidebar.button("Segarkan Seluruh Data"):
    invalidate_cache()
    st.rerun()
