# Game icons, badges and thumbnails

These images sell the game before anyone plays it, and they are seen small. Every rule below follows from two
facts: players decide in about a second from a tile, and the tile is tiny. Specs are from create.roblox.com
(checked 2026-12-08); design advice beyond the specs is community practice and is marked as such where it
matters.

## Specs (Roblox)

| Asset | Upload | Seen at | Crop and covers |
|---|---|---|---|
| Game icon | square, 512x512 (non-square is rejected), PNG | about 150 px, down to 50 | Shown in Search, Discover, Continue, Favorites, Sponsored. No safe area is documented: keep the subject inside a centered 80%. |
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

## The one-second test

Before designing, write one line: **the fantasy** (what the player gets to feel or do). Every image shows that
line with one subject. "A room drops out from under the crowd and you watch from the safe side" is a fantasy.
"Party game" is not.

## Game icon

- **One subject, close.** One character or object filling 60-80% of the square, on a simple background. A face
  with a strong, readable emotion (shock, glee, fear) beats a neutral one (community practice, widely
  repeated).
- **No text,** or at most the game's short logo, large. Words at 150 px are unreadable noise. Never a cropped
  screenshot.
- **Contrast with the tiles around it:** Roblox's UI is cool and dark or white; warm, saturated subjects stand
  out. Separate subject from background by value (light against dark), not only hue.
- **Lit and shaded,** not flat clip-art: a key light, a rim light behind the subject, a soft shadow. A posed
  render (Studio or Blender) of the game's real character or hero object reads as a game; a flat vector symbol
  reads as an app.
- **Thick strokes, few shapes, no fine detail.** Anything under about 4 px at 512 disappears at 150.

## Thumbnails

- **Show the moment,** not the map: the mechanic at its peak (the floor dropping, the reveal, the win), one
  focal point, about five elements at most. The camera is close enough that characters are big (the main one
  fills about 40% of the height; a guideline, not a rule).
- **Stage it, do not just screenshot it:** pose the characters (R15 and the Animation Editor; expressions with
  `FaceControls`), light it (key, fill, a strong rim; `ColorCorrection` for contrast and saturation), lower the
  camera's field of view for a portrait feel, and hide name tags and UI. Then capture.
- **Text:** zero to three large words that name a mechanic or update ("MINORITY WINS"), at least about 40 px
  tall at 1920 wide, kept off the bottom strip. No paragraphs, no banners that cover a third of the frame.
- **Make 3-5 that differ** (the mechanic, the social moment, the payoff) and turn on Thumbnail
  Personalization. Update them when the game updates.
- **Branding stays consistent,** not identical: the same type and color language across the set, different
  compositions.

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

## Making them

Pick the route that shows the real game best:

1. **Studio render** (default for thumbnails): a staged scene in a separate place or far from the map, with
   the game's real assets and avatars. Capture with `screen_capture`; for exact sizes use a Device Simulator
   custom device at the target resolution. `Highlight` gives clean outlines (up to 255 per scene).
2. **Blender render** (best for icons and badges of objects): import or rebuild the subject, three-point area
   lighting, 50-85 mm lens, render at exactly 512x512 or 1920x1080 (`3d-building/scripts/blender_prop.py`'s
   preview setup is a starting point; EEVEE is fast, Cycles has better bounce light).
3. **Vector or HTML** (only for flat UI-style icons such as small in-game currency or button icons): SVG or
   HTML/CSS, screenshotted at the exact size. Not for the game icon or thumbnails.

Compose text and export at the exact pixel size. Keep the layered source (scene file, Blender file or SVG) next
to the export so a fix is a re-render, not a repaint.

## Check

1. Build a contact sheet: `node scripts/icon-sheet.mjs sheet.html --icon icon.png --badge b1.png b2.png
   --thumb t1.png t2.png` and screenshot it. It shows each image at its real display sizes, with the platform's
   crop, on dark and light, blurred and in grayscale, and the set side by side, and it marks wrong pixel sizes.
2. Judge only from the sheet. For each image answer in writing: what is the subject at 50 px (icon) or 40 px
   (badge)? Does the blurred copy still show a clear shape? Does the grayscale copy still separate subject from
   background? Can you tell any two badges apart without reading?
3. For the game icon and first thumbnail, also place them among 8-10 current front-page tiles (screenshot
   Roblox's Home or Search) and check that they stand out.
4. Fix and re-render until each answer is yes. Then upload; uploads are moderated, so ask the user first.

## Common mistakes

| Mistake | Fix |
|---|---|
| Every badge uses one frame (same disc, same dotted ring) with a different word | One style, different subject, silhouette and hue per badge |
| Badge name written inside the badge | Delete it; the name is shown beside it |
| Decorative rings, bulbs or borders at the rim | Delete; let the subject fill the circle |
| Flat clip-art with thick black outlines | Shaded render, value contrast, a colored rim light |
| The same dark background on every asset | Pick a background per asset that contrasts with its subject |
| Thumbnail is a plain screenshot with flat light and tiny far-away avatars | Stage it: close camera, posed characters, key and rim light, color grade |
| A big text banner over the thumbnail | Zero to three large words, away from the bottom strip |
| Square icon made from a cropped screenshot with words | One character or object, close, no text |
| Judged at full size | Judge from the contact sheet at display sizes |
| One thumbnail only | 3-5 different ones with Thumbnail Personalization on |
| "FREE", "#1", "UPDATE 50% OFF" | Remove; against policy and it lowers visibility |

## Example review (a party game's first set, 2026-12-08)

Six badges shared one template: a navy disc, a ring of 32 yellow dots at the rim, a flat outlined symbol
filling about a third of the circle, and the badge name in yellow under it. On the contact sheet at 40 px they
were six identical dotted circles: the text was a smear, the dots were the loudest thing, and only the green
"Revive" badge differed. The icon was a crop of a gameplay screenshot with two words over it, unreadable at
50 px. The thumbnails had the right idea (the real mechanic, short captions) but flat lighting, small avatars
and a dark banner covering about a fifth of the frame. The fixes are the first eight rows of the table above.
