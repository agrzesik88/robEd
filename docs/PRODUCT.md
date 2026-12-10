# NEON MAZE — product plan (2026-12-10)

## Market and positioning
Roblox discovery rewards engagement, retention and monetization. Official references:
- https://create.roblox.com/docs/discovery
- https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- https://create.roblox.com/docs/production/monetization/paid-random-items

Pet Simulator 99, Blox Fruits and Steal An Egg demonstrate demand for collection and progression. Third-party December 2026 partial-month chart: https://playsurge.gg/reports/roblox-december-2026. Popularity is not evidence that a clone will make money. Differentiate through short, skill-based, procedural arcade runs and friendly collection, rather than passive clicking.

## Alpha delivered
Six procedural themes, three modes, 24 collectible color variants, earn-only capsules, visible exact odds, deterministic crafting, personal records, per-world mastery counts, server-authoritative gameplay, separate arenas in a shared server, profile persistence in published Roblox, audio and keyboard/touch/D-pad input. All world themes use the same underlying maze generator; not six hand-authored worlds. Studio saves are intentionally ephemeral.

## Roadmap to 200+ hours of meaningful optional play (design budget, not measured)
| Content target | Estimated hours |
|---|---:|
| 12 worlds, 6 bespoke mechanics each, tutorials and campaigns | 35 |
| Cooperative expeditions, boss puzzles and teamwork | 45 |
| Handcrafted challenge packs and rotating procedural seeds | 45 |
| Collection, crafting and cosmetic mastery goals | 35 |
| Skill challenges, speedruns, community levels | 45 |
| Total non-overlapping target | 205 |

Estimate must be verified by real playtests; no mandatory grind to reach 200 hours. Alpha does not contain all these features. Build and validate one content slice at a time. Avoid forced daily streaks, timed pressure to buy, paid randomness or power boosts.

## Business model
Free access; fixed, previewable cosmetic packs, trails, avatar skins and emotes at transparent prices. First guaranteed Founder cosmetic pass (suggest 99 Robux), default disabled until configured with a real pass ID. No paid capsules, no purchasable capsule currency, no trading or pay-to-win. Future paid cosmetics must not affect random reward acquisition. No spending prompts on losses or directed at children. Check Roblox current rules and regional restrictions before launch.

## Evidence-led release gates
1. Private tests: 20–30 consenting testers; verify first run, inputs, camera, mobile performance and server persistence; fix errors before acquiring traffic.
2. Closed beta: improve voluntary replay, D1/D7 retention, first-run completion, capsule comprehension and crash rates. Instrument server-side starts/finishes/capsule opens; measure funnel in Creator Analytics. No fabricated targets based on competitor income.
3. Public release: add original licensed sound and art, co-op and enough differentiated content; configure fixed purchases only after entitlement testing. Test purchase, reconnect, DataStore failures and multiple players.
4. Scale ad spend only after measuring cohort retention and actual earned Robux versus acquisition cost. Keep content production low-cost through procedural generation and modular worlds.

## QA before publication
Studio Play and 2-player test, reconnect after autosave in a private published universe, mobile emulator, real mobile, gamepad, sprint timing, all modes and themes, collision/reset/pause, all probabilities and duplicate crafting, malicious RemoteEvent inputs, pass entitlement, profile load/save errors. Verify built-in audio resolves in Studio; replace with original or licensed assets if not. No claim of production readiness until these pass.
