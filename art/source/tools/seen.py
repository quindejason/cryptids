"""How easy is a paid look to see, next to the free monster? seen.py OUT_FREE OUT_LOOK [glow=1.0]      (folders with rigged.blend; both on the same bones)
Brady, 28 Dec 2026: "the skins shoudldnt give or take away an advantage from the monster as much as possible". So for four views it measures, on the bare model:
  outline   how much of the picture the body covers                                         goal: within 3 percent of the free one
  moon      its mean brightness in flat, dim light (night, fog, snow from far away)          goal: within 10 percent, or a matching tint (printed)
  torch     the same with a flashlight straight at it                                        goal: within 10 percent, with that same tint
  glow      what it gives off by itself in full dark, as a share of the free one by moon     goal in the hunt: 0 beyond 26 studs (Client/Living)
without=Crow   leaves out the pieces whose name begins so: what others do not see of it in the hunt (Client/Living hides it, attribute Shy)
The tint goes on SurfaceAppearance.Color in the hunt, for everybody but its owner. Brightness = how bright it is to the eye, linear."""
import sys, os, math, json
import numpy as np
import bpy
from mathutils import Vector
ARGS = sys.argv[sys.argv.index("--") + 1:]
SHY = tuple(a[8:] for a in ARGS if a.startswith("without="))
VIEWS = {"front": (0, -1, .08), "side": (1, 0, .08), "back": (0, 1, .08), "three": (.7, -.7, .15)}
LUM = np.array([.2126, .7152, .0722])


def picture(cam, way, mid, high, n=360):
    way = Vector(way).normalized(); cam.location = mid + way * 40; cam.rotation_euler = (-way).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = high
    sc = bpy.context.scene; sc.render.filepath = "/tmp/_seen.exr"; bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load("/tmp/_seen.exr", check_existing=False); im.colorspace_settings.name = "Non-Color"; a = np.empty(n * n * 4, np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im); return a.reshape(n, n, 4)


def measure(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend"); sc = bpy.context.scene
    for o in list(bpy.data.objects):
        if o.type in ("LIGHT", "CAMERA") or SHY and o.name.startswith(SHY): bpy.data.objects.remove(o)
    if os.path.exists(out + "/hunt.json"):                                                          # the tint it wears in the hunt (match.py)
        lin, srgb = lambda c: np.where(c < .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4), lambda c: np.where(c < .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
        from PIL import Image
        hunt = json.load(open(out + "/hunt.json"))
        for s in {k.split(":")[0] for k in hunt}:
            a = np.asarray(Image.open(out + "/%s_color.png" % s).convert("RGBA"), float) / 255; c = lin(a[..., :3]); rest = np.ones(c.shape[:2], bool); q = "/tmp/_hunt_%s_%d.png" % (s, os.getpid())
            for k in [k for k in hunt if k.startswith(s + ":")]: m = np.load(out + "/hunt_%s.npy" % k.replace(":", "_")); c[m] *= hunt[k]; rest &= ~m
            c[rest] *= hunt.get(s, [1, 1, 1]); Image.fromarray((np.dstack([srgb(c), a[..., 3]]) * 255 + .5).astype("u1")).save(q)
            for im in bpy.data.images:
                if (im.filepath + im.name).find(s + "_color") >= 0:
                    if im.packed_file: im.unpack(method="REMOVE")
                    im.filepath = q; im.reload()
    lo, hi = Vector((9e9,) * 3), Vector((-9e9,) * 3)
    for o in bpy.data.objects:
        if o.type == "MESH" and not o.hide_render:
            for c in o.bound_box: p = o.matrix_world @ Vector(c); lo = Vector(map(min, lo, p)); hi = Vector(map(max, hi, p))
    sc.render.engine = "CYCLES"; sc.cycles.samples = 12; sc.cycles.use_denoising = False; sc.render.resolution_x = sc.render.resolution_y = 360; sc.render.film_transparent = True; sc.render.image_settings.file_format = "OPEN_EXR"; sc.render.image_settings.color_mode = "RGBA"
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); cam.data.type = "ORTHO"; sc.collection.objects.link(cam); sc.camera = cam; w = bpy.data.worlds.new("flat"); w.use_nodes = True; sc.world = w; back = w.node_tree.nodes["Background"]
    sun = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN")); sun.data.angle = .02; sc.collection.objects.link(sun)
    shine = [n.inputs["Emission Strength"] for m in bpy.data.materials if m.use_nodes for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"]; links = [(i, i.links[0].from_socket) for i in shine if i.is_linked]; plain = [(i, i.default_value) for i in shine]
    def glow(on):
        for i, s in links:
            if on: i.id_data.links.new(s, i)
            else:
                for l in list(i.links): i.id_data.links.remove(l)
        for i, v in plain: i.default_value = v if on else 0
    mid = (lo + hi) / 2; high = 12.5; R = {}
    for k, sky, lamp, g in (("moon", 1., 0, 0), ("torch", 0, 3.14, 0), ("glow", 0, 0, 1)):
        glow(g); back.inputs[0].default_value = (sky, sky, sky, 1); sun.data.energy = lamp; R[k] = {}
        for v, way in VIEWS.items():
            sun.rotation_euler = (-Vector(way)).to_track_quat("-Z", "Y").to_euler(); a = picture(cam, way, Vector((0, mid.y, 5.6)), high)
            on = a[..., 3] > .5; R[k][v] = (a[..., :3] @ LUM)[on].sum() / on.sum(); R.setdefault("outline", {})[v] = on.sum()
    return R


if __name__ == "__main__":
    A, B = measure(ARGS[0]), measure(ARGS[1])
    print("%-8s" % "", *["%8s" % v for v in VIEWS], "    mean")
    for k in ("outline", "moon", "torch"): r = [B[k][v] / A[k][v] for v in VIEWS]; print("%-8s" % k, *["%8.2f" % q for q in r], "%8.2f" % np.mean(r), " (1.00 = like the free one)")
    r = [B["glow"][v] / A["moon"][v] for v in VIEWS]; f = [A["glow"][v] / A["moon"][v] for v in VIEWS]; print("%-8s" % "glow", *["%8.2f" % q for q in r], "%8.2f" % np.mean(r), "  the free one %.3f" % np.mean(f))
    print("matching tint %.2f" % (2 / (np.mean([B["moon"][v] / A["moon"][v] for v in VIEWS]) + np.mean([B["torch"][v] / A["torch"][v] for v in VIEWS]))))
