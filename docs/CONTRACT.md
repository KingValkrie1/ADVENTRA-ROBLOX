# Kontrak Integrasi (v0.3.0)

Berlaku untuk AI 2 dan AI 3. Perubahan kontrak hanya lewat AI 1.
**Status: belum dites di Studio, jadi masih bisa berubah.** Sebelum tes lulus, AI 2 dan AI 3 hanya menulis konsep di `docs/concepts/<nama>.md`, bukan kode.

## Koordinat
- Satuan tile, `x` ke kanan, `y` ke bawah, mulai dari 0. Posisi karakter adalah titik kakinya.
- Satu tile = 16x16 piksel sprite. Karakter 16x18.
- Arah: 0 diam, 1 bawah, 2 kiri, 3 kanan, 4 atas.

## Map (`shared/World/MapConfig.luau`, AI 3)
- `rows`: satu string per baris, panjang sama, maksimal 255x255. Pinggir harus solid.
- `solid`: huruf tile yang tidak bisa dilewati. `spawn`: titik muncul.
- Huruf tile baru juga butuh tampilan di tabel `TILES` di `WorldController` (minta ke AI 1). Maksimal 7 kotak hiasan per tile.

## Gambar
- `tools/art.py` menghasilkan `assets/atlas.png` dan `shared/World/Atlas.luau`. Huruf map baru butuh gambar dengan nama huruf itu.
- ID gambar yang sudah diunggah diisi di `shared/World/AssetConfig.luau`. Kosong: tampilan sederhana dari kode.

## Gerak (AI 1)
- `WorldRules.step` dan `WorldRules.blocked` adalah satu-satunya aturan tabrakan.
- Server mensimulasikan 20 kali per detik. Kecepatan 4 tile/detik.

## Kabar antar-modul (`context.events`)
| Nama | Sisi | Argumen |
| --- | --- | --- |
| `characterReady` | server | player, username |
| `characterReady` | client | username |
| `moveDirection` | client | arah |

## Yang belum ada (perlu dibuat AI 1 dulu)
- Akses posisi pemain dari service lain (dibutuhkan combat).
- Entity non-pemain (monster, NPC) di server, snapshot, dan renderer.
- Sprite sheet dari gambar yang diunggah. Sprite sekarang data teks di `shared/World/Sprites.luau`.
