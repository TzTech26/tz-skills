# Feedback and rules

## Why this file exists

Models give whatever sits in their context more weight than it deserves, and that includes praise and one-off requests. In the old pipeline:

- A praised moment came back again and again.
- "Do this" became "do this every time".
- A complaint became a total ban.
- A rule for the writer ("Nobody comments on it") turned up in the narration and needed about 500 edits to remove.
- Rule files grew to 300 lines and 75 KB. The writing turned into box-checking: research shows instruction-following falls as rule lists grow, and naming a banned phrase can make it more likely to appear.

## The feedback record

Every piece of the user's feedback goes into the story's `References/feedback.md` in this form:

```
## 2026-12-05, after chapter 4
Said: "I liked when the companion knocked the deputy's hat off"   (quote or close paraphrase)
Understood: the surprise of the companion being playful in a tense moment worked
Kind: praise | request | complaint | rule | question | world fact
Scope: this moment only | this story | all stories      (default: this moment only)
Frequency: never again | once | up to twice | sometimes | always   (default for requests: once)
Goes to: ledger (do not repeat) | live rules | character notes | nowhere
Expires: after chapter 6 | never | when solved
Confirmed by the user: yes | no, manager's reading
```

Defaults when the user doesn't say:

| Kind | Default handling |
|---|---|
| Praise | Goes to the ledger as "do not repeat this exact beat." Write down *why* it worked, so the quality can be reached again with something new. Never add it to the writer's brief as "do more of this." |
| Request ("I'd like them to...") | Once, maybe twice, in this story only. Ask if it might be meant as ongoing. |
| Complaint ("too much X") | Reduce X. It is not a ban. Write the purpose ("less biting, so fights use more of his tools"). |
| Explicit rule ("always / never") | Goes to live rules with its reason. |
| World fact | Goes to `story.md` or the character notes, tagged `[user]`. |

**Examples are illustrations.** The user often explains a problem with an example of what would go wrong ("it would cover him with the tail, and that's not what I want"). Don't write the example into the story, and don't treat it as a new rule. Fix the underlying problem it points at, which in this case is scale.

If the scope or frequency really could go more than one way, ask with one short question: "1. Should the companion's hat-knocking be A. a one-time moment (recommended), B. something they do now and then?"

## Character traits: who said so

Tag every trait, habit, catchphrase, like or dislike in the character notes:

- `[user]`: the user said it. It can recur, as strongly as they described it. The tag needs a source: words the user actually wrote, in the prompt, in chat or in `feedback.md`. Something that only fits what the user said is `[invented]`. When one line mixes both, tag each part. Why: one wrong `[user]` tag let an invented detail pass as the user's and recur.
- `[invented]`: the manager or writer made it up. It can appear once when the moment calls for it, and it never becomes a habit, running bit or catchphrase unless the user confirms it.
- `[guide]`: from the world guide files in `<world guide folder>`. Treat it like `[user]`, but remember the guide files list what a character *can* do and tends to like. They are not checklists.

A character's goal, ranked priorities and voice in `cast.md` are not habits. They decide choices and word choice, so they must stay consistent, and the main ones need the user's confirmation (see `characters.md`). A catchphrase or verbal tic inside a voice is still a habit.

When something in the story would depend on an unstated trait, for example how a character reacts to children or whether he jokes during a fight, either keep it neutral or ask.

## Keeping the rules lean

- **Live rules** in `story.md` stay under one page: about 5 to 7 rules that matter most right now, each with its reason. These are the only rules the writer sees.
  - Positive wording works better: "start each scene with who, where and when" rather than "don't start scenes vaguely."
- **Format rules** (no dashes, numbers spelled out and so on) are enforced by `scripts/check.ps1` and fixed afterwards. The writer gets a single line about them.
- **Ban lists, the do-not-repeat ledger and phrase lists** are the checker's job. They never go in the writer's brief.
- **Adding a rule:** first check whether it replaces or merges with an existing one. If the page is full, retire the least relevant rule to "Solved" in `feedback.md`.
- **Every few chapters,** reread the live rules with the user's recent feedback in mind and prune them. Ask the user before dropping a rule they set themselves.
- **A rule needs its purpose next to it.** Without the purpose, writers apply it too literally ("riding allowed" turned into "they ride the whole fight").
- **Story notes stay in the story's folder.** Don't save story, character or writing-preference details to Claude's memory.
