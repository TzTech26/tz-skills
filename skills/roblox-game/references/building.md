# Building in Roblox

The engine-neutral rules (position math, overlaps, looks, verify loop) are in the `3d-building` skill. The core
is repeated here so this file stands alone; everything else is Roblox-specific.

## Core rules (short)

- Write a build sheet as a Luau table: root name, anchor CFrame, named dimensions, height stack, palette
  (integer RGB), part budget. Never type a world coordinate twice; derive from a neighbor with `top()`,
  `bottom()` and the anchor's CFrame (`anchor.CFrame * CFrame.new(dx, dy, dz)`).
- Parts are center-origin: "on top of B" is `top(B) + h/2`. Snap to a grid (0.05 or 0.25 studs).
- **Same-facing faces that overlap must be at least 0.05 studs apart.** Contact (one part resting on another)
  is fine. No interpenetration. Cutters overshoot by at least 0.05.
- One part helper (`scripts/BuildKit.luau`), named parts and groups, exemplar then clone, read back after
  every phase, `scripts/OverlapCheck.luau` after every phase, screenshots from at least four angles.
- **Effort bar** (`3d-building` sections 5b and 6): a target written first, at least three passes (blockout,
  detail, dressing), five written defects per screenshot, the rubric at 4+ in every row, a cold review by a
  fresh subagent, and `scripts/BuildStats.luau` without warnings. A checker at zero is a blockout, not done.

## Scale

Avatars are about 5 studs (classic) to 6.5 studs (realistic) tall; games can allow taller. Roblox publishes no
door or ceiling sizes. Defaults that worked: doors 4-5 wide by 8 high, corridors and paths 6+ wide, main
paths 10+, ceilings 12 for small rooms and 16+ for rooms that hold a group. Enclosed rooms read smaller than
their numbers; size up.

## Parts and flags

| Property | Rule |
|---|---|
| `Anchored` | true for everything static (an unanchored static part still costs physics every frame and can slide). Anchored parts need no welds. |
| `CanCollide` | false for small decor, trim on walls, glass panes players should not snag on. |
| `CanTouch` | false unless a script needs `Touched`. Connecting `Touched` on a CanTouch=false part errors. |
| `CanQuery` | only applies when CanCollide is false; false keeps decor out of raycasts and spatial queries. Interactive SurfaceGui parts need it true. |
| `CastShadow` | false for invisible triggers and glowing parts. |
| `Size` | 0.001 to 2048 per axis; physics treats under 0.05 as 0.05. Keep visible thin parts at 0.05+ anyway (z-fighting). |
| Surfaces | set `TopSurface`/`BottomSurface` to `Smooth`. The `SurfaceType` enum is deprecated for joining; surfaces are cosmetic only. |
| `Color` | set `Color` (exact Color3), not `BrickColor`, when the palette matters. |
| `Shape` | Block, Ball, Cylinder, Wedge, CornerWedge. A Cylinder's long axis is X: `Size = (length, d, d)`; stand it up with `CFrame.Angles(0, 0, math.rad(90))`. |

Set `Parent` last when creating instances (one replication instead of many). For many parts, build into a
detached Folder and parent it once (about 20x faster in a field measurement).

## Models, pivots, welds

- One `Model` per movable object, `Folder`s for organization. Move models with `PivotTo(cf)`; read with
  `GetPivot()`. `MoveTo` pushes a blocked model upward and drops rotation, so never use it for exact layouts.
- Set `PrimaryPart` on models held together by joints. `GetBoundingBox()` returns a CFrame and size oriented to
  the pivot; `GetExtentsSize()` the size only. `ScaleTo(n)` scales around the pivot.
- Build complex objects near the origin, then `PivotTo` them into place.
- Welds only matter for unanchored assemblies (doors that swing, vehicles, tools). `WeldConstraint` keeps the
  current offset; setting a welded part's `CFrame` moves the whole assembly, setting its `Position` re-forms
  the weld. Animated rigs use `Motor6D`.

## Unions, meshes and draw calls

Draw calls follow **unique** meshes and materials, not part count: about 20,800 identical Parts drew in about
31 calls, while the same build as about 331 unique meshes took about 295 (one measured case). So:

- Prefer plain Parts with shared materials. They batch well.
- Use CSG (`UnionAsync`/`SubtractAsync`) only for real recesses and curves (a sink basin, an arch). Do it in
  Studio, not at runtime. Wrap in `pcall`, check the result, set `UsePartColor = true`, re-apply color and
  material, copy the base's full CFrame, and destroy the cutters (leaked cutters are a common mess).
- Detailed art comes in as uploaded `MeshPart`s. `MeshId` cannot change at runtime; `RenderFidelity`
  Automatic is the default (full detail under 250 studs). `DoubleSided` for leaves and cards.
- **Collision for unions and meshes:** `CollisionFidelity` Default fills holes and doorways; use
  `PreciseConvexDecomposition` for walk-through openings, `Box` or `Hull` for decor. Often better: set the mesh
  `CanCollide = false` and add a few invisible box Parts as colliders, then walk every opening.

## Meshes from Blender

Use a mesh for curves, organic shapes, hero props and anything that would take 30+ parts
(`3d-building/references/blender.md`, `3d-building/scripts/blender_prop.py`). Roblox facts (create.roblox.com,
checked 2026-12-08):

- **Limits:** 20,000 triangles per mesh (Studio decimates anything over it, badly); at most 2,048 studs per
  axis; watertight, no zero-thickness faces. One UV set inside 0-1. Normal maps OpenGL (Y+), MikkTSpace.
- **Materials:** one material per MeshPart, so a 3-material prop imports as 3 MeshParts under a Model. Keep
  props at 1-3 materials. `SurfaceAppearance` (Color, Normal, Roughness, Metalness, Emissive mask) overrides
  `TextureID`; maps up to 1024 for props (512 is usually enough).
- **Formats:** the 3D Importer takes `.fbx`, `.gltf`, `.glb`, `.obj` (OBJ drops vertex colors). Open Cloud
  asset upload takes `.fbx`, `.gltf`, `.glb` (not `.obj`), up to 20 MB.
- **Scale:** author at 1 Blender unit = 1 stud with unit system None and export `.glb`. Guides disagree about
  importer scale (the official Blender page, the export-settings page and Studio's own import skill each say
  something different), so after inserting, measure `GetExtentsSize()` against the build sheet and `ScaleTo`
  once if it is off.
- **Importing without the UI:** Studio's MCP has an `rbx-import-asset` skill (load it with
  `get_roblox_skill`): upload through Open Cloud, poll the operation, `insert_asset`, then verify. Uploads are
  permanent and public assets go through moderation, so ask the user before the first upload and never
  re-upload to dodge a pending review. Imported models arrive unanchored, at an arbitrary position and often
  with default grey color; anchor, `PivotTo`, and re-apply colors (glTF colors are linear; convert to sRGB).
- **After import:** `RenderFidelity = Automatic` (Precise only for the one hero object), `CollisionFidelity`
  `Box` or `Hull` for decor or `CanCollide = false` plus invisible box colliders, `CastShadow` off for small
  props. Upload one mesh and clone it: identical meshes instance into one draw call, a whole map imported at
  once can give copies separate IDs.
- `EditableMesh` plus `AssetService:CreateMeshPartAsync` makes meshes with no upload, but they are capped and
  reportedly do not replicate; not for scenery.

## Materials

- Built-in materials first. Large surfaces in plain materials (`SmoothPlastic`, `Concrete`); textured ones
  (`Slate`, `Marble`, `Sandstone`) show tiling on surfaces over about 20 studs.
- `Neon` glows but lights nothing; add a light. Bright Neon blooms to white; use darker colors to keep the hue.
  Keep Neon areas small.
- `MaterialVariant`s only work as descendants of `MaterialService`; a part uses one by setting `Material` to
  the variant's `BaseMaterial` and `MaterialVariant` to its name. Texture maps need plugin security (set in
  Studio, not by game scripts). `MaterialService:SetBaseMaterialOverride` swaps a material globally.
  `Use2022Materials` is a Studio setting. Neon, Glass and ForceField cannot be overridden.
- Do not load third-party material or model assets without asking the user (show creator and ID). Store packs
  have shipped hidden scripts.

## Decals, textures, SurfaceGui

- `Decal` stretches one image over a face; `Texture` tiles (`StudsPerTileU/V`). Both sit on the part, so the
  part itself must not be coplanar with another same-facing face.
- `SurfaceGui` for signs and screens: `SizingMode = PixelsPerStud` keeps text density the same across sign
  sizes; `LightInfluence = 0` for a glowing screen. Buttons on it work only when the SurfaceGui lives in
  `PlayerGui` with `Adornee` set and the part has `CanQuery = true`.

## Terrain

Voxels are 4 studs. `FillBlock`, `FillBall`, `FillCylinder`, `FillWedge` overwrite what is there;
`FillBlock(cf, size, Enum.Material.Air)` carves space for a building. `ReadVoxels`/`WriteVoxels` need
resolution 4, grid-aligned regions, at most 4,194,304 voxels. Raycasts miss terrain written in the same frame:
wait a frame, then place on the hit. The visible smooth surface can sit 1-1.5 studs above the written
occupancy, so place by raycast, not by the number you wrote. Legacy cell methods are deprecated.

## Lighting

- `Lighting.Technology` is deprecated. Lighting is set in Studio with `LightingStyle` (Realistic or Soft) and
  `PrioritizeLightingQuality`; scripts cannot set them. Note the choice in the build sheet.
- Light `Range` is capped at 120 studs. Start dim: 32 PointLights at Brightness 1.5 blew out a room;
  Brightness 0.25-0.5 at Range 12-16 looked right (one case). Merge lights closer than about 2 studs.
- Indoors, `ClockTime` still tints the room; tune `Ambient` and one `ColorCorrectionEffect` instead.
  `EnvironmentDiffuseScale` and `EnvironmentSpecularScale` default to 0, which makes metal flat; raise them
  (0.5-1) and lower `Ambient`/`OutdoorAmbient`.
- `Atmosphere` (Density, Haze, Glare) for depth and to hide map edges; it replaces Fog. Post effects
  (`BloomEffect`, `ColorCorrectionEffect`, `DepthOfFieldEffect`, `SunRaysEffect`) go in Lighting for everyone or
  in the Camera for one player. Keep Bloom threshold high (0.9+) when Neon is present. Only the newest
  `ColorGradingEffect` applies.
- Check the scene at lowest and highest graphics quality.

## Streaming and budgets

- `StreamingEnabled` and the streaming radii are set in Studio (defaults: target 1024, min 64), not by scripts.
  Streamed-out instances are nil on the client, so send IDs and resolve on arrival; mark critical models
  `ModelStreamingMode = Persistent` (Studio or a server Script). Streaming does not fix too many instances.
- Budgets as design targets, then measure: about 5,000 visible parts for a mobile-safe scene, a few hundred per
  building, about 500 per hero model. Invisible collider parts still cost memory (about 3.3 KB each). Unique
  meshes, unique materials, transparency and colliding parts cost more than plain anchored Parts.

## Placement patterns

**Tycoon pads.** Each plot is a Model with a PrimaryPart and a `Pads` folder; a pad's name is the building ID
and its CFrame is that building's anchor. On purchase (server): debounce per player, check plot ownership and
cost, clone the template from ServerStorage, `PivotTo(pad.CFrame)`, hide the pad, show the next pads. Space plots
so streaming loads only nearby ones.

**Free grid placement** (housing, build mode):

1. Client: raycast from the mouse or touch, convert the hit to plot-local space
   (`plot.CFrame:PointToObjectSpace(hit)`), snap to whole cells, rotate in 90 degree steps, show a ghost model
   (transparent, CanCollide/CanQuery false) tinted red or green.
2. Client sends only integers: item ID, cell X, cell Z, rotation 0-3.
3. Server validates: player owns this plot; values are integers in range; the item is owned or affordable;
   every cell the item covers is free in the server's own occupancy table (not a spatial query of client-moved
   parts); rate limit.
4. Server clones the item, `PivotTo(plot.CFrame * CFrame.new(cellCenter) * CFrame.Angles(0, rot * math.pi/2, 0))`,
   marks the cells taken, and saves the layout as data (item ID, cell, rotation), never as instances.

## Checking a build

`scripts/OverlapCheck.luau` (paste whole into `execute_luau`, set `ROOT_NAME`):

- **Overlap:** shrinks each part by 0.01 studs per side and runs `WorldRoot:GetPartsInPart` (true geometry), so
  touching parts pass and anything sunk deeper than 0.01 is reported. `GetPartBoundsInBox` alone would report
  false hits for rotated, round and mesh parts, since it tests bounding boxes.
- **Coplanar:** for block parts, any two faces of different parts that point the same way, overlap in 2D and
  are less than 0.05 apart. Round and mesh parts are counted as not checked.
- Uses `OverlapParams.BruteForceAllSlow` so decor with CanQuery off is still checked (edit-time only, never in
  live code). Skips `Terrain`, fully transparent parts, and parts with attribute `OverlapOk = true` (use it for
  deliberate cases and say why in the build sheet).
- `SELF_TEST = true` plants one overlap and one coplanar pair far above the scene, asserts both are caught and
  that a clean contact is not, then removes them. Run it once per session before trusting a zero.

`scripts/BuildStats.luau` (read-only; set `ROOT_NAME`) reports plain faces (any block face of 64+ sq studs with
nothing on or in front of it), color and material counts, lights against neon parts, Precise meshes, and a
missing Atmosphere. Run it with the screenshots each pass; clear every `WARN` or write why it stays.

## Lessons from test builds

Add a rule here each time a build or screenshot review finds a problem.

From the server-room test (Studio, 2026-12-01; 176 parts, checker 0/0 after fixes):

- **The Baseplate template has a `SpawnLocation` at the origin** (12x1x12, white with a decal). A room built
  there overlapped it 33 times. Before building, run `GetPartBoundsInBox` over the planned bounds (exclude your
  root and Terrain) and move, resize or restyle what you find. A spawn inside a room: a thin pad (about
  5x0.2x5) resting on the floor, decal removed, colored to the palette.
- **Parts thinner than 0.05 count as 0.05 thick** in `GetPartsInPart`, as in physics. A 0.02 part resting on a
  surface is reported as an overlap. Keep visible parts at least 0.05 thick (it also satisfies the 0.05 face
  gap).
- `OverlapParams.BruteForceAllSlow` and `ExcludeInstances` both work in Edit (checked in Studio).
- Rack-like props need a back (door panel and handle); the rear view showed bare black slabs.
- Baseboards: split each wall's run around anything standing against it, using that object's bounds.
- Build each phase as an idempotent call (destroy and rebuild its own group), so a fix re-runs only that phase.
