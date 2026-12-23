# Arsitektur

Prinsip: **server yang memutuskan**. Client hanya mengirim permintaan dan menampilkan hasil.

| Folder | Di Roblox Studio | Isi |
| --- | --- | --- |
| `src/shared` | ReplicatedStorage/Shared | Config, framework, definisi remote (terlihat client, jangan taruh rahasia) |
| `src/server` | ServerScriptService/Server | Logika game |
| `src/client` | StarterPlayerScripts/Client | Input dan tampilan |

`default.project.json` mengatur pemetaan ini, plus lantai dan spawn sementara untuk tes.

## Alur
1. `Main.server` membuat remote, memuat semua ModuleScript di `Services` (Init semua, lalu Start semua).
2. `Main.client` melakukan hal sama untuk `Controllers`.
3. `CoreController` mengirim `ClientReady`, `CoreService` membalas `Welcome`.

## Remote
Didefinisikan di `src/shared/Net/Definitions/<Sistem>.luau`. Server membuatnya otomatis. Setiap remote client->server dibatasi frekuensinya (`rate`, `burst`) dan dicek jumlah serta tipe argumennya (`args`).

Pengecekan tipe belum cukup: handler tetap wajib memeriksa aturan game (jarak, cooldown, kepemilikan item, apakah pemain hidup).

## Belum diputuskan / belum dibuat
- Penyimpanan data pemain (DataStore). Harus ada sebelum level, gold, atau item dibuat permanen.
- Data ber-bentuk table dari client ditolak; kalau dibutuhkan, tambahkan validator khusus.
