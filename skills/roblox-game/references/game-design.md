# Game design

Sources: create.roblox.com production/game-design pages (core loops, onboarding, onboarding techniques, UI/UX
design, balancing virtual economies, prototyping), analytics pages, and ideas from the MIT-licensed skills
listed at the end.

## Core loop

Describe the game as three loops, one sentence each:

| Loop | Time | Question |
|---|---|---|
| Action | seconds | What does the player do over and over, and does it feel good with no rewards attached? |
| Session | 10-30 min | What does a session build toward? Every session should reach a milestone. |
| Long term | days | Why come back tomorrow (collections, upgrades, rebirth, friends, events)? |

Without progression the action loop goes stale; without a good action loop no progression saves it. Prototype
the action loop first, alone.

## Who plays

Most of a game's engaged players are "locals" who play a few games deeply; "tourists" sample many. Design the
first minutes for tourists and the long term for locals. Assume phone first: small screen, touch, short
sessions, weak devices.

## First five minutes (onboarding)

- Get to the fun within the first minute; teach only what is needed to start.
- Teach by doing: visual guides (arrows, glowing paths, in-world signs), contextual tips the first time a
  feature appears, and hints that appear only if a player is stuck longer than most playtesters were.
- Feedback on every action: sound, flash, numbers, particles. Each action gets a small "feedback budget";
  readable beats noisy.
- Reveal systems in waves (core action, then first upgrade, then shop and social), not all at once.
- No popups that interrupt the first minutes; no shop prompt before the player has had fun.
- Starter currency or items so new players can use the systems right away.
- Write the first five minutes as a numbered funnel; the same steps become analytics funnel events.

## Progression and difficulty

- One clear next goal on screen at all times.
- Sawtooth difficulty: ramp up, then a breather after each milestone.
- Offer help after repeated failure (3+ fails on the same spot).
- Time-limited cosmetics are fine; time-limited power feels unfair.

## Economy

- List every **source** (how currency enters) and **sink** (how it leaves) in a table with rough rates per
  minute. Add sinks before adding big sources.
- Use expected values: if a fish is 70% worth 10, 20% worth 20, 10% worth 30, a catch is worth 15 on average.
  Price upgrades against minutes of play.
- Paid boosts should save time, not be required. Anything random and paid follows the rules in `data.md`.
- One currency in v1. Trading invites duplication bugs and policy work; leave it for later.

## UI and UX

- Prioritize: the most important information is biggest and closest to the action; buttons appear when they
  are useful. Steer attention with color, size and motion, sparingly.
- Write a short style guide (palette, fonts, button styles, icon set) and follow it on every screen.
- Follow conventions: X closes, grey means disabled, a lock means locked.
- Draw each flow (buy, equip, upgrade) as a flow chart and cut steps.
- Technical UI rules are in `ui.md`.

## Scope a v1

One currency, one core action, one upgrade path, 3-5 screens, no trading, no paid random items, phone and PC
supported. Write what v1 leaves out; that list protects the schedule.

## One-page design doc

```
Pitch (one sentence) and who it is for
Loops: action / session / long term (one sentence each)
First 5 minutes: numbered funnel steps
Economy: sources and sinks table, prices in minutes of play
Shop: items, which are passes or products, anything random (policy branch)
Screens: list, with the device they are designed for first
Not in v1: list
Success measures: funnel completion, D1, session length
```

## Playtesting

1. Device Simulator pass (entry-level phone, tablet, console) and a gamepad-only run.
2. Five to ten new players, unguided. Watch where they stall; do not explain. Note the time each funnel step took.
3. Publish privately and log the onboarding funnel on the server with
   `AnalyticsService:LogOnboardingFunnelStepEvent` (shops and repeat flows: `LogFunnelStepEvent`; economy:
   `LogEconomyEvent`). Events record only from the server in published games, never in Studio.
4. Logging step N marks all earlier steps complete, which hides drop-off; log every step.
5. Read the funnel and D1 after 24-48 hours (charts lag about a day). Change one thing per build.
6. Experiments run 14-60 days; do not call a winner early.

Recommendations favor games where players who arrive from Home keep playing past the first minutes and come back
on later days; misleading thumbnails or titles are penalized. Every game needs the content maturity
questionnaire filled in; its answers decide which age groups can play.

## Tools and other skills

- In Studio: Device Simulator, Controller Emulator, Style Editor (beta), UI Labs (storybook plugin, GPL-3.0),
  Experiments and Configs for A/B tests, AnalyticsService funnels.
- Paper prototypes for UI flows (fast, nothing reusable); Studio prototypes for the action loop.
- Separate agent skills worth installing for deeper design work (all MIT): AshExplained/roblox-skills
  (Roblox UX, economy balancing, mobile playtest, retention), rondorkerin/gamestack (game feel, onboarding,
  balancing, design process; each with a checklist), Donchitos/Claude-Code-Game-Studios (large studio workflow:
  UX specs and reviews, balance checks, playtest reports; engine-neutral, heavy).
