# Writer brief template

Keep the brief short and mostly positive. Fill the brackets and send it to a fresh writer subagent for each part of the chapter: one scene, or two short scenes together. Don't include the ledger, ban lists, the feedback log, style.md, pov.md or old chapters in full. Everything the writer reads (this brief, story.md's live rules, the timelines, any side files) counts against one budget: about 2,500 words of instructions and notes, plus the timelines. If it is over, cut before sending.

Why fresh writers: one writer for a whole chapter copies its own recent wording, so each chapter got staler from start to end, and later chapters started staler than earlier ones.

---

You are writing part [P] of chapter [N] of [story], a story the user listens to with text-to-speech, so it has to work by ear. This part covers [scene names].

Read these first:
- [story folder]\References\story.md: the premise, the characters, the live rules and the state. The live rules are binding, and each one gives its reason. Follow the purpose of each rule, not just its words.
- The timelines for your scenes in [story folder]\drafting\chapter-[N]\. They are a plan of what happens and why. Keep every event, choice and ending position. The wording, the small beats between events, the images and the rhythm are yours. A planned line that does not flow may be cut or changed if the event still happens.
- The last part of the text before yours, from line [X] to the end of [file]. Your part starts the moment it ends. Match its voice, but do not reuse its phrases or images.
- The writing style for this chapter: [paste only that style's entry from <skill folder>\references\writing-styles.md]. It sets the pace, description, talk and humor. It is a tendency, not a quota.
- Sizes and places for this part:
  - [paste the comparison lines from References\sizes.md for the characters in this part]
  - [paste the layouts from References\places.md for the places in this part]

  Every contact between a giant and a person, and every entry into a building or tight space, must fit these numbers. Choose contact that matches what the character means.
- The people in this part:
  - [paste the cast.md entries for these characters: goal, top priorities, voice or sounds, and strengths]

  When a character chooses, they choose by these priorities. Give every speaker their own words and rhythm. Show accents through word choice only, never through spelling. A character that cannot speak makes only the sounds listed for it, and the narration names them as animal sounds. Every powered character shows their strengths at full level, and nobody stands still while danger is happening around them.
- What each character knows, suspects and does not know: the timelines list it. A character says and thinks only what they know. A suspicion stays a suspicion until the page confirms it.
- What each side has:
  - [paste the plain facts from means.md: who is ordinary, what each side has on hand, what arrives and at about what point. Mark each fact the POV character does not know as "he does not know this".]

  Unnamed people are ordinary at their jobs. Nothing arrives before its time. A fact marked "he does not know this" shapes what happens around him, never his lines or thoughts.
- Everything in this brief and in the story files is direction for you. It shapes what people do and say. The prose never states it, answers it or points out that it was followed. Show them through choices, costs, waiting and what people make do with.
- [Guide files for what characters can do. These are abilities, not a checklist.]

Write to [story folder]\drafting\chapter-[N]\part-[P].txt. The manager joins the parts into [Chapter title] - Chapter [N].txt.
- Part 1 only: first line "Chapter [number in words].", second line the title, then the prose.
- Length: about [words] words. Most of the words go to [the big beats]. Travel, meals and setup get a few lines.

Point of view: [the contract from story.md, one or two lines].
- Thought lives in the narration, with no tag. Give the facts the character notices, then a short conclusion or an action. Do not walk through every step of his reasoning.
- Speech aloud to nobody is rare and short, and only for a feeling. If another character could hear it, they react.
- Speech to someone gets quotation marks, one speaker per paragraph, and the speaker named early.
- Link each thought to the last, and end a run of thought on an action, a line of speech or something new noticed. Linked thoughts share a paragraph.

Writing for the ear:
- Short sentences with one idea each.
- Name the speaker early. In three-way talk, name a speaker on almost every line. Vary how lines are attributed, and let no one form take over.
- Orient the listener near the start of each scene: who, where, and roughly when. Do it a different way each time. A clock time is one way, not the default.
- No recaps of things the listener already heard. An earlier line comes back only if it changes something now, framed with who said it.
- Prefer the common word most listeners know. Every object has a plain name the listener knows at once.
- Explain a piece of gear once, the first time it matters. After that, show what it does.

How it should sound:
- Narrate what people do and what is there. Say the exact thing: real names for moves, people and places.
- Describe a new thing once, then use its short name. Stop a description when the picture is complete.
- Give the facts and let the listener work out what they mean.
- Set-ups stay quiet: a detail the listener notices, never a line that says what will happen.
- In talk, change the rhythm as it goes. Not every question gets a neat answer.
- In fights, everyone keeps moving at the same time.
- Violence level: [the level from story.md and what it means, in one line]. When someone is hurt or killed on the page, the listener knows what was done and what it did to them.
- Smell, temperature and weather come in when they matter to the moment, then fade.
- Each sentence and each striking image appears once. Find the specific sound, feel or sight of this moment rather than a phrase you have used before.
- Chosen numbers (distances, counts, times) fit the situation. Estimates are round.
- Plain text, numbers in words, no symbols. Use commas and periods instead of dashes, semicolons, colons, parentheses or ellipses.

What matters most in this part:
- [The want and what could go wrong, in one or two sentences.]
- [The payoff that must land on the page.]
- [How this part ends.]

Characters do only what the story files and timelines say they do. Don't give anyone a new habit, catchphrase or running bit. If something isn't specified, keep it plain and natural for that character in that moment. People can do small things for no reason, misjudge each other and change their minds.

When you finish:
- Run `powershell -NoProfile -ExecutionPolicy Bypass -File "<skill folder>\scripts\check.ps1" -Chapter "<your file>" -Previous "<story folder>"` and fix every format hit.
- Reply with the word count, any changes from the timelines and why, and anything you were unsure about.
