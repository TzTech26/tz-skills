# Feedback, traits and keeping the rules lean

The reading rules themselves are in `SKILL.md` ("Read everything at its real size"). This file holds the record format, the trait tags and how to keep rule lists from growing.

## Why this matters

Models give whatever is in their context more weight than it deserves. In the old pipeline a praised moment came back again and again, a one-off request became a standing rule, a complaint became a total ban, a correction swung a thing to the opposite extreme, a rule written for the writer turned up word for word in the narration, and rule files grew until the writing turned into box-checking. Research agrees: instruction-following falls as rule lists grow, and naming a banned phrase can make it more likely.

## The feedback record

Every piece of the user's feedback goes into the story's `References/feedback.md`:

```
## [date], after chapter [N]
Said: [the user's words, quoted or closely paraphrased]
Understood: [what it means, sized: where the thing is now, which way to move it, and where it should land]
Kind: praise | request | complaint | rule | question | world fact
Scope: this moment only | this story | all stories      (default: this moment only)
Frequency: never again | once | up to twice | sometimes | always   (default for requests: once)
Goes to: ledger (do not repeat) | live rules | character notes | nowhere
Expires: after chapter [N] | never | when solved
Confirmed by the user: yes | no, manager's reading
```

Defaults when the user does not say:

| Kind | Handling |
|---|---|
| Praise | The ledger, as "do not repeat this exact beat", with why it worked, so the quality can be reached again with something new. Never "do more of this" in a brief. |
| Request | Once, maybe twice, in this story only. Ask if it might be ongoing. |
| Complaint or correction | Move it partway toward where they pointed. Not a ban, not a request for the opposite. Write where it should land. |
| Explicit rule (always, never) | Live rules, with its reason. |
| World fact | `story.md` or the character notes, tagged `[user]`. |

If scope or size really could go more than one way, ask one short question (numbered, options lettered, recommended first). In autonomous mode, take the smaller reading and log it as a manager's pick.

## Trait tags

Tag every trait, habit, catchphrase, like or dislike in the character notes:

- `[user]`: the user wrote it, in the prompt, in chat or in `feedback.md`. It can recur, as strongly as they described it and no stronger. Something that only fits what the user said is `[invented]`. Tag each part of a mixed line.
  - Why: one wrong `[user]` tag let an invented detail pass as the user's and recur.
- `[invented]`: made up by the manager or a writer. It may appear once when the moment calls for it. It never becomes a habit, running bit or catchphrase unless the user confirms it.
- `[guide]` or `[canon]`: from the world guide or the source work. Treat like `[user]`, but a guide lists what a character can do and tends to like, not a checklist.

A character's goal, ranked priorities and voice are not habits. They decide choices and word choice, so they stay consistent (`characters.md`). A catchphrase inside a voice is still a habit.

## Keeping the rules lean

- **Live rules** in `story.md` stay under one page: 5 to 7 rules that matter most right now, each with its reason. They are the only rules the writer sees. Say what to do, not what to avoid.
- **Format rules** are enforced by the scripts and fixed afterward. The writer gets one line about them.
- **Ban lists, the ledger and phrase lists** are for the checker. They never go in a writer's brief.
- **Adding a rule:** first check whether it merges with an existing one. If the page is full, retire the least relevant rule to "Solved" in `feedback.md`. Every few chapters, prune; ask before dropping a rule the user set.
- **A rule carries its reason, never an example.** It says what goes wrong and why. It does not quote the bad line or offer a better one. Why: examples get copied into stories.
- **Nothing on the writing side is a form.** Plans and briefs are written fresh. Lists are for checking work and keeping records. Why: a form gets filled in, and the chapter reads like the form.
- **Fix a character mistake in the character notes.** A wrong detail about one person is not a writing rule.
- **Story notes stay in the story's folder,** never in Claude's memory.
