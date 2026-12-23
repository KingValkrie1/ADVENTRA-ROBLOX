# Progres

## Audit awal (2026-12-24)
Repository kosong: tidak ada commit, branch, atau file. Tidak ada pekerjaan Lead Developer sebelumnya yang tersimpan di sini.

## Koreksi arah (2026-12-24)
Game dipastikan **2D top-down**. Lantai dan spawn 3D dihapus dari project, karakter 3D bawaan dimatikan.

## Sudah ada (v0.2.0)
| Bagian | Dites otomatis | Dites di Roblox Studio |
| --- | --- | --- |
| Loader, RateLimiter, Validate | Ya | Belum |
| Aturan dan reservasi username | Ya, dengan DataStore tiruan | Belum |
| UsernameService, filter teks, DataStore asli | Hanya cek tipe | Belum |
| Layar nama karakter (sementara) | Hanya cek tipe | Belum |

Total 29 tes lulus.

## Belum ada
Gerak, kamera, map, sprite (rancangan 2D masih usulan), combat, monster, EXP/level, class, skill, quest, item, equipment, NPC, dialog, inventory, HUD, dungeon, party, guild, trading, PvP, audio, dokumen cerita dan dunia.

## Rencana berikutnya
1. **Pemilik: tes v0.2.0 di Studio dan setujui/ubah rancangan 2D.**
2. Prototype 2D: satu karakter kotak bergerak di map grid kecil, kamera mengikuti, divalidasi server.
3. Sprite dan map (AI 3), cerita dan dunia.
4. Combat dan monster (AI 2).

## Checklist tes v0.2.0
- [ ] Muncul layar "Pilih nama karaktermu", tidak ada karakter 3D
- [ ] Nama 2 huruf ditolak
- [ ] Nama sah diterima, muncul "Selamat datang"
- [ ] Output: `Server jalan, 2 service, 0 error`
- [ ] Tidak ada teks merah dari ADVENTRA (peringatan kuning soal DataStore wajar)
