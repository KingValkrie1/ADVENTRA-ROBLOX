# ADVENTRA

Fantasy Isekai MMORPG untuk Roblox. Pemain memulai hidup baru di dunia fantasi penuh monster, sihir, guild, dungeon, dan quest.

**Status: fondasi teknis (v0.1.0). Belum ada gameplay.** Detail: [docs/PROGRESS.md](docs/PROGRESS.md).

## Cara mencoba di PC (warnet)
1. Ambil file `ADVENTRA.rbxlx` (dikirim AI 1 di chat, atau build sendiri di bawah).
2. Pasang/buka Roblox Studio, login.
3. `File > Open from File` lalu pilih `ADVENTRA.rbxlx`.
4. Buka `View > Output`, tekan **Play**.

## Build dari source
Butuh [Rojo](https://github.com/rojo-rbx/rojo) 7.5.1:

    rojo build -o build/ADVENTRA.rbxlx

Tes modul murni (butuh [Luau CLI](https://github.com/luau-lang/luau)):

    luau tests/run.luau

## Dokumen
- [Arsitektur](docs/ARCHITECTURE.md)
- [Standar coding dan integrasi](docs/STANDARDS.md)
- [Pembagian file tiap AI](docs/OWNERSHIP.md)
- [Progres dan rencana](docs/PROGRESS.md)
