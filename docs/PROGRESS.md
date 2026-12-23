# Progres

## Audit awal (2026-12-24)
Repository kosong: tidak ada commit, branch, atau file. Tidak ada pekerjaan Lead Developer sebelumnya yang tersimpan di sini.

## Sudah ada (v0.1.0)
| Bagian | Dites otomatis | Dites di Roblox Studio |
| --- | --- | --- |
| Loader, RateLimiter, Validate | Ya (16 tes) | Belum |
| Remote server/client, handshake | Hanya cek tipe | Belum |
| Build file `.rbxlx` | Ya (berhasil dibuat) | Belum dibuka |
| Lantai dan spawn tes | - | Belum |

## Belum ada
Penyimpanan data, combat, monster, EXP/level, class, skill, quest, item, equipment, NPC, map asli, UI, dungeon, party, guild, trading, PvP, audio. Dokumen dunia dan cerita (Tahap 1) juga belum.

## Rencana berikutnya
1. **Pemilik proyek: tes v0.1.0 di Studio.**
2. Tahap 1: dunia, cerita, gameplay loop (disetujui pemilik).
3. Tahap 2: movement, kamera, sistem dasar.
4. Tahap 3: combat, monster, EXP (AI 2), setelah Tahap 2 jalan. Penyimpanan data dibuat sebelum progres dibuat permanen.

AI 2 dan AI 3 belum perlu menulis kode sampai langkah 1 lulus.

## Checklist tes v0.1.0
- [ ] Karakter muncul di spawn dan bisa jalan serta lompat
- [ ] Output: `[ADVENTRA] Server jalan, 1 service, 0 error`
- [ ] Output: `[ADVENTRA] <nama> siap`
- [ ] Output: `[ADVENTRA] Tersambung ke server, versi 0.1.0`
- [ ] Tidak ada teks merah dari ADVENTRA
