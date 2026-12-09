# Sources for 3d-building, roblox-game and roblox-build-loop

Everything in those three skills is written in our own words. The repos below were read (cloned read-only on
2026-12-01, none of their scripts run); where they disagreed, the official Roblox docs decided. Repos without a
license were used for general ideas and facts only, never for text or code.

| Source | License | Used for |
|---|---|---|
| [Roblox Creator Hub docs](https://create.roblox.com/docs) and [Roblox/creator-docs](https://github.com/Roblox/creator-docs) | CC-BY-4.0 (docs source) | Ground truth for every API name, default, limit and deprecation; Studio MCP; UI, input, design, analytics, monetization policy |
| [TabooHarmony/roblox-brain](https://github.com/TabooHarmony/roblox-brain) | MIT | Building, lighting, Luau, architecture, security, data, performance, Studio MCP field notes, UI and input traps |
| [nonlooped/roblox-suite](https://github.com/nonlooped/roblox-suite) | MIT | Networking, DataStores, MCP setup, UI containers |
| [ShiroKSH/skills](https://github.com/ShiroKSH/skills) | MIT | Scene spec, dry run and validate loop; overlap and stair checks; walls as spans around openings |
| [Roblox/studio-rust-mcp-server](https://github.com/Roblox/studio-rust-mcp-server) | MIT | Old MCP server's tool names and stateless `run_code` behaviour |
| [ohzw/roblox-dev-skills](https://github.com/ohzw/roblox-dev-skills) | No LICENSE file (README says MIT) | Ideas only: stateless call rules, skeleton/detail/verify phases, measured build failures |
| [brockmartin/roblox-game-skill](https://github.com/brockmartin/roblox-game-skill) | No license | Ideas only: topic outline for security, Luau, tycoon pads, game design |
| [sentinelcore/roblox-skills](https://github.com/sentinelcore/roblox-skills) | No license | Ideas only: topic outline for security and GUI |
| building-construction (taozhuo/game-dev-skills, via the [majiayu000/claude-skill-registry-data](https://github.com/majiayu000/claude-skill-registry-data) mirror) | Unknown upstream; mirror marks it restricted | Ideas only: named layer heights, one part helper, natural map borders |
| [AshExplained/roblox-skills](https://github.com/AshExplained/roblox-skills) | MIT | Recommended for install; economy source/sink table idea |
| [rondorkerin/gamestack](https://github.com/rondorkerin/gamestack) | MIT | Recommended for install; feedback budget idea |
| [Donchitos/Claude-Code-Game-Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) | MIT | Recommended for install (not used as a source) |
| [three.js docs](https://threejs.org/docs), [Godot docs](https://docs.godotengine.org), [Blender Python API](https://docs.blender.org/api/current/) | MIT / CC-BY-3.0 / CC-BY-SA | Engine notes in `3d-building/references/engines.md` |

## Sources for ui-design

Read 2026-12-06; everything paraphrased, no code or text copied.

| Source | License | Used for |
|---|---|---|
| [Adrian Krebs, "design-slop"](https://www.adriankrebs.ch/blog/design-slop/) | blog post | The measured tells and how common they are |
| [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Apache-2.0 | Anti-pattern list and the idea of a deterministic detector |
| [heydamir/unslop](https://github.com/heydamir/unslop) (Damir Sokolovsky) | CC BY 4.0 | "Decoration on content, not chrome"; radius, spacing and motion ranges |
| [github/awesome-copilot anti-ui-slop](https://github.com/github/awesome-copilot) | MIT | Cross-check of the list |
| [Pixelslop pattern catalog](https://www.npmjs.com/package/pixelslop) | not stated | Ideas only: which tells can be counted (thresholds rewritten) |
| [Laith0003/ux-skill wiki](https://github.com/Laith0003/ux-skill/wiki/Anti-AI-slop-ban-list) | not stated | Ideas only |
| [Anthropic frontend-design skill](https://github.com/anthropics/skills) | see its LICENSE.txt | Ideas only: plan tokens first, second-generation tells |
| Kosta Canatselis "Spot the Slop", Daryna "The Anatomy of AI Slop" | articles | Why the defaults happen |
| NN/g (visual hierarchy, animation duration, glassmorphism), WCAG 2.2, Butterick's Practical Typography, Refactoring UI (via published notes), Radix spacing, Material motion tokens, Okabe-Ito palette | public guidance | Fundamentals numbers |
| Roblox Creator Hub (UI/UX design, appearance modifiers, Font, 9-slice, UI styling) and DevForum design threads; Celia Hodent's game UX work | docs, posts | Game UI and Roblox specifics |

## Sources for icons, thumbnails, Blender meshes and the effort bar (2.3.0)

Read 2026-12-08; everything paraphrased, no code or text copied. Roblox docs decided where sources disagreed.

| Source | License | Used for |
|---|---|---|
| Roblox Creator Hub: game icons, thumbnails, promotional thumbnails, badges, game passes, developer products, Open Cloud icons and thumbnails, 3D Importer, Blender, export requirements, mesh and texture specifications, meshes, collisions, performance, environmental-art curriculum, physics units | CC-BY-4.0 (docs source) | Every spec, limit and policy |
| Roblox thumbnails API listing (served sizes) and DevForum staff posts (16:9 thumbnails on Home, Thumbnail Personalization, custom-thumbnail eligibility, low-quality content) | docs, posts | Display sizes, A/B testing, visibility rules |
| Studio MCP `rbx-import-asset` skill (Roblox, read in Studio) | Roblox | Upload-then-insert flow and its caveats (scale, colors, permanence) |
| RBXGFX top-games thumbnail study, RoWatcher icon and thumbnail articles, DevForum GFX and building guides | articles, posts | Community practice: one subject, emotion, contrast, text limits; build polish tips |
| Apple HIG (app icons, Game Center), Google Play icon specs, Microsoft app icon design, Steam store asset rules | public guidance | Small-size icon craft, badge sets, no promo text |
| Blender manual and release notes (4.0-5.2 API changes, via search excerpts; the 5.2 export calls were run here) | CC-BY-SA | `blender_prop.py`, `references/blender.md` |
| [ahujasid/blender-mcp](https://github.com/ahujasid/blender-mcp) | GPL-3.0 (MIT up to 2.3.4) | Described only; not used or copied |
| SceneCraft (arXiv 2403.01248), LL3M (2508.08228), BlenderGym (2504.01786), GPTEval3D (2401.04092) | papers | Render-critique-revise loop; why a separate reviewer and measured checks beat self-grading |

## Sources for device testing, per-device layouts and console controls (2.4.0)

Read 2026-12-08; paraphrased, no code or text copied.

| Source | License | Used for |
|---|---|---|
| Roblox Creator Hub: Device Simulator, Controller Emulator, gamepad input, console guidelines, adaptive design, GuiService, UserInputService, HapticService | CC-BY-4.0 (docs source) | Tool locations, `ViewportDisplaySize`, `PreferredInput`, selection APIs, glyph APIs, TV-safe and chat guidance, HapticEffect |
| Studio MCP `rbx-device-simulator-lua` skill (Roblox, read in Studio) | Roblox | `StudioDeviceSimulatorService` calls and their limits, used by `DeviceSweep.luau` |
| Microsoft Xbox Accessibility Guideline 101 (text display) | public guidance | 26 px minimum text at 1080p on console |
| DevForum posts on default gamepad controls | posts | Community report that Select toggles UI selection (marked unverified) |

## Excluded

[coniieq/luau-guardrail](https://github.com/coniieq/luau-guardrail) was listed as a source but is not used or
recommended. It holds no checker code or standards text, only a page with obfuscated blobs and "Download" links
to an external site, and a workflow that makes random filler commits, which matches the pattern of malware lure
repositories. Its links were not opened.
