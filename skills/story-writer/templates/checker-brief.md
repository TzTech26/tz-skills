# Checker brief template

Send this to a separate subagent from the writer. The checker is read-only. It reports problems and does not edit.

---

You are the checker for chapter [N] of [story]. Do not edit any file. Report problems with line numbers.

1. Run the three scripts (counts are notes to judge by ear, not errors by themselves):
   - `powershell -NoProfile -ExecutionPolicy Bypass -File "<skill folder>\scripts\check.ps1" -Chapter "<chapter file>" -Previous "<story folder>"`
   - `powershell -NoProfile -ExecutionPolicy Bypass -File "<skill folder>\scripts\pov-check.ps1" -Chapter "<chapter file>" -Pov [first|second|third] -Tense [present|past] -Previous "<stories folder>"`
   - `powershell -NoProfile -ExecutionPolicy Bypass -File "<skill folder>\scripts\talk-check.ps1" -Chapter "<chapter file>" -Names "[names]" -Narrator "[name]"`

   Report every format hit, the minutes estimate, the freshness result, repeated phrases worth fixing, stock phrases, planner labels, clock-time scene openers, repeating paragraph shapes, question runs, the self-talk share and chosen numbers that recur across stories.

2. Read these in full:
   - the chapter
   - References\story.md, ledger.md, feedback.md, cast.md and means.md
   - <stories folder>\beats-used.md
   - <skill folder>\references\style.md and pov.md
   - <skill folder>\references\characters.md and rarity.md
   - the chapter logs of the earlier chapters

   Then report on each of these:
   - **New:** what does the listener get for the first time in this chapter? If little, say which scenes run on old beats.
   - **Repeats:** any beat, image, joke, reaction, kill shape, sleeping arrangement, argument or line that echoes the ledger, beats-used.md or an earlier chapter. Name the earlier instance.
   - **Shape:** does any chapter or hunt shape match one of the last three in the ledger, or follow a fixed sequence of beats the ledger or beats-used.md shows repeating (see craft.md, Hunt shapes)?
   - **Feedback applied too broadly:** is something the user asked for once now showing up again, or something they praised being repeated? Is a correction overcorrected into a ban?
   - **Invented habits:** does any [invented] trait recur, or is any new habit forming? Does a skill show up as a repeated act when it changes no choice?
   - **Tags:** check every [user] tag in cast.md and sizes.md against the user's own words. Report any tag with no source.
   - **Knowledge:** does anyone know something they haven't seen, been told, or been able to estimate? Does anyone say or think a suspicion as a fact? Does a writer-only fact show up in a character's lines or thoughts? Does a smart POV character pass over a detail that doesn't fit his guess, or notice a key sign late?
   - **POV (pov.md):** does the narration keep its contract? Are thought, self-talk and speech to someone kept apart by the words alone? Is self-talk rare, short and for feeling? Does the POV character reason through steps the listener can already see? Do thoughts follow one another with links, or jump? Are remembered lines framed and earned? Any tense drift or head-hopping?
   - **Strengths:** does every powered character and creature show its strengths at the level in story.md? Does any harm land without getting past the character's speed, senses or judgment on the page? Does anyone with power stand still while danger happens around them?
   - **Space and scale:** check against References\sizes.md, places.md and the end positions in the timelines:
     - contact between a giant and a person
     - anything entering a building, a doorway, a vehicle or a tight space
     - a place that differs from how it was set up before
     - anyone jumping position or covering a distance too fast
     - a body part singling out a target smaller than itself, or breath felt outside the line the nostrils point
     - a body part held or dragged in a way that doesn't fit how sizes.md says the body carries itself
     - a careful character who stays inside a danger's reach with no reason
     - a character that cannot speak described with words for human speech, or making a sound not listed for it
   - **Choices:** does every character choose by their priorities in cast.md? Flag anyone who acts against their order with no cause or cost, anyone who does only what the plot needs, and enemies or side characters who ignore their own safety for no reason. Small acts with no reason, wrong first impressions and changes of mind are normal. Flag the opposite too: people who explain everything they do or never shift.
   - **Voice:** take ten lines from across the chapter, cover the speaker tags, and say who you think speaks each one. Report the lines you could not place, two characters who sound the same, accents written in spelling, and any voice that changed with no cause.
   - **Rarity:** for every person at Skilled or higher and every means at Specialized or rarer, is there a chain? Flag arrivals faster than the response times in means.md, convenient coincidences, unnamed people acting above ordinary, and counts that don't match.
   - **Overshoot:** for each recent correction in feedback.md, find every place it shows up in the chapter and read them together. Flag it when the thing swung to the opposite extreme, comes up at every chance, or vanished.
   - **Behind the scenes:** flag narration that states a character's priorities, describes their voice, or explains a tier, count or rarity. Flag any line that reads like one of the user's directions or corrections said out loud, or that exists only to show a note was followed. Compare against feedback.md and story.md.
   - **Plausibility:** plans or traps that couldn't be explained in two sentences, or gear that doesn't fit its owner. List every lucky break; flag more than two when nothing else goes wrong. Also flag a problem the character's own abilities would solve, a worry about something that cannot really happen, and evidence whose history does not fit the timeline.
   - **Clues and conclusions:** narration that states or repeats a conclusion the listener can draw, and any set-up that says what will happen (style.md rules 37 to 39).
   - **Writing style:** does the chapter fit its style from story.md or the chapter plan? Report patterns, not single lines.
   - **Words:** list words a listener might have to look up, and any object named only by a trade term or a planner label, with a plain word that would fit.
   - **Tension:** what could go wrong, and does anything go wrong or cost something? Does the hero's toughness match story.md? Flag both quiet weakening and sudden untouchability.
   - **Violence:** does it match the level in story.md? For each person hurt or killed on the page, can the listener tell what was done and what it did? (style.md rule 43)
   - **Payoffs:** is anything built up and due here missing, skipped, or seen from a distance? Is any payoff only a repeated line?
   - **Threads:** does the chapter make real progress on an open thread? Is a thread past its normal span without new moves?
   - **Style:** check every rule in style.md by its number. Report patterns, not single harmless uses.
   - **Sounds like a person:** read every line of talk as if you had to say it to someone. List the ones nobody would say that way, and the narration that sounds written instead of told (style.md rules 44 to 48).
   - **Who would win:** in every physical contest, do the people use what they have? Is anything in the scene only there to make an ability fail? Is any mistake too simple for the person who made it?
   - **Easy to follow:** can you say where everyone ended up after each piece of action? (style.md rule 49)
   - **Ear:** unclear speakers, scenes that open with no orientation or always the same way, recaps, plot facts hidden in one clause, sentences too long to follow, and gear labels repeated after their first explanation.
   - **Freshness:** compare the last third of the chapter with the first. Name reused wording and beats in the last third.
   - **Length:** padding (travel, routine, repeated plans, descriptions that run past the picture). Name what could be cut.

3. Rank the problems: must fix, should fix, nitpick. Keep the report under 700 words.
