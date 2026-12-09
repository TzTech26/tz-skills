---
name: 3d-building
description: "Place and build 3D objects from code when you cannot see the scene: rooms, buildings, props, maps, levels. Engine-neutral rules for position math (derive every position from a neighbor, named layer heights, grid snapping), avoiding overlaps and z-fighting (no two same-facing faces closer than 0.05 units), structure (one part helper, named groups, pivots, clone with variation), looks (fixed palette, scale from a person and a door, silhouette first, lighting, detail budget), an effort bar (three passes, written defects, a scored rubric, a cold review by a fresh agent), detailed meshes from headless Blender (script included), and a build-measure-screenshot-fix loop. Works for Roblox, Three.js, Godot, Blender Python, Unity or any engine; engine notes are in references/engines.md. Use when asked to build, model, place, lay out or fix 3D geometry from scripts, or when a build has gaps, overlaps, flicker, floating or sunken parts, or looks blocky, empty or low-effort."
---

# Building 3D from code

You place objects by numbers and cannot see them until you take a picture. Almost every bad build comes from
one of four mistakes: a coordinate typed from memory, two faces on the same plane, parts that do not touch what
they should rest on, or a scene judged without looking at it. The rules below prevent each one.

Engine specifics (axes, units, origins, how to measure bounds, depth-bias tools) are in `references/engines.md`.
Meshes from Blender (curves, organic shapes, hero props) are in `references/blender.md`, with a runnable
`scripts/blender_prop.py`.
Read the section for your engine before the first build call. Nothing in this file is tied to one engine.

## 1. Plan before code

Write a short build sheet first. Keep it in the script as a table, not in chat:

- **Root name** and **anchor**: one named group per object, room or zone, built around one anchor point.
- **Dimensions**: every size and offset as a named constant (`WALL_T`, `FLOOR_T`, `ROOM_W`, `DOOR_H`). No
  number appears twice; a number used once still gets a name if anyone will ask what it means.
- **Height stack**: the named layers from the ground up (see 2.3). Anything tiered (shelves, floors, roofs,
  fountains) gets its stack written before any part exists.
- **Palette and materials** (section 4) and the **scale reference** (person height, door size).
- **Part budget** for the whole build and per repeated object.
- **Site check**: what already occupies the planned bounds (spawn points, ground, older builds). Clear or move
  it before the first part.

If the components, rough size, or what moves are unknown, ask one concrete question before building.

## 2. Position math

### 2.1 Never type a world coordinate twice

Each position is computed from something already placed: the anchor, or a neighbor's position and size. If
you catch yourself writing `y = 7.5` because "the shelf was at 7.5", read the shelf back from the scene instead.

### 2.2 Know the origin

Find out where the primitive's origin is (see `references/engines.md`):

| Origin | "Sits on top of B" | "Flush against B's +X side" |
|---|---|---|
| Center (Roblox parts, Three.js `BoxGeometry`, Godot `BoxMesh`) | `y = top(B) + h/2` | `x = right(B) + w/2` |
| Corner / base (many imported meshes, some editors) | `y = top(B)` | `x = right(B)` |

Write three helpers once and use them everywhere: `top(p) = p.y + p.h/2`, `bottom(p) = p.y - p.h/2`, and the
same pair per axis. For a rotated object, apply the offset in the parent's local frame (`parentFrame * offset`),
never by adding world numbers.

### 2.3 Build bottom-up with named heights

Chain heights from the ground: `groundTop -> floorTop -> legTop -> seatTop -> backTop`. Each value is the one
below plus a named thickness. Leg length is computed from the gap it fills (`seatBottom - floorTop`), never a
fixed number, or it will poke through or float.

Keep a table of layer heights for the scene (`GROUND`, `FLOOR`, `COUNTER`, `SHELF_1`...). Two different flat
surfaces should not share a height unless they are meant to be one surface; if they touch, one rests on the
other (section 3).

### 2.4 Snap to a grid

Snap sizes and offsets to a coarse grid (0.05, 0.125, 0.25 or 0.5 units, pick one per build). Values like 0.333
or 1.17 add up into hairline gaps you cannot see in a number but will see in a render.

### 2.5 Openings and trim come from the opening

A window sill takes its height from the opening's bottom and its depth from the wall's face, not from the
wall's center. Build walls with openings as spans around the opening (left span, right span, piece below,
piece above) instead of cutting holes; it needs no boolean operations and never leaves slivers.

## 3. Overlaps and z-fighting

**Z-fighting** happens when two faces point the same way, lie in (nearly) the same plane, and overlap as seen
from the camera. The renderer cannot decide which is in front and they flicker.

Rules:

1. **Same-facing faces that overlap must be at least 0.05 units apart** along their normal (0.05 studs in Roblox,
   about 1-2 mm at 1 unit = 1 m). 0.01 still flickered at distance or under level-of-detail in field tests.
   This covers a door flush with its frame, a sign flush with a wall, a rug on a floor, a floor inside a slab.
2. **Contact is fine.** A part resting on another (its bottom on the other's top) puts two faces together with
   opposite normals; they are hidden and do not flicker. Mount trim, signs and decals on the surface, and make
   sure their front face ends up at least 0.05 in front of the surface they cover.
3. **No interpenetration** unless the part is tagged as intended (for example an embedded post). A part sunk into
   another is either a sizing mistake or a hidden face fighting with a visible one.
4. **Boolean cutters overshoot.** A cutter that ends exactly on a face leaves a skin or a flicker. Make it pass at
   least 0.05 through every face it cuts (more is free).
5. **Side-by-side is fine.** Two wall pieces that meet edge to edge share a plane but do not overlap, so they do
   not flicker.
6. If the engine has a depth bias or projected decals (`references/engines.md`), use it for decals as well;
   do not rely on it instead of rule 1 for solid parts.

**Check after every build step**, not at the end: for every new part, test it against its neighbors for (a)
overlap volume above a small tolerance (0.01) and (b) any same-facing face pair closer than 0.05 that overlaps
in 2D. Bounding-box tests are a fine first filter; confirm with the real shape or an oriented-box test, because
an axis-aligned box of a rotated part is too big. A checker that reports zero is a requirement, not a nicety.

## 4. Structure

- **One create-part helper** sets every default the engine gets wrong (static/anchored, collision, material,
  color, name, parent) and takes size, frame, color and name. Never create raw parts beside it.
- **Name everything**: role plus number or side (`Wall_North`, `Rack2_Server07`). No default names. Folders/groups
  are plural (`Walls`, `Lights`).
- **Groups**: one root per build; a child group per subsystem (`Structure`, `Furniture`, `Lights`, `Decor`).
  Never dump parts flat into the scene root.
- **Pivots**: build complex objects near the origin, then move the finished group with its pivot. Precision
  drops far from the origin.
- **Exemplar, then clone**: build one good instance of a repeated object, check it, then clone it. Vary clones
  by scale, color and rotation from a seeded random generator so a rebuild gives the same scene. Quality of
  hand-built repeats falls off in the middle of a long build; clones do not.
- **Read back, do not remember**: after each step, print the real position and size of what you built and use
  those numbers in the next step. In stateless tool calls (each call starts empty) re-find the root by name at
  the top of every call and store anything that must survive as data on the objects (attributes, metadata).

## 5. Looks

- **Scale reference first.** Everything is sized from a person (Roblox avatar about 5-6.5 studs; real world
  1.75 m). Doors about 1.4x person height and wide enough for two shoulders; corridors and paths at least 1.2x
  person height wide, main paths about 2x; ceilings about 2x person height for small rooms and 3x for rooms
  that hold a group. Enclosed rooms feel smaller than their numbers; size them up.
- **Fixed palette.** 4-6 named roles (wall, floor, trim, accent, metal, glow) with exact integer RGB, written
  in the build sheet. No near-white (all channels above about 225) on large areas; it blows out. Pastels need a
  dark anchor color. One emissive accent, on small areas only.
- **Materials.** Large surfaces get a plain, low-detail material; texture lives on small surfaces, where tiling
  is not obvious. Metal needs environment reflections to read as metal.
- **Silhouette first, then detail.** Block out the main masses and check the shape from a distance before
  adding detail. Then give each prop the minimum shapes that make it readable (a server is a box, a bezel, a
  status light and vents; a single box is not a server). Tilted parts often read better than extra parts.
- **Trim and bevel.** Edges catch the eye: a thin trim strip at floor and ceiling lines, frames around openings,
  a slightly smaller top on a box (a lip) all add depth for few parts. Keep trim thickness a named constant.
- **Lighting.** One key light direction plus soft fill beats many bright lights. Put a light where a fixture
  is; an emissive part alone usually lights nothing. Start dim and raise; bright scenes plus bloom plus glowing
  parts wash out.
- **Detail budget.** Decide a part count per object and per scene before building and spend it where the player
  looks (eye level, near the entrance). More parts is not better quality.

## 5b. The effort bar

A build that only passes the checker is a blockout, not a deliverable. Code-built scenes fail by looking
placed: plain boxes, one material, flat light, nothing that says who uses the place. Before calling anything
done:

- **Have a target.** Before building, write three to five lines on what the finished thing looks like (or find
  two or three reference images and say what you take from each: shape, palette, the one detail). Judge the
  screenshots against that target, not against "it has no errors".
- **At least three passes:** blockout (masses and scale), detail (bevels, trim, panels, handles, seams,
  supports, layered edges), dressing (props that tell a story: wear, clutter where hands go, signage, light
  fixtures with real lights). Never stop after the blockout.
- **Detail density.** Every object the player can walk up to has at least three levels of shape: the mass, its
  parts (legs, frame, panels), and small parts (bolts, handles, lips, seams). A large surface (more than about
  4x a person's height in area) is broken by trim, panels, a change of material, or objects against it.
- **Variation.** Repeated objects differ in rotation, scale or color within a seeded range; at least two
  materials and three tones per object; no two neighbours identical.
- **Light and atmosphere are part of the build,** not a final toggle: a key direction, fill, real light
  sources at fixtures, and fog or atmosphere for depth (section 5).

### Parts or a mesh?

Build with primitives when the shape is boxy, the player edits or collides with it a lot, or it is large
architecture. Make a mesh (Blender, see `references/blender.md` and `scripts/blender_prop.py`) when any of
these hold:

- it has curves, bevels on many edges, organic or sculpted shape (vehicles, plants, statues, characters'
  props, furniture with turned legs, pipes with bends, rocks);
- it would take more than about 30 primitives to look right, or it is repeated many times (one mesh is one
  draw and one asset to clone);
- it is a hero object the camera sees close up (a shop counter, a boss, the thing on the thumbnail).

Do not fake a curve with dozens of tiny parts. Render the mesh in Blender first (the script writes a preview
PNG) and look at it before importing.

## 6. Verify loop

Repeat until the checks and the pictures both pass:

1. **Build** one bounded phase: skeleton (floor, walls, main masses), then detail, then dressing. Not all at once,
   and not one part per call.
2. **Measure**: dump names, world positions, sizes and the group's bounds. Check: nothing below the floor,
   nothing floating (every part rests on, hangs from or is fixed to something), everything inside the planned
   bounds, totals within budget, no leftover helper or cutter objects.
3. **Check overlaps and coplanar faces** (section 3). Zero of each, or each exception named and justified.
4. **Look** from at least four angles: eye level from the entrance, a high three-quarter view, the opposite
   side (behind the main objects, not only across the room), and one close-up of the busiest detail. Add a top view for layouts. Describe what you see in each
   picture before deciding it is fine: proportions, gaps, floating or sunken parts, flicker patterns, color
   balance, lighting, readability of each prop.
5. **Critique in writing.** For each picture, list at least five specific defects (what, where, why it reads
   wrong), then score the rubric below. "Looks good" is not a review. If you cannot find five, look at the
   picture again at the edges and the background.
6. **Fix** the worst defects first, the smallest set of parts that explains each, then re-run steps 2-5. One
   hypothesis per fix. If fixing one thing breaks a constraint, ask instead of silently breaking it.
7. **Cold review before "done".** When a subagent tool is available, give a fresh reviewer only the target
   description and the screenshots (not your build log or reasoning) and ask for the ten worst problems. Fix
   what it finds. The builder grades its own work too kindly; a reviewer that did not build it does not.

| Rubric (score 1-5) | 5 means |
|---|---|
| Silhouette | Each main object is recognisable as a black shape from the high view |
| Scale | Doors, steps, seats and paths fit a person; nothing looks toy-sized or giant by accident |
| Detail density | The three shape levels on everything near the player; no plain large surface |
| Material and color | Palette held; at least two materials per object; values separate foreground from background |
| Light | A clear key direction, readable shadows, light from fixtures, no blown-out or muddy areas |
| Story | You can tell what the place is for and who uses it without a label |
| Craft | Zero overlaps and coplanar faces, nothing floating or sunken, edges meet cleanly |

Done means every row scores 4 or more and the defect list holds only things you chose to leave (each with a
reason).

A picture can lie (a minimized or covered window renders black or stale), so never conclude something is
missing from one picture alone. Never call a scene done from counts or a checker alone either.

## 7. Lessons from test builds

Each rule here came from a real build that went wrong. Add new ones as you find them.

- **Clear the site first.** A test room built at the origin landed on the template's spawn pad and produced 33
  overlaps. Before building, query the planned bounds for objects that are not yours, then move them, restyle
  them, or pick another spot.
- **Template objects bring their own look.** The default spawn pad (white with a black emblem) was the
  brightest thing in a dark room. Restyle anything the scene already had to the palette.
- **Visible parts at least 0.05 thick.** Some engines (Roblox among them) treat thinner parts as 0.05 thick
  for physics and overlap queries, so a 0.02 rug resting on a floor reports as an overlap. A part resting on a
  surface also needs its top face 0.05 above that surface (rule 3.1), which the same thickness gives.
- **Detail every side the camera can reach.** Racks with detailed fronts looked like black monoliths from the
  back aisle. Give backs and sides a minimum of detail (a door panel, a handle) and include a view from behind
  in the verify pictures.
- **Big plain floors look empty.** Break them with a few functional pieces (tiles, mats, markings) rather than
  a busy material.
- **Trim splits around what stands against the wall.** Derive each baseboard segment from the bounds of the
  objects in front of the wall (doors, cabinets), not from the wall length.
