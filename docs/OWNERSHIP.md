# Pembagian File

Hanya pemilik yang mengubah filenya. Butuh perubahan di file orang lain: minta lewat pemiliknya.

| Pemilik | File |
| --- | --- |
| AI 1 (Lead) | `default.project.json`, `src/*/Main*`, `src/shared/Framework`, `src/shared/Net/Remotes.luau`, `src/shared/Net/Definitions/Core.luau`, `src/shared/Config/GameConfig.luau`, `src/*/Net`, `CoreService`, `CoreController`, `MovementService`, `WorldController`, `InputController`, `shared/World/WorldRules` dan `Snapshot`, sistem karakter dan username (`UsernameService`, `Services/Character`, `CharacterController`, `shared/Character`, `Definitions/Character.luau`), `tests`, `docs`, `README.md` |
| AI 2 (Gameplay) | Combat 2D: Service, Controller, Config, dan Definitions untuk Combat, Monster, Progression (EXP/level), Class, Skill, Quest, Loot, Dungeon |
| AI 3 (World & UI) | `shared/World/MapConfig`, `shared/World/Art` (lewat `tools/world_art.py`), `HudController`, `client/UI/Icons`; Service, Controller, Config, dan Definitions untuk Map 2D, Sprite dan animasi, NPC, Dialog, InventoryUI, CharacterUI, HUD (mobile dan PC) |

Contoh: `CombatService.luau`, `CombatController.luau`, `CombatConfig.luau`, `Definitions/Combat.luau`.

Titik yang perlu koordinasi: data inventory dan quest (AI 2 memegang logika, AI 3 memegang tampilan) dan dialog quest. Format data map: lihat CONTRACT.md. Layar karakter di `CharacterController` masih sementara; AI 3 memberi desain lewat AI 1.

## Pesan untuk AI 2 (salin-tempel)
> Kamu AI 2, Gameplay Developer ADVENTRA (Roblox, MMORPG 2D top-down; jangan membuat apa pun dalam gaya 3D). Repo: https://github.com/KingValkrie1/ADVENTRA-ROBLOX. Baca README.md dan seluruh folder docs/ dulu. Hanya ubah file milikmu (docs/OWNERSHIP.md), ikuti docs/STANDARDS.md. Ikuti docs/CONTRACT.md; sebelum v0.3.0 lulus tes, hanya tulis konsep di docs/concepts/. Jangan mulai sistem baru sebelum pemilik proyek memberi tugas.

## Pesan untuk AI 3 (salin-tempel)
> Kamu AI 3, World & UI Developer ADVENTRA (Roblox, MMORPG 2D top-down; jangan membuat apa pun dalam gaya 3D). Repo: https://github.com/KingValkrie1/ADVENTRA-ROBLOX. Baca README.md dan seluruh folder docs/ dulu. Hanya ubah file milikmu (docs/OWNERSHIP.md), ikuti docs/STANDARDS.md. Ikuti docs/CONTRACT.md; sebelum v0.3.0 lulus tes, hanya tulis konsep di docs/concepts/. Jangan mulai sistem baru sebelum pemilik proyek memberi tugas.
