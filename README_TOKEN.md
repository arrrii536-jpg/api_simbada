# API Sensor Oseanografi - Autentikasi Token

Semua request ke `api_sensor.php` sekarang **wajib membawa token**. Tanpa token, hasilnya `401 Unauthorized`.

## Yang berubah

| Berkas | Perubahan |
|---|---|
| `server/api_sensor.php` | Ditambah: pemeriksaan token sebelum `switch`, penanganan preflight `OPTIONS`, pesan error database dibuat generik. **Logika GET/POST/PUT/DELETE tidak diubah.** |
| `server/auth_token.php` | **Baru.** Seluruh logika token: baca header, cek hash di database, cek hak. |
| `server/buat_token.php` | **Baru.** Alat terminal untuk membuat, melihat, dan mencabut token. |
| `server/.htaccess` | **Baru.** Memastikan header `Authorization` sampai ke PHP di Apache. |
| `database.sql` | Ditambah tabel `api_token`. Tabel `data_sensor` memakai `IF NOT EXISTS` sehingga data lama aman. |
| `uji_token.sh` | **Baru.** 35 pengujian otomatis. |

## Cara kerja

1. Klien mengirim header `Authorization: Bearer <token>`.
2. Server menghitung `SHA-256(token)` dan mencarinya di tabel `api_token`. Token asli **tidak disimpan**, hanya hash-nya.
3. Token sah jika ada, `aktif = 1`, dan belum kedaluwarsa.
4. **Hak** token menentukan method yang boleh dipakai:

| Hak | GET | POST | PUT | DELETE | Untuk siapa |
|---|:---:|:---:|:---:|:---:|---|
| `perangkat` | tidak | hanya untuk `id_perangkat` miliknya | tidak | tidak | alat / smart buoy di lapangan |
| `pembaca` | ya | tidak | tidak | tidak | dashboard / aplikasi tampilan |
| `admin` | ya | ya | ya | ya | pengelola |

| Kode | Arti |
|---|---|
| `401` | Token tidak ada / salah / dicabut / kedaluwarsa (pesannya sengaja sama untuk semua penyebab) |
| `403` | Token sah tetapi haknya tidak cukup, atau perangkat mencoba mengirim data atas nama perangkat lain |

## Pemasangan (XAMPP)

1. Salin folder `api_simbada` ke `C:\xampp\htdocs\`.
2. Import `database.sql` lewat phpMyAdmin.
3. Buat token Anda sendiri (jalankan dari folder `server`):

```
C:\xampp\php\php.exe buat_token.php buat perangkat "Smart Buoy 01" BUOY-01
C:\xampp\php\php.exe buat_token.php buat pembaca   "Dashboard Web"
C:\xampp\php\php.exe buat_token.php buat admin     "Admin Lab" "" 30
C:\xampp\php\php.exe buat_token.php daftar
C:\xampp\php\php.exe buat_token.php cabut 3
```

Token ditampilkan **satu kali saja** saat dibuat. Argumen terakhir pada contoh `admin` (`30`) = masa berlaku 30 hari; kosongkan agar tidak kedaluwarsa.
Tiga token demo di `database.sql` hanya untuk uji coba (token aslinya diberikan terpisah); hapus barisnya sebelum dipakai sungguhan.

## Contoh pemakaian

```bash
# Melihat 5 data terbaru (token pembaca / admin)
curl -H "Authorization: Bearer osn_xxx" "http://localhost/api_simbada/server/api_sensor.php?limit=5"

# Sensor mengirim data (token perangkat BUOY-01)
curl -X POST http://localhost/api_simbada/server/api_sensor.php \
     -H "Authorization: Bearer osn_xxx" -H "Content-Type: application/json" \
     -d '{"id_perangkat":"BUOY-01","suhu_air":28.4,"tinggi_gelombang":0.6,"tegangan_baterai":12.3}'
```

JavaScript (browser):
```js
fetch('http://localhost/api_simbada/server/api_sensor.php?limit=5', {
  headers: { Authorization: 'Bearer ' + TOKEN_PEMBACA }
}).then(r => r.json()).then(console.log);
```

ESP32 / Arduino:
```cpp
http.begin(url);
http.addHeader("Content-Type", "application/json");
http.addHeader("Authorization", "Bearer osn_xxx");
int kode = http.POST(payload);
```
Perangkat yang sulit mengirim `Bearer` dapat memakai header `X-API-Token: osn_xxx`.

## Catatan keamanan

- Token hanya dibaca dari **header**, bukan dari URL atau body, karena URL tercatat di log server dan riwayat browser.
- Pakai **HTTPS** di server sungguhan; pada HTTP biasa token bisa disadap di jaringan.
- Jangan menaruh token `admin` di kode JavaScript browser (siapa pun bisa melihatnya). Untuk dashboard pakai token `pembaca`.
- Token bocor? Cabut (`cabut <id>`) lalu buat yang baru.
- `buat_token.php` hanya bisa dijalankan dari terminal; dibuka lewat browser menghasilkan 403.

## Pengujian

```bash
API=http://localhost/api_simbada/server/api_sensor.php \
T_PERANGKAT=osn_... T_PEMBACA=osn_... T_ADMIN=osn_... bash uji_token.sh
```
Mencakup tanpa token, token salah, tiap hak akses, perangkat lain, token dicabut/kedaluwarsa, preflight CORS, dan penyimpanan hash.
