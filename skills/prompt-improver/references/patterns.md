# Patterns: where Claude over-reads or guesses

Each pattern has three parts:

- **Look for:** what it looks like in a prompt.
- **Claude tends to:** what the model does with it.
- **Fix:** how to restate it. Fix wording is given as a frame with brackets, not as a finished sentence, so you fit it to the author's own words.

The patterns describe a risk, not a mistake. A line that matches a pattern but is already clear in context needs no change.

## Contents

- A. Over-reading: the prompt gets applied bigger than meant (1 to 12)
- B. Guessing: the prompt leaves out something the model needs (13 to 24)
- C. Structure: how the prompt is put together (25 to 29)

---

## A. Over-reading

### 1. One-off request read as a standing rule

- **Look for:** "I'd like them to", "can you add", "do X here", "make it do X" with no frequency.
- **Claude tends to:** do it every time from then on, because it is the newest and most specific instruction in context.
- **Fix:** state the frequency. "[Do X] once [here / in this part]. Not a running habit." If the author may mean ongoing, ask.

### 2. Complaint read as a ban

- **Look for:** "too much X", "I don't like X", "less X", "stop doing X so often".
- **Claude tends to:** remove X completely, or swing to the opposite extreme.
- **Fix:** state the amount and the purpose. "[Less X], not none. Goal: [what the author wants room for]."

### 3. Dislike of one instance read as a ban on the whole kind

- **Look for:** a complaint about one specific scene, answer, design or line.
- **Claude tends to:** avoid everything that shares a feature with it, including the parts that were fine.
- **Fix:** name the exact part that failed and say the rest of the kind is still allowed. "[This one] did not work because [reason]. [The kind of thing] is still fine."

### 4. Praise read as a formula

- **Look for:** "perfect", "I loved X", "more like this", "that was great".
- **Claude tends to:** reuse the praised thing as a template, so later output repeats its shape, beats or wording.
- **Fix:** say why it worked and that it should not be copied. "[X] worked because [quality]. Aim for that quality with something new. Do not repeat [X]."

### 5. Example read as a requirement

- **Look for:** "for example", "like", "such as", a sample output, or a story told to explain a problem.
- **Claude tends to:** copy the example into the output, treat its details as rules, or treat its opposite as an order.
- **Fix:** label it as an illustration, or replace it with the rule it stands for. "[Example] is only an illustration of [the real problem]. Do not use it in the output." If the example is not needed, cut it and state the rule.

### 6. A correction spread to everything

- **Look for:** a correction with no stated target, written after talking about one item.
- **Claude tends to:** apply it to every similar item, file, character or task.
- **Fix:** name the target. "[This correction] applies to [the one thing]. Other [things] stay as they are."

### 7. Emphasis overload

- **Look for:** capitals, "MUST", "CRITICAL", "IMPORTANT", "NEVER EVER", bold everywhere, the same rule said twice.
- **Claude tends to:** over-apply that rule and let it push out the rules near it. Current models follow a plain line; extra force mostly causes over-application.
- **Fix:** say it once, plainly, with the reason. Keep strong wording for the one or two rules that truly cannot bend. If a rule must never break, it belongs in a tool setting or a check, not only in the prompt.

### 8. Absolute words with no exception

- **Look for:** "always", "never", "every", "all", "only" where the author means "usually".
- **Claude tends to:** take it literally, including in the cases where the author would want an exception.
- **Fix:** use the real strength ("usually", "by default", "unless [case]"), or keep the absolute and name the exception.

### 9. A rule with no reason

- **Look for:** a bare rule ("X allowed", "no Y", "keep it short").
- **Claude tends to:** apply the words, not the purpose, so it over-applies in some places and misses the point in others.
- **Fix:** add the purpose in one short clause. "[Rule], because [purpose]."

### 10. Naming what not to do

- **Look for:** lists of banned words, phrases or moves; "don't say [phrase]".
- **Claude tends to:** produce the named thing more often, because naming it puts it in context.
- **Fix:** say what to do instead. Keep ban lists for a checker or reviewer, not for the writer.

### 11. Implied preferences

- **Look for:** "like I usually do", "the way I like it", "you know my style", or a trait mentioned once.
- **Claude tends to:** invent a preference or habit and then keep it.
- **Fix:** state the preference, or point to where it is written down. If it is unknown, ask the author.

### 12. "If in doubt, do X"

- **Look for:** "when unsure, use [tool / action]", "err on the side of [X]".
- **Claude tends to:** do X almost every time.
- **Fix:** describe when X fits. "[Do X] when [condition]."

---

## B. Guessing

### 13. No scope

- **Look for:** an instruction that does not say whether it covers this item, this file, this project or everything.
- **Claude tends to:** pick one. Newer models often apply it only to exactly what it names.
- **Fix:** state the scope. "[Instruction] applies to [this item only / every section / all future replies]."

### 14. No frequency

- **Look for:** a request with no "once", "sometimes" or "always".
- **Claude tends to:** treat it as always (see 1) or forget it after one use.
- **Fix:** state it: once, up to twice, sometimes, every time.

### 15. Two possible meanings

- **Look for:** a line you can read two ways that would lead to different results.
- **Claude tends to:** pick one without saying so.
- **Fix:** ask the author which they mean. Then write the line so only that meaning fits.

### 16. Garbled words

- **Look for:** a word that does not fit the sentence, a homophone, a near-miss name, a merged or split word. Common in dictated prompts.
- **Claude tends to:** guess silently, or build on the wrong word.
- **Fix:** ask, and give your best reading: "Line [N] says [word]. Did you mean [reading]?"

### 17. Vague quality words

- **Look for:** "better", "cleaner", "more natural", "a bit", "polish", "make it pop", "improve".
- **Claude tends to:** make broad changes of its own choosing.
- **Fix:** name the quality and the limit. "[Change what], in [which way], and leave [what] alone."

### 18. No finish line

- **Look for:** a task with no "done when", no length, no format, no deliverable.
- **Claude tends to:** stop early, run long, or pick its own format.
- **Fix:** add one line: "Done when [result]. Output: [format, length, where]."

### 19. Missing context

- **Look for:** no word on who the output is for, what it is used for, or why the task matters.
- **Claude tends to:** aim at a generic reader and miss the real need.
- **Fix:** one or two sentences of purpose and audience.

### 20. References the reader cannot see

- **Look for:** "like before", "the other chat", "as we discussed", "the usual", private nicknames, files that are not attached.
- **Claude tends to:** invent what it refers to.
- **Fix:** paste or state the thing, or give its exact name or path.

### 21. Contradictions

- **Look for:** two lines that ask for things that cannot both happen, often far apart in the prompt.
- **Claude tends to:** follow whichever is nearer the end or louder, and drop the other without saying so.
- **Fix:** ask which wins, then remove or qualify the loser.

### 22. No priority between goals

- **Look for:** several goals that will clash (short and complete, fast and careful, faithful and readable) with no order.
- **Claude tends to:** pick its own trade-off.
- **Fix:** rank them. "If [A] and [B] clash, [A] wins."

### 23. Only negatives

- **Look for:** "don't do X" with nothing about what to do.
- **Claude tends to:** avoid X and fill the gap with something just as unwanted.
- **Fix:** add the positive target. "Instead of [X], [do Y]."

### 24. Instructions mixed with material

- **Look for:** pasted text, logs, emails or code in the middle of instructions, with no boundary.
- **Claude tends to:** treat lines inside the material as instructions, or lose track of where the material ends.
- **Fix:** put the material in clear tags or a code block, before the task, and say what it is.

---

## C. Structure

### 25. Long rule lists

- **Look for:** dozens of rules at equal weight.
- **Claude tends to:** follow each one less well, and the output starts to read like box-checking.
- **Fix:** suggest keeping the 5 to 7 rules that matter most for this task and moving the rest to a reference or a checker. Ask before cutting any rule the author wrote.

### 26. Several ideas in one line

- **Look for:** a long sentence holding two or three instructions joined by "and" or commas.
- **Claude tends to:** follow the first and lose the rest.
- **Fix:** one instruction per line, in the author's own format.

### 27. Buried key instruction

- **Look for:** the most important instruction in the middle of a paragraph or at the end of a long block.
- **Claude tends to:** give it the same weight as the lines around it.
- **Fix:** suggest moving it to the top or its own line. This is a reorder, so ask first.

### 28. Different names for the same thing

- **Look for:** one thing called by two or three names across the prompt.
- **Claude tends to:** treat them as different things.
- **Fix:** pick the author's most common name and use it everywhere.

### 29. Asking for questions without a way to ask

- **Look for:** "ask me if unsure" in a prompt that runs without a person present (a subagent, a scheduled task).
- **Claude tends to:** stop and wait, or guess anyway.
- **Fix:** say what to do when no one can answer: "If unsure, pick [default], note it, and continue."
