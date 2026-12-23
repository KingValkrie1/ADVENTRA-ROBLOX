# Arsitektur

Prinsip: **server yang memutuskan**. Client hanya mengirim permintaan dan menampilkan hasil.

| Folder | Di Roblox Studio | Isi |
| --- | --- | --- |
| `src/shared` | ReplicatedStorage/Shared | Config, framework, definisi remote (terlihat client, jangan taruh rahasia) |
| `src/server` | ServerScriptService/Server | Logika game |
| `src/client` | StarterPlayerScripts/Client | Input dan tampilan |

`default.project.json` mengatur pemetaan ini dan mematikan karakter 3D bawaan (`CharacterAutoLoads = false`).

## Rancangan 2D (USULAN, menunggu persetujuan pemilik; belum diimplementasi)
Game disimulasikan penuh dalam 2D. Tidak memakai karakter, fisika, atau kamera 3D Roblox.

- **Dunia:** grid tile. Posisi adalah `Vector2` dalam satuan tile. Map dan tile yang tidak bisa dilewati berupa data di `src/shared/Config`.
- **Server:** menyimpan posisi semua pemain dan monster. Client mengirim arah gerak; server menghitung posisi, tabrakan, jangkauan serangan, dan damage.
- **Replikasi:** server mengirim posisi beberapa kali per detik lewat `UnreliableRemoteEvent`, hanya untuk yang berada di dekat pemain. Client menghaluskan gerak (interpolasi).
- **Tampilan:** `ScreenGui` berisi `ImageLabel`. Animasi memakai sprite sheet (`ImageRectOffset`), piksel tajam (`ResampleMode = Pixelated`). Kamera adalah pergeseran layer map mengikuti pemain.
- **Performa HP:** hanya tile dan sprite yang terlihat yang dibuat; objek dipakai ulang.
- **Input:** joystick di layar (HP), WASD (PC).

Alternatif yang tidak dipilih: dunia 3D dengan kamera dari atas dan sprite billboard. Lebih cepat dibuat karena gerak dan replikasi gratis dari Roblox, tetapi tetap game 3D yang dibuat mirip 2D.

Konsekuensi usulan: gerak, tabrakan, dan replikasi harus kita tulis sendiri. Gambar sprite harus diunggah ke Roblox (lewat moderasi).

Perlu perubahan framework sebelum dipakai: dukungan `UnreliableRemoteEvent` di definisi remote.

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
