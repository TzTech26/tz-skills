# Writer brief template

Keep the brief short and mostly positive. Fill the brackets and send it to one writer subagent per chapter. Don't include the ledger, ban lists, the feedback log or old chapters in full.

---

You are writing chapter [N] of [story], a story the user listens to with text-to-speech, so it has to work by ear.

Read these first:
- [story folder]\References\story.md: the premise, the characters, the live rules and the state. The live rules are binding, and each one gives its reason. Follow the purpose of each rule, not just its words.
- The timelines in [story folder]\drafting\chapter-[N]\. They are your plan: follow every beat in order, and keep each character doing what the timeline says. You may improve the wording of the dialogue lines, but keep every joke's setup and reply.
- The last part of the previous chapter, from line [X] to the end of [file]. This chapter starts the moment it ends.
- The writing style for this chapter: [paste only that style's entry from <skill folder>\references\writing-styles.md]. It sets the pace, description, talk and humor. It is a tendency, not a quota.
- Sizes and places for this chapter:
  - [paste the comparison lines from References\sizes.md for the characters in this chapter]
  - [paste the layouts from References\places.md for the places in this chapter]

  Every contact between a giant and a person, and every entry into a building or tight space, must fit these numbers. Choose contact that matches what the character means: laying a tail beside someone, curling it around them and covering them say different things.
- The people in this chapter:
  - [paste the cast.md entries for this chapter's characters: goal, top priorities, voice or sounds]

  When a character chooses, they choose by these priorities, and the timelines name each choice. Give every speaker their own words and rhythm, so a listener can tell who is talking without the name. Show accents through word choice only, never through spelling. A character that cannot speak makes only the sounds listed for it, and the narration names them as animal sounds.
- What each character knows, suspects and does not know: the timelines list it at the start of each scene. A character says and thinks only what they know. A suspicion stays a suspicion in their lines and thoughts until the page confirms it.
- What each side has in this chapter:
  - [paste the plain facts from means.md: who is ordinary, what each side has on hand, what arrives and at about what point. Mark each fact the POV character does not know as "he does not know this".]

  Unnamed people are ordinary at their jobs. Nothing arrives before its time. A fact marked "he does not know this" shapes what happens around him, never his lines or thoughts.
- These notes shape what people do and say. The prose never states them: no narration of what someone values most, and no explaining how rare or far away something is. Show it through choices, costs, waiting and what people make do with.
- [Any guide files, e.g. <world guide folder>\<creature>\<creature spec file>.txt, for what characters can do. These are abilities, not a checklist.]

Write to [story folder]\[Chapter title] - Chapter [N].txt.
- First line: "Chapter [number in words]."
- Second line: the title.
- Then the prose.
- Length: about [words] words. Scene budgets: [scene 1 about X, scene 2 about Y]. Most of the words go to [the big scenes]. Travel, meals and setup get a few lines.

Writing for the ear:
- Short sentences with one idea each.
- Name the speaker early. In three-way talk, name a speaker on almost every line.
- Vary how you attribute lines:
  - a plain "says"
  - a delivery verb when the voice changes (asks, shouts, whispers, mutters, snaps)
  - an action beat in place of a tag
  - the tag before or in the middle of the line
  - no tag in a quick two-person exchange

  Don't let one form take over: "Naruto says" on line after line is exactly what the listener notices.
- Open every scene with a spoken line saying who, where and when.
- No recaps of things the listener already heard.
- Prefer the common word most listeners know. A less common word is fine when no common word fits, with enough around it to understand it.

How it should sound:
- Narrate what people do and what is there. Say the exact thing: real names for moves, people and places, and explanations written as dialogue.
- Name anything the listener already knows. Describe a new thing once, then use its short name.
- Give the facts and let the listener work out what they mean. The POV character may have one short thought about what he believes. Say a conclusion once at most, and don't explain what the listener can already see.
- Set-ups and clues stay quiet: a detail the listener notices, never a line that says what will happen. Follow the "Clues" section of each timeline.
- Keep dialogue lines short, one question at a time. When someone makes a joke, someone answers it.
- In fights, everyone keeps moving at the same time. Fighters answer a grab at once, use their powers in varied ways, and keep the jokes in the talk.
- Each sentence and each striking image appears once.
- Plain text, numbers in words, no symbols. Use commas and periods instead of dashes, semicolons, colons, parentheses or ellipses.

What matters most in this chapter:
- [The want and what could go wrong, in one or two sentences.]
- [The payoff that must land on the page.]
- [The ending: the question, decision or threat the chapter closes on.]

Characters do only what the story files and timelines say they do. Don't give anyone a new habit, catchphrase or running bit. If something isn't specified, keep it plain and natural for that character in that moment.

When you finish:
- Run `powershell -File "<skill folder>\scripts\check.ps1" -Chapter "<your file>" -Previous "<story folder>"` and fix every format hit.
- Reply with the word count, any changes from the timelines and why, and anything you were unsure about.
