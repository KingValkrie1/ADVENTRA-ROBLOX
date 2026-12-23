# Standar Coding dan Integrasi

## Kode
- Luau, baris pertama `--!strict`. File `.luau`, indent tab.
- Nama modul `PascalCase`; server berakhiran `Service`, client `Controller`.
- Angka balancing dan data (monster, item, quest) di `src/shared/Config`, bukan di logika.
- Game 2D: jangan pakai `Humanoid`, fisika, atau kamera 3D untuk gameplay.
- Jangan percaya nilai dari client (damage, EXP, gold, posisi target).
- Mobile: hindari loop per-frame yang tidak perlu; gunakan event; batasi jumlah part.
- Jangan menyebut fitur "selesai" sebelum dites di Studio.

- Teks buatan pemain yang dilihat pemain lain wajib lewat filter `TextService`.

## Menambah sistem (contoh: Combat)
1. `src/shared/Net/Definitions/Combat.luau`: daftar remote. Nama harus unik di seluruh proyek.
2. `src/shared/Config/CombatConfig.luau`: angka.
3. `src/server/Services/CombatService.luau`: `Init(context)` daftarkan `context.net.on(...)`; `Start()` mulai berjalan.
4. `src/client/Controllers/CombatController.luau`: input dan efek.

Tidak perlu mengubah `Main`. Modul pembantu ditaruh di subfolder (misalnya `Services/Combat/`); hanya ModuleScript langsung di `Services`/`Controllers` yang di-Init otomatis.

Di `Init` jangan memanggil service lain. Komunikasi antar-service dibahas dulu dengan AI 1.

## Git
- Satu branch per tugas: `ai2/<tugas>`, `ai3/<tugas>`. Buat Pull Request ke `main`.
- AI 1 me-review dan menggabungkan. Jangan push langsung ke `main`.
- Sebelum PR: `luau tests/run.luau` lulus dan `rojo build` berhasil.

## Isi PR
Apa yang dibuat, file yang disentuh, cara mengetes, dan apa yang **belum** dites.
