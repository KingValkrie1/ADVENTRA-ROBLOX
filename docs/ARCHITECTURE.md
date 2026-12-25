# Arsitektur

Prinsip: **server yang memutuskan**. Client hanya mengirim permintaan dan menampilkan hasil.

| Folder | Di Roblox Studio | Isi |
| --- | --- | --- |
| `src/shared` | ReplicatedStorage/Shared | Config, framework, definisi remote (terlihat client, jangan taruh rahasia) |
| `src/server` | ServerScriptService/Server | Logika game |
| `src/client` | StarterPlayerScripts/Client | Input dan tampilan |

`default.project.json` mengatur pemetaan ini dan mematikan karakter 3D bawaan (`CharacterAutoLoads = false`).

## Dunia 2D (disetujui 2026-12-24)
Tidak memakai karakter, fisika, atau kamera 3D Roblox.

| Bagian | File |
| --- | --- |
| Map (data) | `shared/World/MapConfig` |
| Aturan gerak dan tabrakan | `shared/World/WorldRules` |
| Paket posisi (7 byte per pemain) | `shared/World/Snapshot` |
| Gambar, benda, NPC (data) | `shared/World/Art`, `World/Images`, `World/ImageCodec` |
| Membuat gambar di client | `client/World/ImageLoader` |
| Posisi resmi pemain | `server/Services/MovementService` |
| Gambar tile, pemain, kamera | `client/Controllers/WorldController` |
| Keypad dan WASD | `client/Controllers/InputController` |

Client mengirim arah saja. Gerak sendiri diprediksi di client lalu disamakan dengan server; pemain lain diinterpolasi. Posisi tidak disimpan: setiap masuk mulai di spawn. Semua posisi dikirim ke semua pemain (belum difilter jarak; cukup untuk map kecil).

## Alur
1. `Main.server` membuat remote, memuat semua ModuleScript di `Services` (Init semua, lalu Start semua).
2. `Main.client` melakukan hal sama untuk `Controllers`.
3. `CoreController` mengirim `ClientReady`, `CoreService` membalas `Welcome`.

## Remote
Didefinisikan di `src/shared/Net/Definitions/<Sistem>.luau`. Server membuatnya otomatis. Setiap remote client->server dibatasi frekuensinya (`rate`, `burst`) dan dicek jumlah serta tipe argumennya (`args`).

Pengecekan tipe belum cukup: handler tetap wajib memeriksa aturan game (jarak, cooldown, kepemilikan item, apakah pemain hidup).

## Belum diputuskan / belum dibuat
- Penyimpanan data baru untuk username. Level, gold, dan item belum disimpan.
- Data ber-bentuk table dari client ditolak; kalau dibutuhkan, tambahkan validator khusus.
