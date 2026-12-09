---
name: roblox-build-loop
description: "Build a whole Roblox game in versions with a repeatable loop: plan and scope (v1, v2, v3), architecture, build systems, build the world, verify (overlap check, screenshots, console), playtest, security review, fix, and repeat until that version's checklist passes. Includes a version checklist format, when to stop and ask the user, how a manager agent hands work to subagents, and a stop rule: no version is done until its playtest and security review pass. Uses the roblox-game skill for Roblox knowledge and Roblox Studio MCP tools. Use when asked to make, build or finish a Roblox game or a version of one, or to run the next build iteration."
---

# Roblox build loop

This skill is the process. The knowledge is in the `roblox-game` skill (same plugin): load it and read its
`references/` files as each phase below names them. Geometry rules come from `3d-building`. If those skills are
missing, the checks in `references/review.md` still let you run the loop, with less depth.

Everything for one game lives in a folder `game-plan/` in the project (or beside the place file):

| File | Holds |
|---|---|
| `game-plan/DESIGN.md` | One-page design (format in `roblox-game` `references/game-design.md`) |
| `game-plan/v1.md`, `v2.md`... | One checklist per version (format in `references/checklist.md`) |
| `game-plan/LOG.md` | One line per loop: date, phase, what changed, what failed, screenshots taken |

## The loop

```
plan -> architecture -> systems -> world -> verify -> playtest -> security review -> fix -+
  ^                                                                                       |
  +--------------------- until every box in vN.md is checked ------------------------------+
```

### 1. Plan and scope

- Write `DESIGN.md`. Split features into v1 (the smallest game that is fun: one core action, one currency, one
  upgrade path, 3-5 screens), v2 and v3. Anything not in v1 goes in a later version, in writing.
- Write `v1.md` from `references/checklist.md`: every feature as a testable line, plus the fixed gates
  (verify, playtest, security, devices).
- **Ask the user** to approve DESIGN.md and v1.md before building. This is the one big question; bundle every
  open choice into it.

### 2. Architecture

From `roblox-game` `references/architecture.md`: folder layout, one entry Script per side, module list with
init/start, remote list (name, direction, arguments, validation, rate limit), saved data shape with a version
field. Write them into `v1.md` under Architecture. Data and purchases follow `references/data.md`.

### 3. Build systems

One system at a time (data, economy, core action, UI, ...). For each: write the module (`luau.md` rules), wire
its remotes with validation (`security.md`), add a temporary test script printing `PASS`/`FAIL` markers, run
it, read `get_console_output`, remove the test script. Check the system off only when its test passed.

### 4. Build the world

`roblox-game` `references/building.md` and `scripts/BuildKit.luau`: build sheet first, then skeleton, detail,
dressing, one bounded phase per call, root re-found by name each call.

### 5. Verify

All of these, every loop:

- `scripts/OverlapCheck.luau` reports `overlaps=0 coplanar=0` (run its self-test once per session first).
- `screen_capture` from at least four angles (entrance at eye level, high three-quarter, opposite side,
  close-up of the busiest area). Look at each picture and write one line per picture in LOG.md: what is right,
  what is wrong.
- `get_console_output` has no errors or warnings from your scripts.
- No deprecated APIs (`roblox-game` `references/deprecated.md`).

### 6. Playtest

Start a playtest (ask the user first the first time), run the version's playtest script from `v1.md`: join,
do the core action, earn, spend, upgrade, leave and rejoin (data kept). Then the device loop from `roblox-game`
`references/devices.md`: `DeviceSweep.luau` plus a screenshot on each device, and a gamepad-only run.
Drive it with `character_navigation` and input tools; read console markers; capture screens at each step. Stop
the playtest and confirm it stopped. The playtest subagent (beta) may help but can pass broken things; it never
counts alone.

### 7. Security review

`references/review.md` checklist (it condenses `roblox-game` `security.md` and `data.md`): every remote, every
client-triggerable path, saving, purchases. A reviewer subagent that did not write the code does this best
(see Handoff). Every finding becomes a line in `vN.md` under Fixes.

### 8. Fix

Fix in order: security and data loss, crashes and errors, broken checklist items, visuals. Smallest change that
explains the failure; one hypothesis per fix. Then go back to 5. When a fix teaches a general rule, add it to the
matching `roblox-game` reference (or `3d-building`) under "Lessons".

## Stop rule

A version is done only when **every** line of `vN.md` is checked, including: the playtest ran end to end with
no failures, the security review has no open findings, the overlap checker reports zero, and the screenshots
were reviewed after the last change. Counts, a passing checker, or "should work" are not done. Then tell the
user, show the screenshots, and ask before starting the next version or publishing.

## When to ask the user

Ask (one message, all questions together, with a recommended answer for each):

- approving DESIGN.md and each version's checklist;
- anything that spends money or Robux, publishes, saves over a place, changes game settings (API access,
  streaming, lighting style), or turns on beta features;
- inserting assets made by someone else; adding packages or plugins;
- pressing Play the first time, or sending input while the user may be using Studio;
- a design choice the checklist does not settle, or a fix that would break another checked item;
- the same failure after two fix attempts.

Do not ask about things the references already decide (API choices, validation, layout conventions).

## Handoff to subagents (manager mode)

The manager (you) owns `game-plan/`, the order of work, Studio access and the final verdict. Subagents get one
bounded task each.

- **Brief:** goal in one sentence; the files and instance paths it may touch; the `roblox-game` references to
  read; the exact acceptance test (which markers must print, which checker result); what not to touch.
- **Studio is single-writer.** Only one agent changes the place at a time. Parallel subagents may write code
  files, research, or review, but Studio edits run one after another.
- **Good splits:** one subagent per system's code (not its Studio wiring); one for the world build; one
  reviewer for security that did not write the code; one for screenshot review with fresh eyes.
- **Return format:** what changed (paths), test output, open problems. The manager re-runs the acceptance test
  itself before checking the box; a subagent's "done" is a claim, not proof.
- **Builds of several similar things** (five weapon variants) go to one agent in sequence for consistency, not
  to five agents.
