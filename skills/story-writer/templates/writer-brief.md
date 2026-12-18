# Briefing a writer

Each part of a chapter (one scene, or two short scenes) goes to a fresh writer subagent. Write the brief new each time, for this part, in plain words. There is no form to fill in. Everything the writer reads, apart from the scene plans, stays under about 2,500 words. In solo mode the manager follows this file itself, starting each part by rereading only what a writer would get.

- Why fresh writers: one writer for a whole chapter copies its own recent wording, so the chapter gets staler as it goes. Measured across fourteen stories.
- Why a new brief each time: the same brief produces the same chapter.

## What the writer needs to know

- The story so far, the live rules with their reasons, and the scene plans for this part. The events, the choices, the rolled outcomes and where people end up are fixed. The wording, the small moments and the rhythm belong to the writer, who may drop any planned line that does not flow.
- Where the text before this part ends, so the voice carries on without reusing its phrases.
- Who these people are and how they talk, from `cast.md`, and what they can really do, at full strength.
- Sizes, places and equipment that matter in this part, and what each person knows. Mark facts the POV character does not know, so they shape events but never his lines or thoughts.
- The story's writing style, point of view, violence level and the length of this part.
- What matters most here, and how it ends.
- The random tool: the `rng.ps1` path, the decisions log path, and the key prefix for this part (`chN-sK-`). It is for small decisions with real uncertainty that come up while writing (`references/randomness.md`, "When to roll" and "How to set the options", put in short). A recorded result is used, never rolled again.

Leave out the ledger, the feedback log, `prose.md`, the phrase lists and old chapters. Naming a fault makes it more likely to show up.

**Pass facts, not reasons, and only the facts this part uses.** A writer treats everything in its brief as something to show. So for each world fact, ask whether this part needs it, and leave out the rest. Give a fact as what it is, not why it was made that way. Give the reason only when a character in this part knows it and might think or say it, and then say who. Tell the writer that a fact in the brief is there to keep the scene right, not to be mentioned, and that it comes up only when the POV character would notice it.
- Why: details from the notes, and the reasons behind them, were narrated to a listener who had no use for them.

## How to write it: in beats, checked as you go

Put this in the brief in your own words:

1. Start a scene tracker (`templates/scene-tracker.md`) at `drafting/chapter-N/scene-K-tracker.md` from the end state of the last scene: where everyone is, what each holds, injuries and what they stop a person doing, light, doors and moved objects, what each person knows and wants right now.
2. Write the next beat. Size it by how much is going on. When people fight or several things move at once, a beat is a few sentences. In quiet talk or description, a beat can be several paragraphs.
3. Reread the beat against the tracker and the text before it: positions and movement, hands and injuries, light, objects, who knows what, and whether each person acts and talks like themselves. Fix the beat before going on.
4. Update the tracker. Reread the last paragraph or two, then write the next beat so the prose flows across the seam.

The beats never show in the finished text. **The tracker's own words stay in the tracker.** Compass points, labels, numbers and grid terms are for keeping track. The prose places people by what a listener can picture.
- Why: in a test, beat checks cut continuity errors from five to two and made the scene flow better, but the tracker's compass points and aisle labels leaked into the prose and made the action harder to follow by ear.

At speed quality, check at natural breaks in the scene instead of after every beat.

## What to ask of the prose

Put these in your own words, and only the ones this part needs.

- People talk the way people in that place and mood really talk. Each line is one somebody would say aloud without thinking about it.
- The narrator sounds like the person he is, telling it as it happens.
- Say the plain thing. A small action is told once and left alone.
- People react quickly. The listener can work out the rest.
- Things are things. They do not want, decide or refuse.
- Everyone uses what they have. Strong people are strong, and sharp people notice.
- It is heard, not read: one idea to a sentence, a clear speaker, common words, numbers spelled out, commas and periods in place of other marks.
- When someone is hurt, the listener knows what happened, at the story's violence level.
- The notes are direction. The story never says them. Who people are and how they feel shows in what they do and say, never in a label.
- A detail comes up when the POV character would notice it, and gets the attention they would give it. Nothing is described only because it was in the brief, and nothing is explained that nobody present would think about.

## When the writer is done

The writer reads the part aloud in their head from start to finish and fixes whatever nobody would say. Then it runs `scripts/run-checks.ps1 -Quick` on it, fixes the format hits, and reports: the word count, what it changed from the plan and why, the roll keys it used, and what it was unsure about.
