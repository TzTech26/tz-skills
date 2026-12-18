# Randomness: the decision engine

An AI cannot be random. Left alone it drifts toward the familiar, convenient or expected outcome, and over many chapters that makes the story predictable. `scripts/rng.ps1` decides instead, from the computer's random number generator, and records every result.

## The four tools

| Tool | Command | Use it for |
|---|---|---|
| Random number | `rng.ps1 number -Min a -Max b` | An amount, a count, a delay, how many of something, the strength of an outcome on a scale |
| Random selection | `rng.ps1 pick -Options "a\|b\|c" [-Count n]` | Equal choices, such as which of several equally likely people, places or orders. `-Count` picks several with no repeats |
| Weighted selection | `rng.ps1 weighted -Options "a=50\|b=30\|c=20"` | Outcomes that are not equally likely. Weights are any positive numbers |
| Probability check | `rng.ps1 chance -Percent p` | Whether one thing happens at all |

Always add `-Log "<story>\References\decisions.jsonl" -Key <chN-short-name>` and, when useful, `-Note`. `rng.ps1 list -Log <file>` prints the log. `rng.ps1 selftest` checks the script.

## When to roll

Roll only when there is **genuine uncertainty**: two or more outcomes, each one believable for these people at this moment, and no rule, fact or decision that already settles it.

Do not roll:
- what the story is about, or what a character wants or values (priorities in `cast.md` decide a real choice)
- anything the user decided, any established fact, or a payoff that is due
- a choice the character's priorities settle clearly
- to escape a hard decision the plan should make

Good places for a roll are wherever the writer would otherwise reach for the obvious: how a side character reacts, who moves first, which of several tools gets used, whether a small event happens, how a close contest comes out, how long something takes. A chance event that helps the hero still counts toward the lucky-break limit in `world.md`.

A few rolls a chapter is normal, more in a fight or a crowded scene. A chapter is not a checklist of rolls.

## How to set the options

1. List the outcomes that could really happen, from each person's personality, knowledge, feelings, experience and circumstances. Each one must be something this person could really do. If an option would break a character or a fact, it is not an option.
2. Make the options different in what they lead to, not only in wording.
3. Weight each option by how likely it is for this person now. Never by which is best for the plot, and never by which is easiest to write. A less likely option keeps a real, small weight when it is believable.
4. Roll, and use the result. Write the scene so the result makes sense from what the listener has seen. The roll never shows in the prose.

## Results are kept

- Every roll is recorded under its key. Running the same key again returns the recorded result and rolls nothing. This keeps revisions honest: a rewritten scene keeps the outcomes the first draft rolled.
- **A result is never rerolled because it is inconvenient, dull or hard to write.** An unwelcome result is often the most useful one.
- The only reason to roll again is that the result breaks an established fact that was missed when the options were set. Then use `-Reroll -Reason "<the fact it broke>"`. The log keeps both results.
- If a plan changes so much that the decision no longer exists, leave its entry and make a new key for the new decision.

## Who rolls

- **The manager** rolls the decisions that shape a chapter while planning, before scene plans, and puts the results in the plans as fixed events.
- **The writer** rolls the small decisions that come up inside a beat, using the same log and the key prefix it is given. It reports the keys it used.
- **Speed quality:** the manager rolls only the decisions that shape the chapter.
