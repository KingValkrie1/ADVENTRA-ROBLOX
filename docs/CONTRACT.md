# Kontrak Integrasi (v0.3.0)

Berlaku untuk AI 2 dan AI 3. Perubahan kontrak hanya lewat AI 1.
**Status: belum dites di Studio, jadi masih bisa berubah.** Sebelum tes lulus, AI 2 dan AI 3 hanya menulis konsep di `docs/concepts/<nama>.md`, bukan kode.

## Koordinat
- Satuan tile, `x` ke kanan, `y` ke bawah, mulai dari 0. Posisi karakter adalah titik kakinya.
- Satu tile = 24x24 piksel gambar. Frame karakter di game 60x60, titik kaki 30,52.
- Arah: 0 diam, 1 bawah, 2 kiri, 3 kanan, 4 atas.

## Map dan gambar (`tools/world_art.py`)
- Tata letak desa, benda, NPC, tanah, dan tabrakan diubah di `tools/world_art.py`, lalu jalankan `python3 tools/world_art.py`.
- Hasilnya (`MapConfig`, `Art`, `World/Images/`) jangan diedit tangan.
- `rows`: `.` bisa dilewati, `#` padat, `~` air. Pinggir harus solid.
- Gambar dibentuk di client dengan EditableImage (`client/World/ImageLoader`), tanpa upload asset. Di game yang sudah dipublish, aktifkan "Allow Mesh / Image APIs".
- Karakter: `tools/character_art.py`, lihat [ART_BIBLE.md](ART_BIBLE.md).

## Gerak (AI 1)
- `WorldRules.step` dan `WorldRules.blocked` adalah satu-satunya aturan tabrakan.
- Server mensimulasikan 20 kali per detik. Kecepatan 4 tile/detik.

## Kabar antar-modul (`context.events`)
| Nama | Sisi | Argumen |
| --- | --- | --- |
| `characterReady` | server | player, username |
| `characterReady` | client | username |
| `moveDirection` | client | arah |
| `appearance` | client | nama kelas pemain sendiri |

## Yang belum ada (perlu dibuat AI 1 dulu)
- Akses posisi pemain dari service lain (dibutuhkan combat).
- Entity non-pemain (monster, NPC) di server, snapshot, dan renderer.
- Animasi attack, skill, hit, death di client (gambar sudah ada).
