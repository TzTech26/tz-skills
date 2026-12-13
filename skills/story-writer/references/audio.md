# Writing for the ear

The user listens to the stories rather than reading them. Listeners can't glance back, can't see scene breaks or italics, and drift more than readers do.

## Sentences

- One main idea per sentence. Vary the length, but avoid long sentences with stacked clauses.
- Never hang a plot fact on one quick clause. Give an important fact its own sentence. If the listener needs it again later, bring back the fact, never a conclusion drawn from it. Clear facts are the point; spelling out what they mean is not (see `style.md`, rule 37).
- Prefer the common word most listeners know. A less common word is fine when no common word fits, with enough around it to understand it. A listener can't stop to look a word up. This is a light preference, not a ban.
- Repetition annoys sooner in audio than on the page. Repeated words, images and beats stand out even more.
- Avoid words spelled the same but said differently when the voice might guess wrong: read, lead, tear, live, minute, wind, close, present.
- Keep the important names distinct in their first sound. Respell any name the voice says wrong, but only if the user asks, since it changes the text.

## Dialogue

- One text-to-speech voice can't tell characters apart, so attribution does the work.
  - **Two speakers:** tag the first two lines, then add a tag or action beat every four to six lines.
  - **Three or more speakers:** name the speaker on nearly every line, near the start of the line.
- Start a new paragraph for each speaker. Never split one person's speech around a long block of narration.
- **Vary how a line is attributed.** The same tag line after line is a pattern the ear picks up fast, especially in a good voice. Mix these, and don't let any one dominate:
  - **A plain tag**, said or says.
  - **A delivery verb when the delivery is the point:** asked, shouted, whispered, muttered, snapped, called, answered, laughed. In ElevenLabs these words can also change how the narrator reads the line.
  - **An action beat instead of a tag.**
  - **The tag before or in the middle of the line**, not always after it.
  - **A name or way of speaking inside the dialogue** that makes the speaker obvious.
  - **No tag at all** in a quick two-person exchange, once the speakers are set and only for a few lines.
- **Don't swing to the other extreme.** A fancy verb on every line is as bad as a plain tag on every line. Use delivery verbs when the voice really changes.
- **The checker counts it.** check.ps1 reports how many lines use says/said and which tag verbs repeat. If one form is on more than about a third of the lines, rework some of them.
- Don't let a narration block sit between a question and its answer.

## Scenes and chapters

- After every scene break, orient the listener within the first two or three sentences: whose scene it is, where, and roughly when. Vary how. A clock time, a place, an action already under way, a sound and a line of talk are all ways in. Never the same way scene after scene.
  - Why: a fixed opener, a clock time at the start of every scene, became a pattern the user heard in every chapter.
- Open in the action. Many listeners drop off within the first few minutes.
- Plan each chapter as three or four segments of about ten to fifteen minutes. Each segment should end on an open question.
- Recap at most one to three sentences, woven into the action. Never retell events the listener already heard.
- Keep time linear. Flashbacks are speed bumps by ear; if one is needed, make it short and clearly signalled.
- **Length:** set per story in `story.md`. A long serial runs 25 to 45 minutes a chapter (about 7,000 to 13,000 words). A short book runs 15 to 25 minutes a chapter (about 4,300 to 7,100 words). That uses a measure of 10,000 words to about 35 minutes, roughly 285 words a minute. If the user says their speed changed, recalculate.

## Fights by ear

- Set two or three fixed landmarks once and keep using them.
- Name the actor at the start of each action sentence.
- Everyone on the field keeps acting at the same time (see `style.md`, rule 27). The narration follows two or three fighters at a time so the ear can keep up, then cuts to the others with time and place words. Vary those words; one stock connector became a tic before. The fighters the narration is not following are still moving. They never wait their turn.
- Use short, quick sentences at the peak, then one beat of quiet after it.
- Every move says from where to where, and roughly how far. Distances are in feet, yards or miles.

## Formatting, the clean manuscript (always)

This copy works in both Speechify and ElevenReader:

- Plain text. The first line is "Chapter [Number in words]." and the second line is the title. Then prose.
- Separate paragraphs with one blank line.
- Spell out numbers, times, money and measurements.
- No markdown, headings, lists, asterisks or emoji.
- No brackets of any kind. Reader apps would probably read `[whispers]` aloud.
- Avoid dashes, ellipses, semicolons, colons and parentheses. Speechify skips them or pauses awkwardly.
- Standard double quotes.
- Show delivery in the prose itself.

## Tools

**Speechify (current)**

- It can't be told to shout or whisper. Its emotion tag does nothing on any model since 2026-11-21.
- The only expressive tools are punctuation, paragraphing and the words themselves.

**ElevenReader Ultra**

- $99 a year or $11 a month, which is cheaper than Speechify Premium at $139 a year.
- Upload a chapter and listen.
- "Character Voices" gives each detected character a separate voice automatically. Clear attribution should help it assign voices correctly.
- There are no manual tags.
- The free tier is 10 hours a month, and there is a 3-day trial on Ultra.

**ElevenLabs Studio (v4 model)**

- Bracketed performance tags work: `[whispering]`, `[shouting]`, `[laughing]`, `[sighs]`, plus free descriptions like `[quietly, serious]`.
- Put each tag before the line it affects.
- Use ellipses for a weighted pause and CAPITALS for emphasis.
- It does not support SSML breaks.
- It costs 1 credit per character. Ten chapters a month is about 600,000 characters, which fills the $99-a-month Pro plan. Use it only for chosen set pieces.
- ElevenLabs itself says tag adherence isn't perfect.

**If the user asks for a performance copy**

- Make it as a separate pass after the chapter is approved, as `[Chapter title] - Chapter [N] (tagged).txt`.
- The writer never thinks about tags.
- Keep tags sparse: on delivery changes, not on every line.

Ask the user which listener they are using before changing the format. Until they say otherwise, write only the clean manuscript.
