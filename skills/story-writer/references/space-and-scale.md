# Space, scale and places

This has been one of the most frequent problems in every story:

- giant characters treated like they're human-sized (Kurama setting a tail "across Naruto's legs" when one tail is far bigger than Naruto)
- large animals fitting through doors and into rooms they never could
- places that change between chapters
- people jumping position

Earlier guide rules tried to fix it with wording. The fix here is **numbers written down once and checked every time.**

## sizes.md (every story with anything bigger or smaller than a person)

Before the first chapter that uses a big character, write `References/sizes.md`. For each one, list:

- **Overall:** height at the shoulder or head, length, and weight.
- **Body parts that touch people:** hand or paw width, finger or claw length, head and jaw length, tail length and thickness at the base and at the tip, eye size.
- **Each body part compared with a person.** This is the line writers actually use:
  - "One of Kurama's tails is thicker than a house is tall. A person standing next to the tip comes up to about the middle of it."
  - "The companion's jaw is longer than the hero is tall. The hero fits in it lying down."
- **What it can and can't fit through:**
  - doors (a normal door is about three feet wide and seven feet tall)
  - a barn door
  - a city street
  - a forest with trees ten feet apart
  - a cave mouth
  - which floors and bridges hold its weight
- **What contact looks like at this scale**, written as kinds of contact, not habits:
  - A tail can **curl around** a person at a distance, or a person can **lean against** it, like a wall.
  - It **can't rest across** a person's legs. That would bury him.
  - **Covering** a person with a tail is a different act with a different meaning (shelter, possessiveness, hiding).
  - Choose the act that matches what the character means in that moment. Never pick it just because it fits.
- **Pointing and singling out:** a body part can single out only a target about its own size or bigger. To pick out anything smaller, the character needs a smaller part, or it can't do it.
- **Breath and air:** breath leaves at the nostrils and spreads in the direction they point. Someone beside the head, out of that line, feels nothing.
- **Distance from danger:** a careful person keeps out of a big creature's reach (its head, arms and tail, plus a lunge) unless the scene gives him a reason to be closer. The plan sets positions from what he would do, then fits the picture around them.

Take real numbers from the guide files (for example a creature spec file), from canon research (Naruto), or from the user, and tag each one `[user]`, `[guide]`, `[canon]` or `[invented]`. If a size isn't known and a scene depends on it, ask the user.

## places.md (every place used more than once, and every interior anything big enters)

Write a place down the first time it matters and never change it afterward without asking the user. For each place, list:

- **A short layout from fixed landmarks, with distances:** "One room. Hearth at the back wall, the only door at the front, about twenty feet away, opening onto stone steps."
- **Openings, with their sizes:** doors, windows, gaps, hallways.
- **Which characters can enter it, and how:** in human form only, through the barn door, or not at all.
- **Anything that changed it:** something broken, burned, flooded or moved, tagged with the chapter it happened in. A broken thing stays broken.

## Positions

Every timeline ends with where everyone is, which way they face, and what they're holding. The next scene starts from those positions.

Every move says where from, where to, and about how far. A character can't be in two places, and can't cross a distance in less time than it takes.

## How the pipeline uses this

- **Planner:** reads `sizes.md` and `places.md` before writing timelines. Puts the comparison line next to any contact between a giant and a person, and checks each entry into a building against its openings.
- **Writer brief:** include the size lines and place layouts for this chapter's characters and places. Keep them short and only what's relevant.
- **Checker:** checks:
  - every contact and fit against `sizes.md`
  - every place against `places.md` and earlier chapters
  - every position change against the last timeline

  It flags mismatches with line numbers.
- **After the chapter:** add new places and any damage or changes to `places.md`.
