# Rarity: people and means

## Why this file exists

Stories kept putting the best person and the best equipment at the exact place and moment the plot needed them. The top fighter was always on the scene. The rare machine was always close by. That breaks the world:

- The listener stops believing the stakes, because help or danger appears whenever the plot wants it.
- The world feels small, because the best of everything lives next door.
- Ordinary people stop mattering, because someone exceptional always takes over.

Real worlds have few of the best. What is rare is far away, busy, costly, slow to arrive, and owned by someone with reasons of their own. Money and rank can get it, but not at once.

All of this stays behind the scenes. The prose never explains tiers, counts or wait times to the listener. It shows them through what people have, what they wait for, and what they do while they wait.

## Where it lives

`References/means.md`, from `templates/means.md`. The writer gets only the facts for the current chapter, never the tiers.

"Means" is anything that helps someone act: equipment, vehicles, weapons, tools, powers, money, access, information, and the people who can be called in.

## Tiers

Rate skill per field (fighting, speed, tracking, medicine, command, and so on). The best in one field is rarely the best in another.

**People**

| Tier | How many | Default |
|---|---|---|
| Ordinary | Most people | Anyone unnamed. Average at their job. Gets tired, scared, confused, and makes normal mistakes. |
| Trained | Many in any sizable place | A professional doing their job well. |
| Skilled | A few per organization | Clearly above most professionals. Has a name in their unit. |
| Elite | A few per region or nation | Known by name in their field. Assigned only to the biggest problems. |
| Peak | A handful in the world, or one | Almost never where the story is, unless the story is about them. |

**Means**

| Tier | How many | Default |
|---|---|---|
| Common | Everywhere | Anyone has it at hand. |
| Standard | Issued to a profession | On hand for that profession, not for others. |
| Specialized | A few per unit or organization | Must be requested. Arrives after a delay. |
| Rare | A few per region | Controlled by a high authority or a very rich owner. Needs a decision and a long delay. |
| Unique | One | It is where it is. Getting it is a story of its own. |

`means.md` sets the response times for each tier in this story's setting, because they depend on the setting: a city or the wild, the technology, the distances, who is in charge.

## Rules

1. **Default to ordinary.** Any unnamed person is ordinary for their job. Any unnamed place has common means. A higher tier needs a reason written in `means.md`.
2. **Presence needs a chain.** Anyone Skilled or higher, and anything Specialized or rarer, needs a reason to be in this place at this time. Valid reasons:
   - It was already here, and the listener could have known that.
   - Someone called it, and the travel and setup time has passed.
   - It followed a trail that exists in the story.

   The timeline writes the chain down.
3. **Coincidence is not a chain.** A rare person or thing that happens to be nearby is not allowed, whether it helps the hero or hurts him. A coincidence may start a story or a thread. It never solves a scene and never raises its danger.
4. **Count the delay from the decision.** Before anyone calls for help, someone must notice the problem, believe it, report it, and get approval. Each step takes time. Then the thing must be prepared and must travel. Use the response times in `means.md`.
5. **Money and rank shorten the wait. They do not remove it.** They buy access and speed. The thing still has to be found, prepared, crewed or fueled, and moved, and its owner must agree.
6. **Escalation is earned.** A response matches what the other side knows and believes, not what the writer knows. A small event gets a small, ordinary response. A bigger response comes only after the threat is seen, reported and believed, and after the delay. Each step up is a decision by someone with a reason, and it costs them something.
7. **Rare means have limits and owners.** Each one has a range, fuel or stamina, a crew, upkeep, conditions it cannot work in, and a legal or political cost. Its owner wants it back. People use it carefully and pull it back when the risk gets high. Losing one hurts, and the loss is remembered.
8. **Elite people have their own lives.** They are busy elsewhere, cost a lot, answer to someone, and have their own priorities (`characters.md`). They come for the biggest problems, not for every problem. When one appears, it matters because it is rare.
9. **Counts stay true.** If `means.md` says there are a few, there are a few. Anything destroyed, used up, captured, or busy elsewhere is gone from the count until it is replaced, and replacement takes time.
10. **The rules apply to every side.** The hero's allies also lack the exact tool they need, and they also wait. Working with what is at hand, improvising and waiting make good scenes.
11. **What is set up stays set up.** Something that was called arrives when the delay is up, even when that is bad for the hero. A means that exists does not vanish when it becomes inconvenient.
12. **The delay is a tension source.** Racing an arrival, holding out until help comes, and what ordinary people do while they wait are all real tension (see "arriving in time" in `craft.md`).

## Keeping it behind the scenes

- **No narration of the system.** The narrator never states a tier, a count or a rarity to explain why something is or is not there.
- **Show it instead:**
  - calls and orders that take time
  - ordinary people doing their ordinary best
  - improvised substitutes for the thing nobody has
  - care with costly things, and the cost when one is lost
  - people reacting to a rare person or thing the way people in that world would
- **Characters talk the way real people do.** They can mention a delay, a price or a shortage when they would really say it in the moment. They never explain the system for the listener's benefit.
- **Knowledge follows the knowledge rules.** A character who knows how rare something is acts on it. A character who does not know does not.

## How the pipeline uses this

- **Start a story:** draft `means.md` from the world source:
  - the baseline for ordinary people and places in the setting
  - the notable people and means, with tier, owner, location, count and limits
  - the response times for this setting

  Tag every line `[user]`, `[guide]`, `[canon]` or `[invented]`. Ask the user only about facts a scene depends on that nobody has given.
- **Plan:** for each scene, list every Skilled-or-higher person and every Specialized-or-rarer means in play, with its chain. If the plot needs a convenient arrival, change the plan: make the arrival slower, the means weaker, or have the people make do.
- **Timeline:** the "Means in play" section of `templates/timeline.md`.
- **Writer brief:** only the plain facts for this chapter (who is ordinary, what each side has on hand, what arrives and at about what point). Never the tiers or the counts.
- **Checker:** checks every rare arrival against its chain and the response times, and flags narration that exposes the system.
- **After the chapter:** update counts, locations, damage, what was called, and what is still on its way.
