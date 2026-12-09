# Making meshes in Blender from code

Use Blender for anything section 5b of `SKILL.md` says should be a mesh: curves, many bevels, organic shapes,
hero props, or objects repeated many times. Blender runs without its window, so an agent can build, check,
render and export a model from one Python script.

## Find Blender

Look in this order and use the first that exists; if none, ask the user (do not download it yourself):

- `blender` on PATH
- Windows: `%ProgramFiles%\Blender Foundation\Blender <ver>\blender.exe`, a portable build such as
  `%LOCALAPPDATA%\Programs\BlenderPortable\blender-<ver>-windows-x64\blender.exe`, or Steam's
  `steamapps\common\Blender\blender.exe`
- macOS: `/Applications/Blender.app/Contents/MacOS/Blender`; Linux: `/usr/bin/blender`, `/snap/bin/blender`

Print `blender --version` once; API details below are for 4.2 to 5.2.

## Run

```
blender -b --factory-startup --python scripts/blender_prop.py -- out.glb --preview out.png --tris 4000
blender -b --factory-startup --python scripts/blender_prop.py -- --self-test
```

`-b` runs without a window, `--factory-startup` ignores the user's add-ons and preferences, and arguments after
`--` go to the script. Copy `scripts/blender_prop.py`, replace its `build()` with the new prop, keep the rest:
it joins the pieces, applies modifiers, decimates to the triangle budget, puts the origin at the bottom center,
renders a three-quarter preview with key, fill and rim light, exports, and prints one `PROP {json}` line (triangle
count, dimensions, materials, files).

## Model so it looks made

- **Units:** 1 Blender unit = 1 stud (Roblox) or 1 metre (most other engines). Scene unit system `None`.
- **Bevel every hard edge** (Bevel modifier, `limit_method = 'ANGLE'`, 2 segments, width about 2-5% of the
  part). Sharp-edged boxes are the main reason code-made props look like placeholders.
- **Build from real parts:** a chair is legs, rails, seat and back, each a beveled piece, not one box. Use
  Array for repeats (planks, rungs, bolts), Solidify for thin shells, Mirror for symmetric objects,
  Subdivision Surface plus a few support loops for soft forms.
- **Silhouette at the preview size.** If the 512 px preview does not read as the object, add shape, not color.
- **Materials:** a few named materials with base color, roughness and metal. Roblox gives each material its own
  MeshPart, so keep the count low (1-3 per prop). Vertex colors are an option for cheap variation.
- **Origin:** where the object should pivot (bottom center for floor props, back center for wall props).
  Apply rotation and scale before export (the script does).
- **Triangle budget:** set it before modelling (small prop 500-2,000, furniture 1,000-5,000, hero prop up to
  about 10,000). The script's decimation is a safety net; it costs shape, so model within the budget instead.

## Check before export

1. Read the `PROP` line: triangles under budget, dimensions what the build sheet says.
2. Look at the preview PNG and describe it: silhouette, bevels catching light, proportions against the scale
   reference, nothing missing on the far side (render a second view if the back matters).
3. No zero-thickness faces, no holes, no flipped normals (look for black patches in the preview).

## Export

- **glTF binary (`.glb`)** is the default: `export_scene.gltf(export_format='GLB', use_selection=True,
  export_apply=True, export_yup=True)`. Do not enable Draco compression.
- **FBX** when the target asks for it: `export_scene.fbx(use_selection=True,
  apply_scale_options='FBX_SCALE_UNITS', axis_forward='-Z', axis_up='Y')`.
- Unit settings differ between guides and engines. **Measure the imported object's size in the engine** and
  scale it once if it is off; never trust a settings table alone.

## API changes that break old scripts

- 4.0: `export_scene.obj` removed (use `wm.obj_export`).
- 4.1: `Mesh.use_auto_smooth` removed (use the Smooth by Angle modifier or `shade_smooth_by_angle`).
- 4.1: glTF `export_colors` removed; vertex colors export when wired into the material.
- 5.0: EEVEE's engine id is `BLENDER_EEVEE` again (was `BLENDER_EEVEE_NEXT`); `Material.use_nodes` and
  `World.use_nodes` are deprecated (always on); `scene.node_tree` removed; Action `fcurves` moved to slots.

## Blender MCP

`ahujasid/blender-mcp` (GPL-3.0 from 2.4; MIT up to 2.3.4) drives a running Blender through a socket on
localhost with an "execute any Python" tool and multi-angle renders. It is not needed for the headless loop
above. If the user installs it: keep it on localhost, set `DISABLE_TELEMETRY=true`, and treat downloaded
assets' licenses (often CC-BY) as something to credit.
