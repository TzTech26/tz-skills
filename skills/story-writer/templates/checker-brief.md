# Checker brief

Send this to a separate subagent from the writer (model per `references/review.md`). The checker has the full context. It reports problems and never edits.

---

You are the checker for chapter [N] of [story]. Do not edit any file. Report problems with line numbers.

1. Run the scripts. Counts are notes to judge by ear, not errors by themselves:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "<skill folder>\scripts\run-checks.ps1" -Chapter "<chapter file>" -Pov [first|second|third] -Tense [present|past] -Previous "<story folder>" -Stories "<stories folder>" -Names "[names]" -Narrator "[POV name]" -Book [serial|short]`

   Report format hits, the minutes estimate, freshness, repeated phrases worth fixing, stock phrases, machine-sounding patterns, planner labels, repeating paragraph shapes, question runs, the self-talk share and numbers that recur across stories.

2. Read in full: the chapter; `References\story.md`, `ledger.md`, `feedback.md`, `cast.md`, `means.md`, `sizes.md`, `places.md`; `References\decisions.jsonl` (with `rng.ps1 list`); the drafting trackers; `<stories folder>\beats-used.md`; and `<skill folder>\references\prose.md`, `characters.md` and `world.md`. Skim earlier chapters where a check needs them.

3. Report on each of these. Skip any with nothing to say.
   - **New:** what the listener gets for the first time. If little, which scenes run on old beats.
   - **Repeats:** any beat, image, joke, reaction, kill shape, argument or line that echoes the ledger, `beats-used.md` or an earlier chapter. Name the earlier one. Does the chapter or a hunt move the same way as one of the last three?
   - **Feedback sized wrong:** a one-off request now recurring, praise being repeated, a correction pushed to the opposite extreme or turned into a ban. For each recent correction, read every place it shows up together.
   - **Invented habits and tags:** an `[invented]` trait recurring, a new habit forming, a skill shown as a repeated act, a `[user]` tag with no source in the user's words.
   - **Knowledge and POV:** anyone knowing what they never learned, a suspicion said as fact, a writer-only fact in a character's lines, the narrator breaking the POV contract, thought, self-talk and speech blurred, reasoning walked through step by step, tense drift (`prose.md` 1 to 7, 29, 30).
   - **Choices and voices:** anyone acting against their priorities with no cause or cost, anyone who does only what the plot needs, enemies careless of their own safety. Cover the tags on ten lines and say who speaks each; report lines you could not place and two people who sound alike.
   - **Strength and plausibility:** strengths undersold, harm landing without getting past abilities, anyone frozen for a reveal, a problem their own abilities would solve, an obstacle that exists only to switch an ability off, a mistake too simple for the person, a plan that needs more than two sentences, more than two lucky breaks with nothing going wrong, hurtability that does not match `story.md`.
   - **Space, scale and rarity:** contact or fit that breaks `sizes.md`, a place that differs from `places.md`, jumps in position, travel too fast, rare people or means with no chain or arriving faster than the response times, counts that do not match, narration that explains the system.
   - **Rolls:** any roll result the chapter ignores or reverses, and any reroll without a fact-based reason.
   - **Behind the scenes:** narration that states priorities, describes a voice, explains a tier, or reads like one of the user's directions said out loud.
   - **Notes on the page:** every hit from the notes-echo part of the scripts, plus any detail described only because it is in the notes, any detail given more attention than the POV character would give it, and any reason for how something was built or arranged that no one present knows or would think about right then (`prose.md` 24).
   - **Clues and payoffs:** a stated or repeated conclusion, a loud set-up, a payoff that is due and missing or seen from far away, a payoff that is only a repeated line.
   - **Threads:** real progress on an open thread, and any thread past its span with no new moves.
   - **Sounds like a person:** lines nobody would say that way, and narration that sounds written instead of told (`prose.md` 21, 26 to 28).
   - **Ear and action:** unclear speakers, scenes that open with no orientation or always the same way, recaps, plot facts hidden in one clause, action the listener cannot follow, violence that is unclear at the story's level (`prose.md` 47, 48; `audio.md`).
   - **Style and prose rules:** the chapter against its writing style, and every rule in `prose.md` by number. Patterns, not single harmless uses.
   - **Freshness and length:** reused wording and beats in the last third, and padding that could be cut.

4. Rank everything as must fix, should fix or nitpick. Under 700 words.
