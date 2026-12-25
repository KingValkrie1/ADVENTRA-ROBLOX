# ADVENTRA

**2D top-down** Fantasy Isekai MMORPG untuk Roblox, terinspirasi gaya main The World of Magic dengan dunia dan aset original. Pemain memulai hidup baru di dunia fantasi penuh monster, sihir, guild, dungeon, dan quest.

**Status: v0.4.0, prototype jalan-jalan 2D. Belum dites di Roblox Studio.** Detail: [docs/PROGRESS.md](docs/PROGRESS.md).

## Cara mencoba di PC (warnet)
1. Download [`release/ADVENTRA.rbxlx`](release/ADVENTRA.rbxlx) (buka filenya di GitHub, lalu tekan tombol download). AI 1 membuat ulang file ini setiap versi baru.
2. Pasang/buka Roblox Studio, login.
3. `File > Open from File` lalu pilih `ADVENTRA.rbxlx`.
4. Buka `View > Output`, tekan **Play**, lalu buat nama karakter. Gerak: WASD/panah atau keypad (bisa diklik mouse).

## Build dari source
Butuh [Rojo](https://github.com/rojo-rbx/rojo) 7.5.1:

    python3 tools/character_art.py   # sprite sheet
    python3 tools/world_art.py       # desa, NPC, data gambar
    rojo build -o build/ADVENTRA.rbxlx

Tes modul murni (butuh [Luau CLI](https://github.com/luau-lang/luau)):

    luau tests/run.luau

Simulasi server dan dua client dengan tiruan Roblox:

    python3 tests/smoke/run.py

## Dokumen
- [Art bible karakter](docs/ART_BIBLE.md)
- [Arsitektur 2D](docs/ARCHITECTURE.md)
- [Character Username](docs/USERNAME.md)
- [Kontrak integrasi](docs/CONTRACT.md)
- [Standar coding dan integrasi](docs/STANDARDS.md)
- [Pembagian file tiap AI](docs/OWNERSHIP.md)
- [Progres dan rencana](docs/PROGRESS.md)
