# ADVENTRA Character Art Bible

Gaya: pixel art MMORPG fantasi klasik, top-down tiga perempat, chibi. Semua aset dibuat sendiri dengan `tools/character_art.py` dan `tools/world_art.py`; TWOM hanya acuan suasana, tidak ada aset yang disalin.

![Empat kelas](../assets/characters/reference/kelas.png)

## Aturan gambar
- Kotak karakter 32x48 di dalam frame 80x80. Titik kaki (anchor) 40,62.
- Kepala besar (kira-kira separuh tinggi), badan pendek, mata 3x5 dengan kilau.
- Garis tepi 1 piksel warna `#2c1a26` di tiap lapisan.
- Cahaya dari kiri atas. Tiap bahan memakai 3 nada: terang, dasar, gelap.
- Tanpa anti-alias. Perbesar hanya dengan nearest neighbor.
- Tampak kanan adalah cermin tampak kiri (senjata ikut berpindah tangan).
- Saat diam, senjata tidak boleh menutupi wajah.

## Kelas
| Kelas | Senjata | Ciri siluet | Warna utama |
| --- | --- | --- | --- |
| Warrior | pedang + perisai | ikat kepala emas, jubah merah, pauldron bulat | biru baja, emas, merah |
| Ranger | busur | topi berbulu, tabung panah, rambut pirang | hijau, kulit samak |
| Mage | tongkat kristal | topi runcing, rambut panjang, jubah panjang | ungu, sian, emas |
| Breaker | palu besar | tanduk, pauldron berduri, rambut jabrik | besi gelap, merah, oranye |

## Referensi
- Depan, samping, belakang: `assets/characters/reference/arah.png`
- Animasi: `animasi_depan.png`, `animasi_samping.png`, `animasi.gif`
- Palet: `palet.png` dan `assets/characters/palette.json`

## Animasi
| Nama | Frame | FPS |
| --- | --- | --- |
| idle | 4 | 4 |
| walk | 4 | 8 |
| run | 4 | 11 |
| attack | 4 | 10 |
| skill | 4 | 8 |
| hit | 2 | 8 |
| death | 4 | 6 |

## Sprite sheet (PNG transparan)
`assets/characters/<kelas>/<kelas>_{move,action,react}.png`. Baris = bawah, kiri, kanan, atas. Kolom = frame berurutan:
- `move` (12 kolom): idle, walk, run
- `action` (8 kolom): attack, skill
- `react` (6 kolom): hit, death

Ukuran tiap sheet di bawah 1024 piksel. Urutan lapisan dan jumlah frame ada di `manifest.json`.

## Kustomisasi (lapisan)
Di `<kelas>/layers/`: `cape, body, clothing, armor, face, hair, accessory, offhand, weapon, effect`, dengan tata letak sama persis dengan sheet utuh. Tumpuk sesuai `layerOrder` (berbeda per arah). Sheet utuh sudah termasuk bayangan tanah; lapisan tidak.

Batasan: lapisan antar-kelas berbagi posisi badan yang sama, tetapi kombinasinya belum diperiksa satu per satu.

## Di dalam game (saat ini)
Yang dipakai game: idle (2 frame) dan walk (4 frame) untuk 4 kelas, plus 7 NPC. Run, attack, skill, hit, death sudah digambar tetapi belum dipakai karena sistemnya belum ada. Pemilihan kelas belum ada: penampilan sementara bergilir menurut urutan masuk.

## Belum dibuat
Varian 48x64, pilihan rambut/wajah tambahan, set equipment selain perlengkapan awal tiap kelas.
