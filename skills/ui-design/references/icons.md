# Game icons, badges, thumbnails and the game description

These images are seen small, beside many others. Specs are from create.roblox.com (checked 2026-12-08). The steps
come from one game: the owner rejected the first set and liked the second (2026-12-09). There is no click data, so
do not promise more clicks. Reuse the method, not the look: each game gets its own colors, font, pose and layout.

## Specs (Roblox)

| Asset | Upload | Seen at | Crop and covers |
|---|---|---|---|
| Game icon | square, 512x512 (non-square is rejected), PNG | about 150 px, down to 50 | Shown in Search, Discover, Continue, Favorites, Sponsored. No safe area is documented: keep the face or main object inside a centered 80%. |
| Thumbnail | 16:9, 1920x1080, up to 10 images or videos, under 3 MB for Home | at most 768x432, often 384x216 | Home Recommendations shows the first thumbnail (since 2024). Player count and other metadata cover the bottom strip. |
| Badge | 512x512 | 150 px at most, smaller in lists | Cropped to a circle. 5 free per game per day, then 100 Robux each. |
| Game pass, developer product | 512x512 or smaller, JPG/PNG/BMP | 150 and 420 px | Cropped to a circle. |

- Since 2026-10-19 a game needs at least one **custom** thumbnail to be recommended on Home; the auto-made one
  (Studio's camera at last publish) does not count.
- **Thumbnail Personalization** is Roblox's A/B test: activate 2-5 home thumbnails; a bandit gives each player
  group the winner. Metric: qualified play-through rate (qualified plays / home impressions). Leave a test at
  least 7 days; make the variants differ a lot (different mechanic or mood), not in color only. There is no icon
  test.
- **Policy:** images must show the real game. No promises or deals ("FREE", "50% OFF", "#1", free Robux), no
  other games' characters or art, no Roblox logo (no official rule; leave it out). Misleading or copied
  images get the game less visibility. Videos: no footage that looks better than the game, no real-life footage,
  no voice-over.

## Thumbnails and the game icon, in order

### 1. References

Open Roblox Home (16:9 tiles) and the search page for the genre. Write down what 5-10 strong tiles share:
distance to the character, pose, background, number of words, lettering. Take the principles, copy no art.
Reason: the rejected set was designed without this, and it looked like a screenshot with a caption.

### 2. Idea

- **One line per image: what the player gets to feel or do.** "A room drops out from under the crowd and you
  watch from the safe side" works. "Party game" does not. Show that line with one subject.
- **Make 3-5 thumbnails with different ideas,** for example the mechanic, the rule, the social moment, the payoff.
  Reason: Thumbnail Personalization needs variants that differ. Keep type and color language the same across
  the set so it reads as one game.
- **The icon is its own picture,** not a crop of a thumbnail. Reason: a crowd that works at 384 px is one dark blob
  at 150 px. Use one subject and at most two separate, simple shapes behind it.
- **Words:** none in the icon (unreadable at 50 px; a short logo is the one exception). Zero to three in a
  thumbnail, naming the idea; a comparison can have one short label per side.

### 3. Pose

Use `scripts/ThumbStage.luau`. It clones the player's avatar in a playtest, sets every joint by angle and sets
the face. Write your own `SHOT`, `POSES`, `FACE` and `OTHER_LOOK`; the values in the file are one example.

- **Hero faces the camera, limbs away from the body, a clear emotion.** Reason: at tile size only the silhouette
  and the face are left. A default run animation seen from the side or behind shows neither.
- **Other figures act toward the hero** (chase, reach, cheer). Reason: this tells the story without words.
- It supports R15 avatars only. For a monster, pet or vehicle, pose it yourself and give it the same two mask
  colors. For an object, a Blender render works too (`3d-building/scripts/blender_prop.py`).

### 4. Camera and light

- **Close, in front of the hero, below chest height, looking slightly up.** The hero fills about 55% of the
  height of a thumbnail. Reason: the rejected heroes filled about 35% and were lost at 384 px. In the icon the
  head and arms fill the square; legs and hands may reach the edge.
- **Off center in a thumbnail,** to leave one clear area for the words.
- **Field of view about 45-55, tilted about 5 degrees,** if the idea has speed or danger. Keep it level for a calm
  game. Reason: tilt reads as motion.
- **Sun behind the camera and to one side.** The script finds it. Reason: a backlit face is a dark patch.
- **Capture at exactly 1920x1080.** The setup and cleanup code is at the top of the script.

### 5. Mask

Run `STEP = "stage"` and capture. Run `STEP = "mask"` and capture again without moving anything. The second image
has the hero in magenta and the others in green. Reason: it cuts the figures out exactly, so they can get
outlines, stand in front of words and keep their colors.

Take captures one at a time (parallel ones timed out). Claude Code saves each `screen_capture` as a JPG and prints
its path: copy both next to your compose script. Another session in the same Studio can stop your playtest.

### 6. Compose

`scripts/thumb-compose.mjs` (Node plus Chrome or Edge) has the functions and one short `example`. Copy the
example's shape into a script beside the captures and keep that script: a fix is then a rerun.

- **Order:** background, speed lines, others, words, hero. Reason: the hero stays in front and may overlap a word.
- **Outlines:** hero 7-8 px solid at 1920 wide, others 5-6 px in a second color plus a 20-26 px glow, icon about
  8 px at 512. Reason: a Roblox `Highlight` outline is 1-2 px and disappears at tile size. Keep the hero's own
  glow to about 10 px, or it washes out dark figures beside it.
- **Lettering:** a heavy display font that fits the game. Roblox Studio ships many in `content/fonts`; check the
  license of any other. Capitals at least about 120 px tall at 1920. Reason: that is 24 px on a 384 px tile; the
  rejected set had 60 px letters in a plain UI font, 12 px on the tile. Give it a thick dark slab, a colored side
  and a gradient face (`word` does this), and one key word in a second color. Tilt it if the camera is tilted.
- **Keep words off the bottom strip** (metadata covers it) and off faces. Check what each word hides.
- **Background:** simple, and different in brightness from the hero, not only in hue. Speed lines only for speed,
  faint, starting away from the hero (strong ones look like cracks).
- **Recoloring (`grade`) is a risk, not a default.** Reason: policy wants images that show the real game. Tell the
  user when a color in the image is not in the game.

### 7. Check at small size

1. Build the sheet: `node scripts/icon-sheet.mjs sheet.html --icon icon.png --thumb t1.jpg t2.jpg --badge b1.png`.
   Screenshot it. It shows real display sizes and crops, blur and grayscale, and marks wrong pixel sizes.
2. Judge only from the sheet. Write the answers: what is the subject at 50 px (icon), 256 px (thumbnail) or 40 px
   (badge)? Can you read every word at 256 px? Does the blurred copy keep a clear shape? Does grayscale still
   separate the subject? Can you tell any two badges apart?
3. Put the icon and first thumbnail among the tiles from step 1. Do they hold up beside them?
4. Fix and rerun until each answer is yes. Then show the user. Uploads are public and moderated: ask first.

### 8. Game description

Write one with every thumbnail set, without being asked, and give it as plain text ready to paste. Reason: it goes
on the same game page, and step 2 already found what to say.

- **Open with the core of the game,** in one or two short sentences: its main rule if that is unusual, else what you
  do. Not a side feature or an event. The owner kept this one: "Every run you make comes back as a shadow. Touch
  one, and you go back to the start." Reason: Roblox asks for a summary first, and a player knows the game from it.
- **Then what the opening did not say:** what else you do and what you aim for, in one or two sentences. If the
  opening said it all, skip this part. Use the words people search for (obby, tycoon, racing) where they fit.
- **Most descriptions end there, with no feature list.** Do not list counts ("8 tracks", "20 cars", "12 players per
  race"). Reason: the owner dislikes it; it reads like a spec sheet and gives no reason to play. If a feature
  matters, put it in a sentence above.
- **Add a short list only when its lines together show something the sentences do not,** such as why to come back.
  The owner liked "A new level every day", "A boss level every 7th level", "Leaderboards for every level" because it
  showed a daily cycle. In a list, a mode is its name only; "where your shadows never stop" told players nothing.
- **Check each feature in the game** (scripts, menus, level list), not in the plan. Reason: text that does not match
  the game gets it recommended less.
- **No repeated keywords, other games' names, or Robux and giveaway lines.** Reason: Roblox shows such games less
  (create.roblox.com, checked 2026-12-10).
- **Last pass, opening included:** cover each short sentence and each ending after a comma. If no fact is lost, or
  another line already says it, delete it. Mood lines ("Storms are coming.") go. Keep an ending that helps someone
  play ("so plan your route").

## Badges, passes and products

- **A family, not a template.** Share the rendering style, light direction, stroke weight and palette; give each
  badge its own main object, silhouette and dominant hue so each reads alone at 40 px. Never one frame with a
  different word inside.
- **No badge name inside the image.** Roblox prints the name beside it; at 150 px the text is unreadable
  anyway.
- **Nothing at the edge.** The circle crop cuts corners, and rings, dots or borders at the rim turn into noise
  at small sizes and steal space from the subject. Let the subject fill the circle.
- **Rarity or tier by shape and color,** for example bronze, silver and gold rims, or a bigger, brighter
  subject for rarer badges.
- **Passes and products show what you get** (the item, the power, the pet), not a coin or a generic star.
- **Flat vector or HTML art** is only for small in-game icons (currency, buttons), not for the game icon or
  thumbnails. Reason: a flat symbol reads as an app, not a game.

## Common mistakes

| Seen | Fix |
|---|---|
| Plain screenshot: far camera, hero from behind, default animation | Steps 3 and 4 |
| Caption in a UI font, flat and thin | Step 6, lettering |
| Clothes or skin color missing on a posed clone | Keep the clone's Humanoid |
| Rings or specks around a figure | Bits of mask: `k.despeckle(fig, 0.2)` drops shapes under 20% of the biggest |
| Crowd is one dark blob | Fewer figures, with gaps between the silhouettes |
| A dark banner behind the text | Delete it; the slab behind the letters does that job |
| Every badge uses one frame with a different word | One style, different subject, silhouette and hue |
| Flat clip-art icon with thick black outlines | Shaded render of the game's real character or object |
