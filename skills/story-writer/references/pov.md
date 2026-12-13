# Point of view: thought, self-talk, speech and what the narrator can know

These rules come from craft research on published fiction (sources in `C:\Stories\reports\Point of view craft rules.md` on the user's machine) and from the user's feedback. They apply to any story in any point of view. The listener hears the story through text to speech, so italics, typefaces and blank lines never reach them. The words alone must say who speaks, who thinks, to whom, and when.

These are limits and tendencies, not a recipe. A scene that follows every rule can still be flat. Use them to remove what fails, then let each character and moment find its own shape.

**Who uses this file:** the manager picks the POV contract at kickoff, the planner follows it in timelines, the checker checks against it and runs `scripts/pov-check.ps1`. The writer gets only the short version in `templates/writer-brief.md`.

## 1. Pick the contract at kickoff

The POV is a contract: it sets what the narration may contain, and the story keeps it.

- **First person, present:** only what the narrator senses, knows and infers now. No hindsight, no foreknowledge.
- **First person, past:** the same, plus what the older narrator knows looking back. Hindsight is a strong tool; use it rarely, because each use drains suspense.
- **Close third, one POV:** only what that character senses, knows, infers, remembers and feels. Thought comes in the narration's own person and tense.
- **Third, several POVs:** one mind per scene. Switch only at a chapter or at a scene break that the words announce.
- **Omniscient:** one steady narrator voice that may know many minds and the future. It reports minds in its own voice. Pick it for the whole story or not at all.
- **Second person:** decide who "you" is and why before writing. Keep it clear in the first lines of each section. In long serials it tires the ear; prefer it for interludes or alternating sections unless the user wants it throughout.

Record the contract in `story.md` under Voice, with the reason.

## 2. Three channels, kept apart

A listener must always know which of these they are hearing.

1. **Thought** is the default. It lives in the narration, in the story's person and tense, with no tag and no quotation marks. Most of what a POV character thinks should come this way.
2. **Speech aloud to nobody** (self-talk) is a device, not a habit. Use it for feeling (relief, fear, anger, a joke to steady himself), rarely and briefly. Never use it to explain reasoning or to recap. When it happens, the words say it was aloud.
   - Why: reasoning said aloud while alone repeats the narration and sounds like a lecture. The user found the hero muttering his logic line after line.
3. **Speech to someone** has quotation marks, one speaker per paragraph, and attribution at or near the start of the line.

Rules that keep them apart:

- A line meant for another character is never framed as self-talk, and self-talk is never framed as speech to someone. If a character speaks so another can hear, the other's reaction should follow.
- When a character could overhear self-talk (keen hearing, close by), let them hear it and react. A muttered line that the listener in the scene ignores is a missed beat.
- Direct thought in the character's exact words needs a thought tag near the start of the sentence. Without italics it sounds like speech or a narrator switch.
- Never add a "thinking out loud" trait to a character unless the user gave it. It turns into a tic fast.

## 3. Reasoning on the page

- **Evidence first, conclusion short.** Give the facts the character sees. Then give the conclusion in one short line, or show it through what the character does next. Do not walk through every step.
- **The listener is not slow.** If the facts already make a point plain, the character does not spell it out. A simple fact (getting up takes time) needs at most a few words.
- **Reason in the quiet beats.** In action, thought shrinks to a few words of judgment or intent. Longer thinking goes before or after the action.
- **Some interiority stays.** A scene with no thought at all becomes a camera. Keep a little judgment, fear or intent in each beat.
- **Discovery through events.** Let a character learn the big things from something that happens to them or a reaction they did not expect, as well as from a test they set up. A smart character notices a sign of intelligence or intent when it appears, not three questions later.

## 4. Flow between thoughts

- Each thought starts from something in the scene: a sound, an object, a word, a feeling.
- Each next thought links to the one before by a shared thing, cause or feeling. A list of unlinked lines has no flow.
- A run of thought ends in an action, a line of speech or a new thing noticed.
- Linked thoughts belong in one paragraph. Every paragraph break is a pause by ear, so a run of one-line thought paragraphs sounds choppy.

## 5. What the narrator can know and describe

- No fact the POV character could not sense, learn or infer. Another character's feelings come through what the POV character sees and hears, and stay a guess.
- No "little did he know" lines in close POV or present tense.
- The POV character does not describe their own face or catalog their looks. Use sensation, comparison, a dissatisfaction or another character's remark.
- Notice what this character would notice in this moment, given their job, fear and goal.

## 6. Distance

- Filter verbs (saw, heard, felt, noticed, realized, wondered) put a layer between the listener and the thing. Cut them unless the act of noticing matters.
- Naming an emotion keeps the listener at a distance. Show what the body does and what the character chooses.
- Move closer or farther one step at a time: farther to orient, middle for most of a scene, closest at the peaks.

## 7. Dialogue rhythm

- **No fixed cycle.** A run of question, answer, comment, question, answer, comment is a loop the ear catches fast. Break it: cut some answers, summarize a low-value stretch in one line of narration, let an action replace a reply, leave a question hanging, let an answer surprise or refuse, and let each question press harder than the last.
- **Characters who answer only by gesture** are the hardest case, because every answer is the same size. Summarize routine answers, let some gestures be unclear, and let the gesturer act on their own between questions.
- **Vary the device.** Any device on every line becomes a pattern: a tag every line, a beat every line, the same reaction shape every line.
- **Tags:** said and asked carry most lines. A delivery verb only when the delivery changes. No adverbs or emotion sentences after a line.
- **One name form per character** in a scene. Nicknames and titles can make a multi-voice reader invent a new speaker.

## 8. Remembered lines and time shifts

- A line said earlier comes back only when it changes a choice now. Frame it first (who said it, where), keep it short, and return to the present with an action. Prefer paraphrase.
- Never drop an old quote into the present scene as a bare line. The ear hears it as someone speaking now.
- A flashback opens and closes with a spoken time or place anchor.

## 9. Tense

- **Present tense:** no long backstory blocks that stop the scene, and no narration of trivial actions.
- **Past tense:** avoid stacked "had" verbs in a flashback. Shift into simple past after the first sentence or two.
- Tense drift reads as an error by ear. The checker reports narration verbs in the other tense.

## 10. Second person specifics

- State who "you" is in the opening lines of each section.
- Vary sentence openings; a run of sentences starting with "You" is a drone.
- The listener hears "you" as addressed to them, so the addressee must be clear early.

## How the pipeline uses this

- **Kickoff:** pick the contract (section 1) and record it in `story.md`.
- **Timelines:** the planner writes thought as beats in narration, marks the few self-talk lines it wants and why, and plans question scenes with a direction (section 7). It never writes a character's reasoning as a list of lines to say aloud.
- **Writer brief:** the short version.
- **Checker:** reads this file and runs `scripts/pov-check.ps1 -Pov first|second|third`. Its counts are notes to judge by ear, never errors by themselves.
