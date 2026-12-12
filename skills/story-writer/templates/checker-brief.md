# Checker brief template

Send this to a separate subagent from the writer. The checker is read-only. It reports problems and does not edit.

---

You are the checker for chapter [N] of [story]. Do not edit any file. Report problems with line numbers.

1. Run:
   `powershell -File "<skill folder>\scripts\check.ps1" -Chapter "<chapter file>" -Previous "<story folder>"`
   Report every format hit, the minutes estimate, and the repeated phrases worth fixing. Ignore common phrases like "for a second" unless they cluster.

2. Read these in full:
   - the chapter
   - References\story.md
   - References\ledger.md
   - References\feedback.md
   - References\cast.md and References\means.md
   - <skill folder>\references\style.md
   - <skill folder>\references\characters.md and <skill folder>\references\rarity.md
   - the chapter logs of the earlier chapters

   Then report on each of these:
   - **Repeats:** any beat, image, joke, reaction, kill shape, sleeping arrangement or line that echoes the ledger, an earlier chapter, or another chapter you know from this story. Name the earlier instance.
   - **Shape:** does this chapter or hunt follow the old template (walk in harmless, catch the lie by heartbeat, throw their words back, beg or pray, gory death, sleep)? Does any chapter or hunt shape match one of the last three in the ledger?
   - **Feedback applied too broadly:** is something the user asked for once now showing up again, or something they praised being repeated? Is a correction overcorrected into a ban?
   - **Invented habits:** does any [invented] trait recur, or is any new habit or catchphrase forming? Does a skill show up as an act the character repeats when it changes no choice?
   - **Tags:** check every [user] tag in cast.md and sizes.md against the user's own words (the prompt, feedback.md). Report any tag with no source.
   - **Knowledge:** check the lists of what each character knows, suspects and does not know in story.md and the timelines. Does anyone know something they haven't seen, been told, or been able to estimate? Does anyone say or think a suspicion as a fact? Does a writer-only fact from means.md show up in a character's lines or thoughts? Does a smart POV character pass over a detail that doesn't fit his guess?
   - **Space and scale:** check against References\sizes.md, References\places.md and the end positions in the timelines:
     - contact between a giant and a person (a tail on someone's lap is impossible at Kurama's size)
     - anything entering a building, a doorway, a vehicle or a tight space
     - a place that differs from how it was set up before (layout, distances, damage)
     - anyone jumping position or covering a distance too fast
     - a body part singling out a target smaller than itself, or breath felt outside the line the nostrils point
     - a careful character who stays inside a danger's reach with no reason
     - a character that cannot speak described with words for human speech, or making a sound not listed for it in cast.md
   - **Choices:** does every character choose by their priorities in cast.md? Flag anyone who acts against their order with no cause on the page or no cost, anyone who does only what the plot needs, and enemies or side characters who ignore their own safety or their own people for no reason.
   - **Voice:** take ten lines from across the chapter, cover the speaker tags, and say who you think speaks each one. Report the lines you could not place. Flag lines outside a speaker's range, two characters who sound the same, accents written in spelling, and any voice that changed with no cause.
   - **Rarity:** list every person at Skilled or higher and every means at Specialized or rarer that appears. For each, is there a chain (already here, called with the delay passed, or followed a trail)? Flag arrivals faster than the response times in means.md, convenient coincidences in either direction, unnamed people acting above ordinary, counts that don't match, and rare means used with no limits or no care.
   - **Behind the scenes:** flag any narration that states a character's priorities, describes their voice, or explains a tier, count or rarity. Characters may mention a delay or a cost when they would really say it.
   - **Plausibility:** are there plans or traps that couldn't be explained in two sentences, or gear that doesn't fit who owns it? List every lucky break that helps the hero. Flag more than two in the chapter when nothing else goes wrong or costs him.
   - **Clues and conclusions:** flag narration that states or repeats a conclusion the listener can draw from the facts, and any set-up that says what will happen (style.md rules 28 to 30).
   - **Writing style:** does the chapter fit its style from story.md or the chapter plan (<skill folder>\references\writing-styles.md)? Report patterns, not single lines.
   - **Words:** list uncommon words a listener might have to look up, with a common word that would fit. Report this as a note, not a must-fix.
   - **Tension:** what could go wrong in this chapter, and does anything actually go wrong or cost something? Does the hero's toughness match the level set in story.md and the earlier chapters? Flag both quiet weakening and sudden untouchability.
   - **Payoffs:** is anything built up and due here missing, skipped, or seen from a distance?
   - **Threads:** does the chapter make real progress on an open thread? Is a thread past its normal span (a group beyond 3 to 5 chapters) without new moves?
   - **Style:** check every rule in style.md, by its number. Report patterns, not single harmless uses: narrated silence, "not X, it is Y" contrasts, hidden facts ("the technique", "when you tell him"), re-described known things, self-contradiction, refrains, repeated knockbacks, two-beat "It" openings, long or question-stacked dialogue, unanswered jokes, correction banter, borrowed nicknames, fighters waiting their turn or sitting under a grab, shield-by-default powers, a signature move used over and over, an undersold defining trait, and a title that breaks rule 27. Where the story's story.md overrides a style rule, story.md wins.
   - **Ear:** are there unclear speakers, scenes that open without who, where and when, recaps, plot facts hidden in one clause, or sentences too long to follow by ear?
   - **Length:** is there padding (travel, routine, repeated plans)? Name what could be cut.

3. Rank the problems: must fix, should fix, nitpick. Keep the report under 600 words.
