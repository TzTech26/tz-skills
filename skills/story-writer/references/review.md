# Review: readers, checker, fixes

## What runs at each quality setting

| | speed | basic (default) | quality |
|---|---|---|---|
| Scripts | `run-checks.ps1 -Quick` (format and length) | `run-checks.ps1` (all) | `run-checks.ps1` (all) |
| Cold reader, Haiku | yes | no | yes |
| Cold reader, Sonnet | no | yes | yes |
| Checker with full notes | no | yes, Sonnet | yes, default model |
| Humanize pass | no | no | yes |
| Manager verifies every finding | yes | yes | yes |
| Then | Report the verified list | Report the verified list | Fix everything verified, then review again |

Format hits from the scripts (symbols, digits, markdown) are always fixed at once, at every setting. Everything else follows the table.

### Review without subagents

When no subagent can run, nothing can read the chapter cold, so get as close as possible:

1. Run the scripts as usual. They need no subagent.
2. Finish everything else first, then reread the chapter as a separate pass, in order, with the notes closed. Use the cold reader brief's questions, and answer from the text alone: if a fact is not on the page, treat it as unknown.
3. Then do the checker's pass with the notes open, using `templates/checker-brief.md`.
4. Verify and handle the findings as the quality setting says. At quality, the second round is another pass of steps 2 and 3.
5. In the report, say the review was done in the same conversation that wrote the chapter, so it may miss what a fresh reader would catch.

- Why two cold readers in quality: in a test with seven planted errors, Haiku and Sonnet each caught six, and each missed a different one. Together they caught all seven. Sonnet was also faster.

## Cold readers

A cold reader gets the chapter and nothing else: no story so far, no notes, no earlier chapters. It is a stand-in for a listener who hears this chapter fresh. Brief: `templates/cold-reader-brief.md`. Run each reader as a fresh subagent with its model set (`haiku` or `sonnet`).

What a cold reader is good at: contradictions inside the chapter, counts and times that do not add up, a dead or absent person acting, a narrator knowing what it cannot, confusing speakers and positions, where attention drifts, and lines that sound written or machine-made.

What it cannot see: anything set up in earlier chapters. It will flag some things as problems that earlier chapters explain. That is expected, and it is why the manager verifies.

## The checker

A separate subagent with full context: the chapter, the story's notes, the ledger and the earlier chapters (`templates/checker-brief.md`). It finds what a cold reader cannot: broken continuity across chapters, knowledge leaks, repeats of old beats, voices, priorities, rarity, scale and feedback applied too broadly. It reports and never edits.

## Verify every finding

**A finding is a claim, not a fact.** Readers misread, miss context and report taste as error. Before acting on or reporting any finding:

1. Open the line it points at and read the passage around it.
2. Check it against the story's notes and, for anything that might be set up earlier, the earlier chapters.
3. Give it one verdict:
   - **Real:** the text is wrong or unclear. Keep it.
   - **Explained earlier:** drop it. If a listener coming back after a week would need a reminder, keep a smaller finding about that.
   - **Taste:** a matter of style. Keep it only when two readers raised it, or it matches something the user has complained about.
   - **Wrong:** the reader misread. Drop it.
4. Size each real finding with "Making a change" below.

Never fix a finding by adding a line that answers the reader. Fix the cause.

## After review

**Speed and basic:** send the user the chapter and the verified list. Number each item, group them as must fix, should fix and taste, and give for each: where it is, what is wrong, and the size of the fix (swap, rework or rewrite). The user answers "fix all", "fix" with item numbers, or "leave". Fix exactly that.

In a multi-chapter run with nobody to answer, a later chapter must not build on an error. Fix any must-fix item that the next chapter depends on before writing it, and say so in the report.

**Quality:**
1. Fix every verified finding at the size it needs.
2. Review again with fresh subagents (never the same ones, since they remember the old text): both cold readers on the whole chapter, and the checker on what changed and what depends on it.
3. Repeat until a round finds nothing real, up to three rounds. Then report anything left.
4. When the cause is upstream, go upstream: replan and rewrite the scene, the chapter, or earlier chapters, up to the whole book. Quality mode spends the effort.

## The humanize pass (quality, or on request)

Run `scripts/humanize-check.ps1`, then a fresh Sonnet subagent with this brief: read the chapter aloud in your head and list every sentence that sounds machine-written, over-built or like nobody would say it, with the plain way a person would say it. Use `scripts/ai-tells.txt` as a guide to what to look for.

Rules for the fixes:
- Rewrite the sentence the plain way. Do not swap in a synonym for a flagged word.
- Keep each character's voice and the story's style.
- Fix patterns, not every instance. One contrast or one list of three that does real work stays.
- Do not flatten the prose. Varied sentence length and a strong image are human. Remove only what reads as formula.

## Making a change

This applies to every change, from the user or from review.

1. **Find the cause.** Ask why the problem is there, not only where it shows. If it comes from an earlier choice (a plan, a set-up, a fact), fix that choice. A line added to cover the problem is a band-aid.
2. **Read** the whole scene the change is in, and every later scene that uses what changes.
3. **List what depends on it:** set-ups before it, lines after it that answer it, positions, who knows what, callbacks, and recorded rolls.
4. **Choose the size from what it touches,** never from what is fastest:
   - **Swap:** the detail is tied to nothing else.
   - **Rework:** other lines lean on it. Change it and every line tied to it, so the passage reads as if it was always written that way.
   - **Rewrite from that point:** the change alters what happens next, why someone acts, or what the scene is for.
5. **Follow the effects forward** through the rest of the scene, the next one, and every later part that uses what changed.
- Why: changes were swapped in because that was quickest, and small patches covered problems without fixing their cause, so the rest of the scene still followed the old version and read as forced.

## The manager's own read

At basic and quality, read the final chapter yourself, in full and in order, before delivering it. Stop at every line nobody would really say, and say it the way a person would. A script cannot find these.
