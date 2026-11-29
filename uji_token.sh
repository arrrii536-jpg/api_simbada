#!/bin/bash
# Pengujian otomatis autentikasi token. Isi token lewat variabel lingkungan:
#   API=http://localhost/api_simbada/server/api_sensor.php  T_PERANGKAT=... T_PEMBACA=... T_ADMIN=... bash uji_token.sh
API=${API:-http://127.0.0.1:8100/api_sensor.php}
: "${T_PERANGKAT:?isi T_PERANGKAT}"; : "${T_PEMBACA:?isi T_PEMBACA}"; : "${T_ADMIN:?isi T_ADMIN}"
J='Content-Type: application/json'
cek() { if [ "$2" = "$3" ]; then echo "  [LULUS] $1"; else echo "  [GAGAL] $1 (didapat: $2 | diharapkan: $3)"; fi; }
kode() { curl -s -o /dev/null -w "%{http_code}" "$@"; }
BODY_OK='{"id_perangkat":"BUOY-01","suhu_air":28.1,"tinggi_gelombang":0.5,"tegangan_baterai":12.2}'
BODY_LAIN='{"id_perangkat":"BUOY-02","suhu_air":28.1,"tinggi_gelombang":0.5,"tegangan_baterai":12.2}'

echo "=== 1. Tanpa token -> 401 (semua method) ==="
for m in GET POST PUT DELETE; do cek "$m tanpa token" "$(kode -X $m -H "$J" -d "$BODY_OK" "$API")" 401; done
cek "header WWW-Authenticate dikirim" "$(curl -s -D- -o /dev/null "$API" | grep -ci '^WWW-Authenticate: Bearer')" 1

echo "=== 2. Token salah / format salah -> 401 ==="
cek "token ngawur"                "$(kode -H 'Authorization: Bearer osn_salah' "$API")" 401
cek "tanpa kata Bearer"           "$(kode -H "Authorization: $T_ADMIN" "$API")" 401
cek "token di query string DITOLAK" "$(kode "$API?token=$T_ADMIN")" 401
cek "token di body DITOLAK"       "$(kode -X POST -H "$J" -d "{\"token\":\"$T_ADMIN\",\"id_perangkat\":\"BUOY-01\",\"suhu_air\":1,\"tinggi_gelombang\":1,\"tegangan_baterai\":1}" "$API")" 401
cek "token terlalu panjang"       "$(kode -H "Authorization: Bearer $(printf 'a%.0s' {1..500})" "$API")" 401
cek "pesan 401 sama utk semua penyebab" "$( (curl -s -H 'Authorization: Bearer osn_salah' "$API"; curl -s "$API") | sort -u | wc -l)" 1

echo "=== 3. Token PERANGKAT (hanya POST untuk perangkatnya sendiri) ==="
cek "POST data BUOY-01 (miliknya)"   "$(kode -X POST -H "Authorization: Bearer $T_PERANGKAT" -H "$J" -d "$BODY_OK" "$API")" 200
cek "POST data BUOY-02 (milik lain) -> 403" "$(kode -X POST -H "Authorization: Bearer $T_PERANGKAT" -H "$J" -d "$BODY_LAIN" "$API")" 403
cek "GET -> 403"     "$(kode -H "Authorization: Bearer $T_PERANGKAT" "$API")" 403
cek "PUT -> 403"     "$(kode -X PUT -H "Authorization: Bearer $T_PERANGKAT" -H "$J" -d '{"id":1,"suhu_air":1,"tinggi_gelombang":1}' "$API")" 403
cek "DELETE -> 403"  "$(kode -X DELETE -H "Authorization: Bearer $T_PERANGKAT" -H "$J" -d '{"id":1}' "$API")" 403
cek "payload tidak lengkap tetap 400" "$(kode -X POST -H "Authorization: Bearer $T_PERANGKAT" -H "$J" -d '{"id_perangkat":"BUOY-01"}' "$API")" 400

echo "=== 4. Token PEMBACA (hanya GET) ==="
cek "GET -> 200"     "$(kode -H "Authorization: Bearer $T_PEMBACA" "$API")" 200
cek "GET limit=2 -> 2 baris" "$(curl -s -H "Authorization: Bearer $T_PEMBACA" "$API?limit=2" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)["data"]))')" 2
cek "POST -> 403"    "$(kode -X POST -H "Authorization: Bearer $T_PEMBACA" -H "$J" -d "$BODY_OK" "$API")" 403
cek "PUT -> 403"     "$(kode -X PUT -H "Authorization: Bearer $T_PEMBACA" -H "$J" -d '{"id":1,"suhu_air":1,"tinggi_gelombang":1}' "$API")" 403
cek "DELETE -> 403"  "$(kode -X DELETE -H "Authorization: Bearer $T_PEMBACA" -H "$J" -d '{"id":1}' "$API")" 403

echo "=== 5. Token ADMIN (semua method) ==="
cek "GET -> 200"     "$(kode -H "Authorization: Bearer $T_ADMIN" "$API")" 200
cek "POST (perangkat apa pun) -> 200" "$(kode -X POST -H "Authorization: Bearer $T_ADMIN" -H "$J" -d "$BODY_LAIN" "$API")" 200
ID=$(curl -s -H "Authorization: Bearer $T_ADMIN" "$API?limit=1" | python3 -c 'import sys,json;print(json.load(sys.stdin)["data"][0]["id"])')
cek "PUT -> 200"     "$(curl -s -X PUT -H "Authorization: Bearer $T_ADMIN" -H "$J" -d "{\"id\":$ID,\"suhu_air\":30.5,\"tinggi_gelombang\":1.1}" "$API" | python3 -c 'import sys,json;print(json.load(sys.stdin)["status"])')" success
cek "nilai benar-benar berubah" "$(curl -s -H "Authorization: Bearer $T_ADMIN" "$API?limit=1" | python3 -c 'import sys,json;print(json.load(sys.stdin)["data"][0]["suhu_air"])')" 30.50
cek "DELETE -> sukses" "$(curl -s -X DELETE -H "Authorization: Bearer $T_ADMIN" -H "$J" -d "{\"id\":$ID}" "$API" | python3 -c 'import sys,json;print(json.load(sys.stdin)["status"])')" success

echo "=== 6. Cara kirim alternatif & CORS ==="
cek "header X-API-Token diterima"    "$(kode -H "X-API-Token: $T_PEMBACA" "$API")" 200
cek "OPTIONS (preflight) tanpa token -> 204" "$(kode -X OPTIONS "$API")" 204
cek "preflight mengizinkan header Authorization" "$(curl -s -D- -o /dev/null -X OPTIONS "$API" | grep -ci 'Access-Control-Allow-Headers:.*Authorization')" 1

echo "=== 7. Token dicabut / kedaluwarsa -> 401 ==="
mariadb -uroot -e "update oseanografi.api_token set aktif=0 where hak='pembaca'"
cek "token pembaca DICABUT"          "$(kode -H "Authorization: Bearer $T_PEMBACA" "$API")" 401
mariadb -uroot -e "update oseanografi.api_token set aktif=1 where hak='pembaca'; update oseanografi.api_token set kedaluwarsa=NOW() - INTERVAL 1 HOUR where hak='pembaca'"
cek "token pembaca KEDALUWARSA"      "$(kode -H "Authorization: Bearer $T_PEMBACA" "$API")" 401
mariadb -uroot -e "update oseanografi.api_token set kedaluwarsa=NOW() + INTERVAL 1 DAY where hak='pembaca'"
cek "token belum kedaluwarsa tetap sah" "$(kode -H "Authorization: Bearer $T_PEMBACA" "$API")" 200
mariadb -uroot -e "update oseanografi.api_token set kedaluwarsa=NULL where hak='pembaca'"

echo "=== 8. Penyimpanan token ==="
cek "token asli tidak ada di database" "$(mariadb -uroot -N -e "select count(*) from oseanografi.api_token where token_hash in ('$T_ADMIN','$T_PEMBACA','$T_PERANGKAT') or token_hash like 'osn\_%'")" 0
cek "semua hash 64 karakter (SHA-256)" "$(mariadb -uroot -N -e "select count(*) from oseanografi.api_token where char_length(token_hash)<>64")" 0
echo "=== SELESAI ==="
