# NEON MAZE — Gacha Arcade (alpha 0.3)

Original Roblox arcade maze game. Six neon themes, three modes, 24 collectible color variants, earn-only capsules, crafting, personal records, keyboard/touch/gamepad, server-controlled gameplay and persistent profiles. Each player gets a separate arena in a shared server; cooperative gameplay is not implemented yet.

## Start in Roblox Studio (Windows)
1. Open the **Actions** tab of this repository, select a successful **Build and test Roblox place** run for your branch and download the **NeonMaze-Studio** artifact.
2. Extract the ZIP and open **NeonMaze.rbxlx** in Roblox Studio.
3. Press **F5 / Play**. Use WASD/arrows, on-screen directions or gamepad D-pad. P pauses (except Sprint), M mutes.
4. Choose Neon City / Explore first. Clear all sparks to earn a free capsule. Open it from the collection menu.
5. Studio uses temporary profiles; test persistence only in a private published experience.

Alternative build from source (Python 3.9+):
```powershell
git clone https://github.com/agrzesik88/robEd.git
cd robEd
git switch feature/neon-maze-foundation
python scripts/build.py
```
Open `dist/NeonMaze.rbxlx`. Or use Rojo with `rojo build -o NeonMaze.rbxlx` and `rojo serve`.

## Monetization
The free capsule currency cannot be purchased. All odds are visible; duplicates grant shards and a chosen standard skin costs 8 shards. No paid random items or boosts. The optional guaranteed Chrome Founder cosmetic game pass is disabled by default (PassId=0). Set a real pass ID in src/shared/Config.luau and rebuild only when the experience and pass exist; server checks ownership. No payments should be enabled before testing.

## Development
- src/shared: maze generator, config, collection economy.
- src/server: simulation, rate-limited actions, DataStore sessions and analytics.
- src/client: responsive menu, camera, inputs, HUD and sound.
- scripts: dependency-free XML build and standalone test harness.
- tests: manual Studio logic tests; CI compiles all scripts and runs pure logic checks.
- [Product plan and 205-hour design target](docs/PRODUCT.md).

Alpha: gameplay still needs Roblox Studio testing, especially camera, input, audio asset availability, save/restore and performance. It does not yet contain 200 hours of handcrafted content. No guaranteed revenue. Do not publish publicly until QA is complete.
