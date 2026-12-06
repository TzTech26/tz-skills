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

## Excluded

[coniieq/luau-guardrail](https://github.com/coniieq/luau-guardrail) was listed as a source but is not used or
recommended. It holds no checker code or standards text, only a page with obfuscated blobs and "Download" links
to an external site, and a workflow that makes random filler commits, which matches the pattern of malware lure
repositories. Its links were not opened.
