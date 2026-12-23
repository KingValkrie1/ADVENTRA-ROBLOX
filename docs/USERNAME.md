# Character Username

Login memakai akun Roblox. Username adalah nama karakter di dalam ADVENTRA.

## Aturan
- 3-16 karakter: `A-Z`, `a-z`, `0-9`, `_` (batasan karakter ini usulan AI 1).
- Tidak case-sensitive: `Aria` = `ARIA`. Huruf asli tetap ditampilkan.
- Satu nama hanya milik satu UserId. Satu karakter punya satu nama, permanen.
- Harus lolos filter teks Roblox.

## Penyimpanan
| DataStore | Kunci | Isi |
| --- | --- | --- |
| `UsernameReservations_v1` | username huruf kecil | `userId`, `display` |
| `Characters_v1` | UserId | `pending`, lalu `username` |

Urutan: catat `pending` di profil, rebut nama dengan `UpdateAsync`, sahkan di profil. Kalau DataStore gagal di tengah, mencoba lagi aman; reservasi lama dilepas saat pemain memilih nama lain.

## Di Studio
File yang belum dipublish tidak punya DataStore, jadi dipakai memori sementara dan muncul peringatan. Untuk tes penyimpanan asli: publish game, lalu aktifkan `Game Settings > Security > Enable Studio Access to API Services`.

Nama yang dibuat saat tes dengan DataStore asli benar-benar terpakai.

## Privasi
Profil disimpan per UserId. Kalau Roblox meneruskan permintaan penghapusan data, hapus kedua entri.
