# Engine notes

Only the facts that change the math in SKILL.md. Check the engine's own docs when a version matters.

| | Up axis | Units | Primitive origin | Forward |
|---|---|---|---|---|
| Roblox | +Y | studs (avatar about 5-6.5 studs tall) | center of the part | a part's front is -Z (`LookVector`) |
| Three.js | +Y | unitless, meters by convention | `BoxGeometry` centered | cameras look down -Z |
| Godot 4 | +Y | meters | `BoxMesh` centered | -Z for cameras and nodes; imported models face +Z |
| Blender (Python) | +Z | scene units (display scale does not change stored values) | wherever the object origin is; `primitive_cube_add` makes a 2-unit cube centered on its location | -Y is "front" in the default view |
| Unity | +Y | meters | primitives centered | +Z |

## Roblox

- Parts are center-origin; `Size` is full size, so half-size is `Size/2`. Position and rotate with `CFrame`;
  offsets go through the parent frame: `anchor.CFrame * CFrame.new(dx, dy, dz)`.
- Measure: `part.Size`, `part.CFrame`; a model's `GetBoundingBox()` (CFrame and size, oriented to the model's
  pivot, so a rotated model's box is rotated) and `GetExtentsSize()`. For world extents of rotated parts,
  compute from the corners.
- No depth bias exists, so only geometry offsets prevent z-fighting (0.05 studs).
- Cylinders lie along X: `Size = (length, diameter, diameter)`; stand one up with a 90 degree turn about Z.
- Everything else Roblox-specific (anchoring, collision flags, overlap queries, MCP tools) is in the
  `roblox-game` skill.

## Three.js

- Measure world bounds with `new Box3().setFromObject(obj, true)` (the second argument asks for the tight box);
  call `obj.updateWorldMatrix(true, false)` first if you just moved it. The result is world-axis-aligned, so it
  grows when the object rotates. `getSize`, `getCenter`, `intersectsBox`, `containsBox` are on `Box3`.
- Decals and overlays: set `material.polygonOffset = true` with negative `polygonOffsetFactor` and
  `polygonOffsetUnits` (for example -1, -1) to pull the overlay toward the camera. Keep the 0.05 rule for solids.
- Precision: a large far/near camera ratio makes z-fighting worse at distance; keep `near` as large as you can.

## Godot 4

- `VisualInstance3D.get_aabb()` is in the node's local space; transform it with `global_transform` for world
  bounds.
- Use the `Decal` node for projected decals instead of thin geometry; sorting offset controls overlap order.
- Imported scenes face +Z while `Vector3.FORWARD` is -Z: rotate imported props 180 degrees or account for it.

## Blender (bpy)

- `obj.bound_box` gives 8 corners in local space; multiply by `obj.matrix_world` for world corners.
  `obj.dimensions` is the world-scaled box size.
- After setting `location`, `rotation_euler` or `scale`, `matrix_world` is stale until
  `bpy.context.view_layer.update()` runs. Call it before measuring.
- Apply scale (`bpy.ops.object.transform_apply(scale=True)`) before exporting, or sizes drift in the target
  engine.
- Swap axes when exporting to a Y-up engine: Blender Z becomes Y.

## Stateless tool calls (any engine)

When each tool call runs in a fresh environment (Roblox Studio MCP, a Blender or Godot remote runner), start
every call the same way: find or create the root group by its exact name, read the anchor's real transform and
size, do one bounded phase, and print a compact summary (names, positions, sizes, counts) for the next call.
