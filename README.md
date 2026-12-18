# tz-skills

Public skill share. Every folder in `skills/` is a skill, available two ways:

| Where | How you get it | Updates |
|---|---|---|
| Claude Code CLI and the desktop app's Code tab (local sessions) | Plugin `tz` from this marketplace: `/tz:<skill>` | Automatic (see below) |
| claude.ai, Claude Code on the web, desktop app, Cowork | Upload the zip from the [latest release](../../releases/tag/latest) to your account: `/anthropic-skills:<skill>` | Re-upload the new zip |

Claude Code on the web does not install plugins, so there it is account skills.

## The skills

| Skill | Command | What it does |
|---|---|---|
| `site-design` | `/tz:site-design` | Designs and builds a small-business website, from an existing site or from nothing. Self-contained: research, plan, build, test, report. |
| `tzsites-integration` | `/tz:tzsites-integration` | Puts a site into the TZ Sites format in TzTech26/Redesgin: fields, content snapshot, live editor markers, SEO template, Cloudflare preview. Integration only; it calls `site-design` for the design. |
| `3d-building` | `/tz:3d-building` | Engine-neutral rules for building 3D scenes from code without seeing them: position math, no overlaps or z-fighting, structure, looks, and a build-measure-screenshot-fix loop. Engine notes for Roblox, Three.js, Godot, Blender; detailed meshes from headless Blender; a scored review rubric. |
| `roblox-game` | `/tz:roblox-game` | Roblox game making: Luau, architecture, security, DataStores and purchases, performance, UI for PC/mobile/console (per-device layouts, gamepad controls, a Device Simulator sweep across phone, tablet, console and desktop), game design, all Roblox building, a Luau overlap and z-fighting checker, and Roblox Studio MCP (including connecting it to Claude Code). |
| `roblox-build-loop` | `/tz:roblox-build-loop` | Builds a Roblox game in versions: plan, architecture, systems, world, verify, playtest, security review, fix, repeat until the version checklist passes. Uses `roblox-game`. |
| `ui-design` | `/tz:ui-design` | Makes any UI (web, app, game, Roblox) look designed, not generated: plans tokens from the brief, catches the 18 "AI slop" tells, and covers game icons, thumbnails, badges and the game description, and ships a web code scanner, a Roblox GUI scanner, a thumbnail posing script and compositor, an icon contact sheet and a screenshot checklist. Used by `site-design` and `roblox-game`. |
| `story-writer` | `/tz:story-writer` | Writes, drafts and continues long serials or short books for text-to-speech listening, in any world, genre or point of view. Type `/tz:story-writer` alone for the menu. Commands: write (a whole story, start to finish), draft, continue, character, powers, resource, research, review, feedback. Settings: mode (autonomous, semi, guided), quality (speed, basic, quality: from one Haiku cold reader to Haiku and Sonnet cold readers, a full checker, a humanizing pass and fix-and-review rounds) and team (manager with subagents, or solo). Writes scenes in beats checked against a scene tracker. Every reader finding is verified before anything changes. Reads feedback at its real size instead of pushing it to the extreme. Covers threads, natural talk, characters who use what they have, voices and priorities, what each character knows, space and scale, rarity of people and gear, writing for the ear, five writing styles and point-of-view rules. Ships a random decision engine that keeps its results (number, pick, weighted, chance), a one-command chapter check, a humanize check, a check for notes leaking onto the page, a POV and pattern checker, a stock-phrase list and a number counter (PowerShell). |
| `prompt-improver` | `/tz:prompt-improver` | Improves a prompt before it goes to Claude. Finds the lines Claude would over-read (one-off requests turned into habits, complaints turned into bans, praise turned into a formula, examples copied, heavy emphasis) and the lines it would guess at (no scope, no frequency, two meanings, garbled words). Asks numbered questions, walks through each fix with the reason, and returns the prompt in its original format. |

`site-design` needs Node 18+ and Playwright (Chromium and WebKit) and nothing else: no other skill or plugin. Its
folder holds the skill, short reference files it reads per phase (`reference/`), ready components
(`patterns/`) and two check scripts (`checks/`, each with `--self-test`).

The three game skills are layered (`roblox-build-loop` uses `roblox-game`, which uses `3d-building`) but each
works alone. `roblox-game` and `roblox-build-loop` need Roblox Studio with its built-in MCP server turned on
(Assistant > Manage MCP Servers); `roblox-game` can add the server to Claude Code for you. Their sources and
licenses are in `SOURCES.md`.

`tzsites-integration` needs a checkout of TzTech26/Redesgin (its scripts and templates), `gh`, and for previews a
Cloudflare account whose `workers.dev` subdomain is `tzsites`.

## Add or change a skill

- Every skill lives only here: edit `skills/<name>/SKILL.md` (frontmatter `name` and `description`), raise
  `version` in `.claude-plugin/plugin.json`, and push to `main`. `CLAUDE.md` has the full steps.
  TzTech26/Redesgin keeps no copy; `tzsites-integration` uses that repo's scripts and templates (`scripts/`,
  `templates/`) by their paths.

Each push rebuilds the zips on the `latest` release.

## Install in Claude Code (once per machine)

```bash
claude plugin marketplace add TzTech26/tz-skills
claude plugin install tz@tz-skills
```

The desktop app shares these settings and plugins with the CLI (local sessions, not WSL). Its **+ → Add plugins**
menu lists the plugin once the marketplace is added.

Then turn on auto-update: `/plugin` → **Marketplaces** → `tz-skills` → **Enable auto-update**. Claude Code
checks for new commits a few minutes into a session; the new version loads in the next session or after
`/reload-plugins`.

## Share

The repo is public. Anyone can install it the same way, with no access to grant.
