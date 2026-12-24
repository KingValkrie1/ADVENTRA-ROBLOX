# Progres

## Audit awal (2026-12-24)
Repository kosong: tidak ada commit, branch, atau file. Tidak ada pekerjaan Lead Developer sebelumnya yang tersimpan di sini.

## Koreksi arah (2026-12-24)
Game dipastikan **2D top-down**. Lantai dan spawn 3D dihapus dari project, karakter 3D bawaan dimatikan.

## Sudah ada (v0.3.0, 2026-12-24)
Pemilik menyetujui 2D top-down. Prototype: username, desa awal 48x36 (rumah, alun-alun, air mancur, danau, kebun; rumah belum bisa dimasuki), sprite pemain, gerak 4 arah, kamera, tabrakan, animasi idle dan jalan, keypad dan WASD, pemain lain terlihat.

| Jenis tes | Hasil |
| --- | --- |
| Modul murni (`tests/run.luau`) | Lulus |
| Cek tipe (luau-lsp) | Bersih |
| Simulasi tiruan Roblox (`tests/smoke`) | 12 cek lulus |
| **Roblox Studio** | **Belum** |

Tiruan tidak memeriksa tampilan, sentuhan asli, jaringan asli, atau DataStore asli.

Tata letak HUD mengikuti referensi TWOM dari pemilik (ikon dan gambar buatan sendiri). Tombol HUD dan angka HP/MP/Lv/EXP belum berfungsi.

Gambar detail (`assets/atlas.png`) dan Pohon Induk serta kedai sudah dibuat. Belum tampil di game sebelum atlas diunggah dan ID-nya diisi.

HUD dirombak dengan ikon 24x24 (`tools/ui_art.py`). Jumlah objek HUD sekitar 3.400 (statis); performa di HP asli belum diukur.

## Belum ada
Combat, monster, EXP/level, class, skill, quest, item, equipment, NPC, dialog, inventory, HUD, dungeon, party, guild, trading, PvP, audio, simpan posisi, cerita dan dunia.

## Rencana berikutnya
1. **Pemilik: tes v0.3.0 di Studio.**
2. Perbaiki temuan.
3. API posisi dan entity untuk monster, lalu combat (AI 2); NPC dan map (AI 3).

## Cara tes v0.3.0
Buka `ADVENTRA.rbxlx`, `View > Output`, tekan Play.
- [ ] Layar nama muncul; nama 2 huruf ditolak; nama sah diterima
- [ ] Map dan karakter tampil, tidak ada karakter 3D
- [ ] WASD dan panah: gerak 4 arah, animasi jalan, diam saat dilepas
- [ ] Kamera mengikuti karakter
- [ ] Tertahan pohon, air, tembok
- [ ] Keypad bisa diklik dan digeser dengan mouse
- [ ] `Test > Device` pilih HP Android: ukuran pas, keypad bisa dipakai
- [ ] `Test > Clients and Servers`, 2 pemain: saling terlihat bergerak
- [ ] Output: `Server jalan, 3 service, 0 error`, tanpa teks merah
