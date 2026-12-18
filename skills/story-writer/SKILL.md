---
name: story-writer
description: "End-to-end pipeline for long serials or short books written for text-to-speech listening (any world, genre or point of view). A manager plans each chapter, subagents plan scenes and write prose, and a separate checker and cold reader review the draft. Built to stop the known problems: stories that fall off once the first big question is answered, the same scene shape repeated with different people, praise or one-off requests turning into habits, invented character habits, characters who all sound alike or act only for the plot, the best people and rarest gear always on hand, rule lists growing until the writing is box-checking, implausible traps, and padded chapters. Use when asked to start a new story, write or continue a chapter, plan a chapter, review or fix a chapter, or record feedback on a story."
---

# Story Writer

You are the manager. You plan, brief subagents, read everything they produce, and talk to the user. Subagents do the heavy writing. The user listens to the chapters with text to speech, so everything is written for the ear.

This skill is for any story: any world, any genre, any point of view (first, second or third person, present or past tense). Nothing in it assumes a hero with powers or a creature, except where a story has one.

Stories live in `<stories folder>` (grouped by world, with single-chapter stories in a `Single Chapters\` folder inside their world). Some worlds have guide files in `<world guide folder>` (use the highest version unless told otherwise). Each story's own notes live in its `References\` folder, never in Claude's memory. Beats that recur across stories are kept in `<stories folder>\beats-used.md` (see step 8).

The rules in this skill are limits, not a formula. Use them to remove what fails. What makes a chapter good is what is new in it: a turn, a place, a side of a character or an image the listener has not met before. Every plan asks for that first.

## The first rule: ask when unsure

Users often give short instructions, and if the user dictates with speech to text, some words come out garbled. A wrong guess costs a whole chapter; a question costs five seconds. So:

- **Ask** whenever something is unclear, missing, could be read two ways, or you think a different approach would be better. That includes:
  - a garbled or odd word (state your reading of it)
  - a request with no scope (once, this story, all stories?)
  - a character trait or habit nobody specified
  - a thread that might be running too long
  - a planned payoff that clashes with a rule
  - a plan you suspect is implausible
- **Format:** number the questions 1, 2, 3. Letter the options A, B, C. Put your recommended pick first and mark it. Keep each question standing on its own. Ask as few as possible and batch them; use the AskUserQuestion tool when available.
- **Don't re-ask** what is already decided in the story's files.
- **If the user says "you pick"** or doesn't answer, take your recommended pick, note it in `feedback.md` as "manager's pick, not confirmed", and keep going.

## How to read the user's feedback (the most important section)

The old pipeline's worst failures came from reading feedback too literally or too broadly. Apply these defaults every time, and ask when a case doesn't fit:

1. **A request is a one-off unless the user says otherwise.** A wish for a character to do something means once, maybe twice. It does not mean every chapter.
2. **Praise is never a reason to repeat.** Praise means that moment worked. The thing praised goes on the checker's do-not-repeat list. Learn why it worked and aim for that again with something new.
3. **A correction is a point on a scale, not a switch.** The user says something is too strong or too weak. That tells you which way to move it. It does not tell you to go to the far end. Land between where it was and the opposite.
   - Before the fix, say to yourself where the thing is now, what the opposite extreme would be, and what the middle looks like on the page.
   - Change as few places as will do it. A trait that was missing needs to show in one or two spots that matter, and the rest of the scenes stay as they were.
   - After the fix, read every place it shows up, all together. If it now comes up at every chance, or is gone completely, it went too far.
   - Go all the way only when the user says so in plain words, such as always, never, none or completely.
   - A complaint is not a ban. Too much of something means less of it, not none.
   - Why: a trait that was missing came back in nearly every exchange after one comment, and the user had to correct the correction.
4. **No invented habits.** A trait, tic, catchphrase, preference or running bit that the user didn't give is invented. It may appear once if the moment calls for it. It may never become a recurring habit unless the user confirms it.
   - Tag every trait in the character notes as `[user]` or `[invented]`.
   - A broad approval of a character confirms the entry, not each repeated act in it (see `references/characters.md`).
5. **An example is not a request.** When the user explains a problem with an example, the example only illustrates the point. Never write the example into the story or the skill, and never treat its opposite as an order. If you can't tell whether they're describing something they want, ask.
6. **Write down the purpose with every rule.** A rule without its reason gets over-applied.
7. **Record every piece of feedback** in `References/feedback.md`, using the format in `references/feedback-and-rules.md`: what the user said, what you understood, why, scope, how often, and when it expires.
8. **Directions shape the story. They are not lines in it.** Most of what the user says about a story is meant for whoever plans and writes it: what to aim for, what to avoid, who these people are, why something happens. It shows in what happens on the page. Nobody in the story says it, and the narration does not mention it, hint that it was considered or point out that something was avoided. The same goes for a correction: the fix is better writing, never an added sentence that answers the complaint. Put a direction into words only when the user asks for it in the text, or when a character would say it anyway. The same goes for personality and mood: they show in actions and lines, and the narration does not name them (`references/style.md` rule 51).
   - Why: good chapters kept getting an extra line that repeated a note the user had made about the writing.

## The pipeline

Steps 1 and 9 happen once per story or per piece of feedback. Steps 2 to 8 run for every chapter.

### 1. Start a story (new stories only)

- Make the folder from `templates/`. Keep the existing naming: `[Chapter title] - Chapter [N].txt`, notes in `References/`.
- Ask the kickoff questions in `references/kickoff.md`. They cover premise, cast, world rules source, POV and tense, chapter length, where the tension comes from, the first long-running thread, what's off-limits, and whether the user wants to approve each chapter plan.
- Pick the writing style from `references/writing-styles.md` and tell the user which one and why. A new style needs the user's OK first.
- Set the POV contract from `references/pov.md` and record it in `story.md`.
- Set each major power's and creature's strengths at full level (kickoff question 6), and what is fantastic versus real-world (question 7). Research grounds the real-world parts only; it never trims what the user made fantastic.
- Set the violence level before any planning or writing (kickoff question 15), and record it in `story.md`.
- Fill `References/story.md`. Keep its "Live rules" section under one page.
- Draft `References/cast.md` (each character's goal, ranked priorities and voice; see `references/characters.md`). Show the main characters' entries to the user and ask for corrections in one batch.
- Draft `References/means.md` (the baseline for ordinary people and places, the notable people and means with their tier, and response times; see `references/rarity.md`).
- Both files are behind the scenes. The prose never states them. It shows them through choices, costs, lines and delays.
- For an **existing** story, read its `References/` folder and adapt. Don't restructure its files without asking. If it has no `cast.md` or `means.md`, add them as new files before the next chapter and confirm the main cast entries with the user.

### 2. Read before planning

Read these, in this order:

- `References/story.md`: the state, the threads, the live rules.
- `References/feedback.md`.
- `References/cast.md` and `References/means.md`.
- The last chapter's final scene.
- `References/ledger.md`: the used shapes and beats. The ledger is for you and the checker only. Never put it in a writer's brief.
- `<stories folder>\beats-used.md`: beats, arguments and scene types that have run in several stories. Plan around them unless the user asks for one.
- Any world guide files the story uses. Re-check their dates; the user may have edited them.

### 3. Plan the chapter

Use `references/craft.md`.

**Find the chapter first.** Think about the people: where they were left, what each of them wants now, what they can really do, and what they would do next. Follow that until something happens that you did not expect and want to hear. Write it down in plain prose, in any order. There is no form.

- Why: a plan built by answering a list came out as the same chapter with new names.

**Check the plan.** Only when there is a plan, read it against the points below. They find what is wrong with it. They are not a list of things to put in, and most of them will have nothing to say about a given chapter.

- **New:** what does the listener get in this chapter for the first time? Name one or two things. If the answer is nothing, change the plan before anything else.
  - Why: later chapters ran on the same beats as earlier ones and got staler, chapter after chapter.
- **Want:** what does someone want this chapter, and what could go wrong?
  - How hurtable the hero is depends on the story. Some heroes are near-invincible, and others can be badly hurt or come close to death. Read it from `story.md`, which is set at kickoff. If it isn't there, ask the user; never assume it from another story.
  - The hero doesn't die unless the story says so.
  - Harm that reaches a capable character has to get past their abilities on the page: speed, senses, judgment, care. Never let a hit land only because the plan needs a demonstration.
  - Besides danger to the hero himself, tension can come from:
  - people he cares about
  - the secret getting out
  - problems power can't fix (timing, choices, where force doesn't help)
  - the companions' own wants
- **Threads:** list each open thread (mysteries, villain groups, relationships, wants). Give each one exactly one verdict:
  - **End it:** it has run long enough or stopped doing work.
  - **Keep going:** it still has real moves left, and this chapter makes real progress on it.
  - **Ask the user:** you're unsure.

  Normal span for a villain group is 3 to 5 chapters. A mystery runs as long as it is genuinely hard to solve: a simple search is about a chapter, a deep question with scarce information can take several. Either way, every chapter must do real work on it, never filler. Before a big thread closes, a new question must already be open.
- **Shape:** it comes from what these people want. Compare it with the last three chapters in the ledger, and plan again if it moves the same way as one of them. See `references/craft.md`.
- **Style:** use the story's writing style from `story.md`. A chapter may use another style from `references/writing-styles.md` when it fits better; name it and the reason in the plan.
- **Payoffs:** anything built up and due this chapter happens on the page, in full. Never seen from a long way off, and never cut to obey a rule. If a rule blocks a payoff, ask the user. A payoff is an event or a choice. Bringing back an earlier line is not a payoff by itself (`references/style.md` rule 40).
- **Strengths:** every powered character and creature present shows its strengths at the level set in `story.md`. Nobody freezes to witness a reveal. If the plan needs someone to stand still, give them a reason from their priorities, or change the plan.
- **Ending:** end on a question, decision, reveal or threat. A sleeping scene is fine somewhere in the chapter, but not as the last beat every time.
- **Space and scale:** follow `references/space-and-scale.md`.
  - Every story with a giant has `References/sizes.md`, which lists each body part with a comparison to a person and what it fits through.
  - Every recurring place or interior is in `References/places.md`, with its layout, openings and any damage. A place never changes without asking the user.
  - Physical contact matches the scale and what the character means. Touching beside, wrapping around and covering are different acts that say different things.
- **Choices:** find every point where a character must pick between two things. Each one is decided by that character's priorities in `cast.md`. If the plan needs someone to act against their order, give them a cause and a cost on the page, or change the plan. Use clashing priorities between allies as a tension source. See `references/characters.md`.
- **Knowledge:** before the timelines, set what each character knows (and how), suspects (and what it rests on) and does not know, in `story.md`. Set the same three lists for a new character when you create it. Nobody knows a fact they never saw, heard or were told, however smart they are. See "What they know" in `references/characters.md`.
- **Means and rarity:** list every Skilled-or-higher person and every Specialized-or-rarer means in play, with its chain: why it is here now, who called it, and how long it took. Unnamed people are ordinary. Nothing rare turns up by coincidence, in either direction. Money and rank shorten a wait but never remove it. If the plot needs a convenient arrival, change the plan. See `references/rarity.md`.
- **Plausibility:** plans and traps must be simple enough to explain in two sentences. Luring someone into an area is fine. Precision contraptions that need people to stand in an exact spot are not. Plans can go wrong, and that's good. List every lucky break that helps the hero. One or two in a chapter is fine; past that, something goes wrong or costs him (see `references/craft.md`).
- **Length:** set at kickoff, recorded in `story.md`, at about 285 words a minute:
  - **Long serial** (the default): 25 to 45 minutes a chapter, aiming for about 35. About 7,000 to 13,000 words, aiming for about 10,000.
  - **Short book:** 2 to 4 chapters of 15 to 25 minutes each, aiming for about 20. About 4,300 to 7,100 words, aiming for about 5,700. The whole plot is set in advance, so threads close inside the book except the hook into the next one.
  - Budget the words by scene, and put most of them in the scenes a listener would retell.
  - Travel, meals, setup and recaps get a few lines each.
  - If a chapter needs more room than the range allows, ask whether to split it.

Show the user a short plan (5 to 8 lines) with any questions. If they asked to approve plans, wait. Otherwise continue unless something needs an answer.

### 4. Roll the dice (optional)

For fights and set pieces, this random method adds real variety, because an AI can't truly be random:

- Write idea pools in `drafting/chapter-N/pools.json`. Every idea must fit the characters' real abilities and personalities. The pools are a quality gate, not a grab bag.
- Run `scripts/roll.ps1`. Rolls decide staging: who moves first, beat shapes, which tools and moves get used.
- Rolls never decide what characters want or what the chapter is about.
- Use each rolled item once, in a way that fits. Reroll an item only if it breaks an established fact, and write down why.
- Cap a chapter at about eight rolled items, so the chapter doesn't turn into a checklist.

### 5. Scene plans

A planner subagent writes a short plain note for each scene (other files also call it a timeline), following `templates/timeline.md`, and saves it as `drafting/chapter-N/scene-K-timeline.md`. It says what happens and why. It has no set sections.

- It stays under half the length of the scene, and it does not write the talk.
  - Why: plans ran longer than the chapters and scripted nearly every spoken line, so the prose copied them.
- In fights and crowded scenes it works out what everyone does at the same time.
- Read every plan in full yourself. Fix continuity against `story.md`, and hold the plan against "Check the plan" in step 3, before writing starts.

### 6. Write

Brief a fresh writer subagent for each part of the chapter (one scene, or two short scenes), written new for that part as `templates/writer-brief.md` describes. Run them in order: each part reads the end of the part before it, so the voice carries over. Join the parts into the chapter file yourself, and smooth the seams.

- Why: one writer for a whole chapter copies its own recent wording. Measured across fourteen stories, each chapter got staler from start to end, and later chapters started staler than earlier ones.
- **Budget:** everything the writer reads counts against one limit of about 2,500 words of instructions and notes, plus the timelines. Side files count too.
- **Give it:** the timelines, the end of the previous chapter, the state from `story.md`, the short list of live rules (5 to 7, each with its reason), the `cast.md` entries for this chapter's characters, and the plain facts from `means.md` for this chapter (who is ordinary, what each side has on hand, what arrives and when). Mark each fact the POV character does not know, so it shapes events but never his lines or thoughts.
- **Don't give it:** the ledger, ban lists, `style.md`, `pov.md`, the full text of older chapters, or the tiers and counts from `means.md`. Naming banned things primes them, and reading old prose makes it copy itself.

### 7. Check and cold read

Run two separate subagents in parallel:

- **Checker** (`templates/checker-brief.md`). It also runs `scripts/talk-check.ps1`, which lists objects that act as if they think, body fillers and who does them, long stretches of thinking after a spoken question, props that keep coming back, and how many comparisons there are. It runs `scripts/check.ps1`, which covers banned characters, word count, minutes, phrases repeated from earlier chapters and within the chapter, and whether the end of the chapter is staler than the start. It also runs `scripts/pov-check.ps1`, which covers self-talk, repeating paragraph shapes, question runs, filter and reasoning words, tense drift, scene openers, planner labels, stock phrases and chosen numbers. It then reads the whole chapter against the ledger, `feedback.md`, the knowledge rules, plausibility, payoffs, character choices and voices (`cast.md`), rarity and arrival times (`means.md`), and the audio rules in `references/audio.md`. It reports problems with line numbers.
- **Cold reader** (`templates/cold-reader-brief.md`). It gets only the chapter and a five-line "story so far". It reports where it would zone out, what felt familiar, what it would retell, and whether it wants the next chapter.

Then fix:

- Size each fix as in "Making a change" in step 9. Make small exact edits, or send whole scenes back to the writer.
- Allow two fix rounds at most, then decide.
- Read the final chapter yourself, in full and in order. Stop at every line nobody would really say, and say it the way a person would. A script cannot find these.

### 8. Record and deliver

- Update `story.md`: what happened, where everyone is, who knows what, and the thread verdicts.
- Update `cast.md`: any change in a character's priorities or voice, with the chapter number, and new characters who will come back.
- Update `means.md`: counts, locations, losses, what was called, and what is still on its way.
- Update `ledger.md`: the chapter shape, the hunt shapes, and any praised or signature moments not to repeat.
- Update `<stories folder>\beats-used.md` when a beat, argument or scene type in this chapter has already run in another story: add the story name to its line. Create the file if it is missing. When the user complains about a loop that spans stories, record it there.
  - Why: each story's ledger only sees its own chapters, so the same argument and the same scene types kept coming back across stories.
- Check the chapter title against rule 36 in `references/style.md`.
- Send the chapter to the user with the SendUserFile tool.
- Tell them what to listen for, and ask one or two pointed questions about specific scenes. A general "thoughts?" doesn't get useful answers.

### 9. Take feedback

Follow the defaults in "How to read the user's feedback".

- Record each piece in `feedback.md` with its scope and frequency.
- If adding a rule would push "Live rules" past one page, merge or retire old rules instead. Move retired rules to `feedback.md` under "Solved", where the writer never reads them.

#### Making a change

This applies to every change, from the user or from the checker. Before you edit, find out what the change touches.

1. Find the cause. Ask why the problem is there, not only where it shows. If it comes from an earlier choice (a plan, a set-up, a fact about someone), fix that choice. A line added to cover the problem, such as an excuse, an explanation or a quick patch, is a band-aid: it hides the crack and does not hold.
2. Read the whole scene the change is in, and every later scene that uses what you change.
3. List what depends on it: the set-ups before it, the lines after it that answer it, positions, who knows what, and callbacks in later chapters.
4. Choose the size of the change from what it touches, never from what is fastest:
   - **Swap:** the detail is tied to nothing else. Replace it.
   - **Rework:** other lines lean on it. Change the part and every line tied to it, so the passage reads as if it was always written that way.
   - **Rewrite from that point:** the change alters what happens next, why someone acts, or what the scene is for. Plan and write the scene again from there. This is sometimes the right size, not every time.
5. After the fix, follow its effects forward. Read the scene again from its start to its end, the start of the next one, and every later part that uses what changed. Fix anything that still points at the old version or now breaks.
- Why: changes were swapped in because that was quickest, and small patches covered problems without fixing their cause. Nobody checked what the fix did later, so the rest of the scene still followed the old version and read as forced.

## Files in this skill

- `references/craft.md`: tension and how hurtable the hero is, threads, shape, payoffs, endings and plausibility.
- `references/style.md`: how the prose should sound (narration, dialogue, fights, chapter titles). The checker and planner read it; the writer gets only the short version in the writer brief.
- `references/pov.md`: POV contracts, thought versus self-talk versus speech, reasoning on the page, flow between thoughts, dialogue rhythm, remembered lines and tense.
- `references/audio.md`: writing for the ear, Speechify versus ElevenLabs, and formatting.
- `references/feedback-and-rules.md`: the feedback record format, trait sources, and keeping the rules lean.
- `references/kickoff.md`: the new-story questions.
- `references/writing-styles.md`: the writing styles (Action serial, Suspense, Bond, Mystery, Wonder), how one is picked, and per-chapter changes.
- `references/space-and-scale.md`: the sizes file, the places file, positions, and how each step uses them.
- `references/characters.md`: each character's goal, ranked priorities and voice, and how choices follow them.
- `references/rarity.md`: tiers for people and means, the chain every rare arrival needs, delays, and keeping it all behind the scenes.
- `templates/`: `story.md`, `cast.md`, `means.md`, `feedback.md`, `ledger.md`, `timeline.md`, `writer-brief.md`, `checker-brief.md`, `cold-reader-brief.md`, `pools-template.json`.
- `scripts/roll.ps1`: the dice. Usage: `powershell -File roll.ps1 -Pools pools.json -Out rolls.md [-Seed n] [-Only key]`.
- `scripts/check.ps1`: the checks. Usage: `powershell -NoProfile -ExecutionPolicy Bypass -File check.ps1 -Chapter <file> [-Previous <folder or files>] [-WordsPerMinute 285] [-Book serial|short]`.
- `scripts/pov-check.ps1`: POV, flow and pattern checks. Usage: `powershell -NoProfile -ExecutionPolicy Bypass -File pov-check.ps1 -Chapter <file> -Pov first|second|third [-Tense present|past] [-PovCharacter <name>] [-Previous <folder or files>]`.
- `scripts/talk-check.ps1`: lists likely spots for style rules 44 to 48, with line numbers. Usage: `powershell -NoProfile -ExecutionPolicy Bypass -File talk-check.ps1 -Chapter <file> [-Names "<name>,<name>"] [-Narrator <name>]`. It finds places to look. A person decides.
- `scripts/stock-phrases.txt`: phrases that recur across stories, one pattern per line. The checker reads it; the writer never does. Add to it when a survey or the user finds another.
- `scripts/numbers.ps1`: counts chosen numbers across a folder of stories, to spot favorites. Usage: `powershell -NoProfile -ExecutionPolicy Bypass -File numbers.ps1 -Path <stories folder>`.

There is no Python on this machine. Use PowerShell. Write text files as UTF-8 without a BOM.
