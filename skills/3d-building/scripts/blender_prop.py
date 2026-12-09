"""Build one detailed prop in Blender without the UI, check it, render a preview and export it.

Run:  blender -b --factory-startup --python blender_prop.py -- OUT.glb [--preview OUT.png] [--tris 4000]
      blender -b --factory-startup --python blender_prop.py -- --self-test

Replace build() with your prop. Everything else (units, origin, triangle budget, preview, export) stays.
Units: 1 Blender unit = 1 stud (or 1 m in other engines). Import into Roblox with the importer's scale unit set
to studs, then check the MeshPart's Size against the "dims" this prints.
Tested with Blender 5.2.
"""
import json
import math
import os
import sys

import bpy
import bmesh
from mathutils import Vector


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"out": None, "preview": None, "tris": 4000, "self_test": "--self-test" in a}
    i = 0
    while i < len(a):
        if a[i] == "--preview":
            out["preview"] = a[i + 1]; i += 2
        elif a[i] == "--tris":
            out["tris"] = int(a[i + 1]); i += 2
        elif a[i] == "--self-test":
            i += 1
        else:
            out["out"] = a[i]; i += 1
    return out


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system = "NONE"


def material(name, rgb, rough=0.7, metal=0.0):
    m = bpy.data.materials.new(name)
    if bpy.app.version < (5, 0, 0):  # always on from 5.0
        m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*rgb, 1)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    m.diffuse_color = (*rgb, 1)  # what the Workbench preview shows
    return m


def box(name, size, loc, mat, bevel=0.06):
    """A box with bevelled edges: the cheapest way to make a part look made, not placed."""
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    ob.location = loc
    ob.data.materials.append(mat)
    if bevel > 0:
        mod = ob.modifiers.new("Bevel", "BEVEL")
        mod.width = min(bevel, min(size) * 0.45)
        mod.segments = 2
        mod.limit_method = "ANGLE"
    return ob


def build():
    """Example prop: a wooden crate, 4 x 4 x 4 studs, with planks, corner posts and metal corner caps."""
    wood = material("Wood", (0.45, 0.28, 0.14), 0.8)
    dark = material("WoodDark", (0.30, 0.18, 0.09), 0.85)
    metal = material("Metal", (0.55, 0.56, 0.58), 0.35, 1.0)
    S, POST, PLANK_T, GAP = 4.0, 0.5, 0.2, 0.06
    parts = [box("Core", (S - 2 * PLANK_T, S - 2 * PLANK_T, S - 2 * PLANK_T), (0, 0, S / 2), dark, 0)]
    n = 4
    ph = (S - (n - 1) * GAP) / n
    for side, (ax, sign) in enumerate([(0, 1), (0, -1), (1, 1), (1, -1)]):
        for k in range(n):
            z = ph / 2 + k * (ph + GAP)
            size = [S - 2 * POST, S - 2 * POST, ph]
            size[ax] = PLANK_T
            loc = [0, 0, z]
            loc[ax] = sign * (S / 2 - PLANK_T / 2)
            parts.append(box(f"Plank_{side}_{k}", size, loc, wood))
    for cx in (-1, 1):
        for cy in (-1, 1):
            parts.append(box(f"Post_{cx}_{cy}", (POST, POST, S), (cx * (S - POST) / 2, cy * (S - POST) / 2, S / 2), dark))
            for cz in (0, 1):
                parts.append(box(f"Cap_{cx}_{cy}_{cz}", (POST + 0.08, POST + 0.08, 0.3),
                                 (cx * (S - POST) / 2, cy * (S - POST) / 2, 0.15 + cz * (S - 0.3)), metal, 0.03))
    return parts


def join(parts, name):
    for ob in bpy.context.selected_objects:
        ob.select_set(False)
    for ob in parts:
        ob.select_set(True)
        bpy.context.view_layer.objects.active = ob
        for m in list(ob.modifiers):
            bpy.ops.object.modifier_apply(modifier=m.name)
    bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)  # mesh coords = world coords
    return ob


def tris(ob):
    me = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    me.calc_loop_triangles()
    n = len(me.loop_triangles)
    ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh_clear()
    return n


def fit_budget(ob, budget):
    n = tris(ob)
    if n > budget:  # shortcut: plain collapse decimation; hand-made LODs look better for hero props
        mod = ob.modifiers.new("Decimate", "DECIMATE")
        mod.ratio = budget / n * 0.98
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return tris(ob)


def origin_bottom_center(ob):
    xs, ys, zs = zip(*[(ob.matrix_world @ Vector(c))[:] for c in ob.bound_box])
    base = Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)))
    ob.data.transform(__import__("mathutils").Matrix.Translation(-base))
    ob.location = (0, 0, 0)
    return Vector((max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs)))


def preview(ob, path, dims):
    scene = bpy.context.scene
    for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT", "BLENDER_WORKBENCH"):
        try:
            scene.render.engine = eng
            break
        except TypeError:
            continue
    scene.render.resolution_x = scene.render.resolution_y = 512
    scene.render.film_transparent = False
    world = bpy.data.worlds.new("World"); scene.world = world
    if bpy.app.version < (5, 0, 0):
        world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.18, 0.2, 0.24, 1)
    r = max(dims) * 1.6
    target = Vector((0, 0, dims.z * 0.45))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    scene.collection.objects.link(cam); scene.camera = cam
    cam.data.lens = 50
    cam.location = target + Vector((r * 0.9, -r * 1.1, r * 0.75))  # high three-quarter view
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    for name, energy, loc in (("Key", 4.0, (1, -1, 2)), ("Fill", 1.2, (-2, -0.5, 1)), ("Rim", 2.5, (0, 2, 1.5))):
        light = bpy.data.objects.new(name, bpy.data.lights.new(name, "SUN"))
        light.data.energy = energy
        scene.collection.objects.link(light)
        light.rotation_euler = Vector(loc).to_track_quat("Z", "Y").to_euler()
    scene.render.filepath = os.path.abspath(path)
    bpy.ops.render.render(write_still=True)


def export(ob, path):
    for o in bpy.context.selected_objects:
        o.select_set(False)
    ob.select_set(True)
    if path.lower().endswith(".fbx"):
        bpy.ops.export_scene.fbx(filepath=path, use_selection=True, apply_scale_options="FBX_SCALE_UNITS",
                                 axis_forward="-Z", axis_up="Y", mesh_smooth_type="FACE")
    else:
        bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format="GLB", export_apply=True,
                                  export_yup=True)


def main():
    a = args()
    if a["self_test"]:
        tmp = os.path.join(os.environ.get("TEMP") or os.environ.get("TMPDIR") or "/tmp", "blender_prop_selftest")
        os.makedirs(tmp, exist_ok=True)
        a.update(out=os.path.join(tmp, "crate.glb"), preview=os.path.join(tmp, "crate.png"), tris=1500)
    clear()
    ob = join(build(), "Prop")
    before = tris(ob)
    n = fit_budget(ob, a["tris"])
    dims = origin_bottom_center(ob)
    if a["preview"]:
        preview(ob, a["preview"], dims)
    if a["out"]:
        export(ob, a["out"])
    report = {"tris_before": before, "tris": n, "budget": a["tris"], "dims": [round(d, 3) for d in dims],
              "materials": [m.name for m in ob.data.materials], "out": a["out"], "preview": a["preview"]}
    print("PROP " + json.dumps(report))
    if a["self_test"]:
        assert n <= a["tris"], f"over budget: {n}"
        assert all(abs(d - 4.0) < 0.2 for d in dims), f"wrong size: {dims}"
        lo = [min(v.co[i] for v in ob.data.vertices) for i in range(3)]
        hi = [max(v.co[i] for v in ob.data.vertices) for i in range(3)]
        assert abs(lo[0] + hi[0]) < 0.01 and abs(lo[1] + hi[1]) < 0.01 and abs(lo[2]) < 0.01, f"origin not bottom center: {lo} {hi}"
        assert os.path.getsize(a["out"]) > 1000 and os.path.getsize(a["preview"]) > 1000
        print("SELF-TEST PASS")


main()
