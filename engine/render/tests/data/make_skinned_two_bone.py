"""Writes skinned_two_bone.gltf: a square column (3 rings of 4 vertices at y = 0, 1, 2) skinned to two bones.

Bone "Root" (joint 0) sits at the origin, bone "Tip" (joint 1) is its child at y = 1 (inverse bind = translate(0,-1,0)).
Ring 0 is weighted to Root, ring 1 half and half, ring 2 to Tip. Clips (buffer embedded as base64):
  Bend    LINEAR rotation of Tip about Z, 0 -> 90 degrees over 1 s.
  Slide   STEP translation of Root: x = 0 (t 0), 1 (t 0.5), 2 (t 1).
  Spline  CUBICSPLINE translation of Tip from (0,1,0) to (0,2,0) over 1 s, out tangent of key 0 = (1,0,0).
Run: python make_skinned_two_bone.py  (the scene tests check the numbers against hand-computed values). Also writes skinned_forty_joints.gltf and
skinned_sixty_four_joints.gltf (M76-P1b, P1c) and skinned_hundred_joints.gltf, skinned_max_joints.gltf (M82): the same column with a skin of
40, 64, 100 and 128 joints. The joints in between carry no vertex and "Tip" is the LAST joint of the skin (index
39, 63, 99 and 127), so the vertices of the upper rings read a joint far past the first 32 (and the first 64) of the palette.
skinned_129_joints.gltf, skinned_256_joints.gltf, skinned_257_joints.gltf and skinned_512_joints.gltf (M119) are the same column past 128
joints, up to 512, the most the loader takes (skinned_513_joints.gltf is one more: it is drawn in its bind pose). From 257 joints the index of
"Tip" does not fit a byte, so JOINTS_0 is unsigned short. They are written without indentation to stay small.
"""
import base64, json, math, struct, pathlib

def build(extra, uv=False):
    tip = extra + 1  # index of "Tip" in the skin: after Root and the joints that carry nothing
    pos, jnt, wgt = [], [], []
    for ring, y in enumerate((0.0, 1.0, 2.0)):
        for x, z in ((-.25, -.25), (.25, -.25), (.25, .25), (-.25, .25)):
            pos.append((x, y, z))
            jnt.append((0, 0, 0, 0) if ring == 0 else (0, tip, 0, 0) if ring == 1 else (tip, 0, 0, 0))
            wgt.append((1, 0, 0, 0) if ring != 1 else (.5, .5, 0, 0))
    idx = []
    for r in range(2):
        for i in range(4):
            a, b = r * 4 + i, r * 4 + (i + 1) % 4
            c, d = a + 4, b + 4
            idx += [a, b, d, a, d, c]

    s = math.sqrt(.5)
    blob = bytearray()
    views = []


    def add(data, target=None):
        while len(blob) % 4:
            blob.append(0)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(data), **({"target": target} if target else {})})
        blob.extend(data)
        return len(views) - 1


    accessors = []


    def acc(view, ctype, count, typ, **kw):
        accessors.append({"bufferView": view, "componentType": ctype, "count": count, "type": typ, **kw})
        return len(accessors) - 1


    def f(*v):
        return struct.pack("<%df" % len(v), *v)


    pa = acc(add(b"".join(struct.pack("<3f", *p) for p in pos), 34962), 5126, 12, "VEC3", min=[-.25, 0, -.25], max=[.25, 2, .25])
    attrs = {"POSITION": pa}
    if uv:  # radial normals and a UV square over the column (u around, v up): what a coat of Shells needs
        na = acc(add(b"".join(struct.pack("<3f", p[0] * 4, 0, p[2] * 4) for p in pos), 34962), 5126, 12, "VEC3")
        ta = acc(add(b"".join(struct.pack("<2f", .5 * (p[0] + p[2]) + .5, p[1] / 2) for p in pos), 34962), 5126, 12, "VEC2")
        attrs.update({"NORMAL": na, "TEXCOORD_0": ta})
    jfmt, jtype = ("<4B", 5121) if tip < 256 else ("<4H", 5123)
    ja = acc(add(b"".join(struct.pack(jfmt, *j) for j in jnt), 34962), jtype, 12, "VEC4")
    wa = acc(add(b"".join(struct.pack("<4f", *w) for w in wgt), 34962), 5126, 12, "VEC4")
    attrs.update({"JOINTS_0": ja, "WEIGHTS_0": wa})
    ia = acc(add(b"".join(struct.pack("<H", i) for i in idx), 34963), 5123, len(idx), "SCALAR")
    ibm = acc(add(f(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                   + f(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) * extra
                   + f(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -1, 0, 1)), 5126, 2 + extra, "MAT4")
    t01 = acc(add(f(0, 1)), 5126, 2, "SCALAR", min=[0], max=[1])
    bend = acc(add(f(0, 0, 0, 1, 0, 0, s, s)), 5126, 2, "VEC4")
    t3 = acc(add(f(0, .5, 1)), 5126, 3, "SCALAR", min=[0], max=[1])
    slide = acc(add(f(0, 0, 0, 1, 0, 0, 2, 0, 0)), 5126, 3, "VEC3")
    # cubic spline output: (in tangent, value, out tangent) per key
    spl = acc(add(f(0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0)), 5126, 6, "VEC3")

    gltf = {
        "asset": {"version": "2.0", "generator": "make_skinned_two_bone.py"},
        "scene": 0, "scenes": [{"nodes": [0, 1]}],
        "nodes": [{"name": "Column", "mesh": 0, "skin": 0},
                  {"name": "Root", "children": [2] + [3 + i for i in range(extra)]},
                  {"name": "Tip", "translation": [0, 1, 0]}] + [{"name": "Extra%d" % i} for i in range(extra)],
        "meshes": [{"name": "Column", "primitives": [{"attributes": attrs, "indices": ia}]}],
        "skins": [{"name": "Rig", "joints": [1] + [3 + i for i in range(extra)] + [2], "inverseBindMatrices": ibm, "skeleton": 1}],
        "animations": [
            {"name": "Bend", "samplers": [{"input": t01, "output": bend, "interpolation": "LINEAR"}],
             "channels": [{"sampler": 0, "target": {"node": 2, "path": "rotation"}}]},
            {"name": "Slide", "samplers": [{"input": t3, "output": slide, "interpolation": "STEP"}],
             "channels": [{"sampler": 0, "target": {"node": 1, "path": "translation"}}]},
            {"name": "Spline", "samplers": [{"input": t01, "output": spl, "interpolation": "CUBICSPLINE"}],
             "channels": [{"sampler": 0, "target": {"node": 2, "path": "translation"}}]},
        ],
        "bufferViews": views, "accessors": accessors,
        "buffers": [{"byteLength": len(blob), "uri": "data:application/octet-stream;base64," + base64.b64encode(bytes(blob)).decode()}],
    }

    return gltf


here = pathlib.Path(__file__).parent
# The rig of the tests (two joints) and the same column with a skin of 40, 64, 100 and 128 joints (all but two carry no vertex).
# skinned_two_bone_uv.gltf (M111.5b) is the two-joint column with normals and UVs, for the Shells tests.
for name, extra, uv in (("skinned_two_bone.gltf", 0, False), ("skinned_two_bone_uv.gltf", 0, True),
                        ("skinned_forty_joints.gltf", 38, False), ("skinned_sixty_four_joints.gltf", 62, False),
                        ("skinned_hundred_joints.gltf", 98, False), ("skinned_max_joints.gltf", 126, False)):
    out = here / name
    out.write_text(json.dumps(build(extra, uv), indent=1))
    print("wrote", out)
# Past 128 joints (M119).
for joints in (129, 256, 257, 512, 513):
    out = here / ("skinned_%d_joints.gltf" % joints)
    out.write_text(json.dumps(build(joints - 2), separators=(",", ":")))
    print("wrote", out)
