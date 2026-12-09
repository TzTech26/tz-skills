# Version checklist format

Copy into `game-plan/vN.md`. Every line must be testable by someone who did not build it. Check a box only after
the test ran and its result is written next to it.

```markdown
# v1: <one-sentence goal>

Status: planning | building | verifying | done
Approved by user: <date>

## Features
- [ ] Player can <core action>; test: <exact steps, expected result>
- [ ] <currency> earned from <source> at about <rate>; test: <steps>
- [ ] Upgrade <name> costs <price>, gives <effect>; test: <steps>
- [ ] Data kept after leaving and rejoining; test: earn, leave, rejoin, compare

## Architecture
- Modules: <name - one line each>
- Remotes: <name, direction, args, validation, rate limit>
- Saved data: <shape, version field>

## World
- [ ] Build sheet written (root, anchor, dimensions, palette, budget)
- [ ] OverlapCheck: overlaps=0 coplanar=0 (paste result line)
- [ ] Screenshots reviewed after the last change: <list of files or captures>
- [ ] Part count within budget: <number>

## Gates (every version)
- [ ] Console: no errors or warnings from game scripts
- [ ] Playtest end to end (join, core action, earn, spend, upgrade, rejoin): PASS
- [ ] DeviceSweep clean on smallest phone, newest phone, tablet, console, desktop; each screenshot reviewed
- [ ] Gamepad-only run through every menu (Controller Emulator or a real pad); B always backs out
- [ ] Security review: every item in review.md checked, no open findings
- [ ] No deprecated APIs

## Not in this version
- <feature> (v2)

## Fixes
- [ ] <finding> -> <fix> (found in: verify | playtest | security)
```
