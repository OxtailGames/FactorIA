"""Writes skinned_two_skins.gltf: two square columns (3 rings of 4 vertices at y = 0, 1, 2, 0.5 wide) that are two meshes of one model,
each with its OWN skin of 128 joints (the most the loader takes), so an Animator of this model has two palettes of 384 texels (M115.1: the
palette of skin 1 starts 384 texels after the one of skin 0, fa_skin_info.x of the part).

Column "Left" (mesh 0, skin 0) stands at x = -1, column "Right" (mesh 1, skin 1) at x = +1. Each skin is [Root, 126 joints that carry nothing,
Tip]; the vertices of ring 0 are weighted to Root, ring 1 half and half, ring 2 to Tip (joint index 127). One clip:
  Slide   STEP translation of each Root: Left moves x = 0 (t 0), 0.5 (t 0.5), 1 (t 1); Right moves x = 0, -0.5, -1.
So the two skins move in opposite directions, and a part that read the other skin's palette would move the wrong way.
Run: python make_skinned_two_skins.py
"""
import base64, json, pathlib, struct

EXTRA = 126  # joints between Root and Tip: 128 in all


def main():
    blob = bytearray()
    views, accessors, nodes, meshes, skins = [], [], [], [], []

    def add(data, target=None):
        while len(blob) % 4:
            blob.append(0)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(data), **({"target": target} if target else {})})
        blob.extend(data)
        return len(views) - 1

    def acc(view, ctype, count, typ, **kw):
        accessors.append({"bufferView": view, "componentType": ctype, "count": count, "type": typ, **kw})
        return len(accessors) - 1

    def f(*v):
        return struct.pack("<%df" % len(v), *v)

    tip = EXTRA + 1
    idx = []
    for r in range(2):
        for i in range(4):
            a, b = r * 4 + i, r * 4 + (i + 1) % 4
            c, d = a + 4, b + 4
            idx += [a, b, d, a, d, c]
    ia = acc(add(b"".join(struct.pack("<H", i) for i in idx), 34963), 5123, len(idx), "SCALAR")
    ibm = acc(add(f(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) * (1 + EXTRA)
                   + f(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -1, 0, 1)), 5126, 2 + EXTRA, "MAT4")
    t3 = acc(add(f(0, .5, 1)), 5126, 3, "SCALAR", min=[0], max=[1])
    samplers, channels = [], []
    scene_nodes = []
    for skin, (name, cx, dir_) in enumerate((("Left", -1.0, 1.0), ("Right", 1.0, -1.0))):
        pos, jnt, wgt = [], [], []
        for ring, y in enumerate((0.0, 1.0, 2.0)):
            for x, z in ((-.25, -.25), (.25, -.25), (.25, .25), (-.25, .25)):
                pos.append((cx + x, y, z))
                jnt.append((0, 0, 0, 0) if ring == 0 else (0, tip, 0, 0) if ring == 1 else (tip, 0, 0, 0))
                wgt.append((1, 0, 0, 0) if ring != 1 else (.5, .5, 0, 0))
        pa = acc(add(b"".join(struct.pack("<3f", *p) for p in pos), 34962), 5126, 12, "VEC3",
                 min=[cx - .25, 0, -.25], max=[cx + .25, 2, .25])
        ja = acc(add(b"".join(struct.pack("<4B", *j) for j in jnt), 34962), 5121, 12, "VEC4")
        wa = acc(add(b"".join(struct.pack("<4f", *w) for w in wgt), 34962), 5126, 12, "VEC4")
        meshes.append({"name": name, "primitives": [{"attributes": {"POSITION": pa, "JOINTS_0": ja, "WEIGHTS_0": wa}, "indices": ia}]})
        # nodes: the column, then Root with its children (Tip and the joints that carry nothing)
        column = len(nodes)
        root = column + 1
        nodes.append({"name": name, "mesh": skin, "skin": skin})
        nodes.append({"name": name + "Root", "children": [root + 1 + i for i in range(EXTRA + 1)]})
        nodes.extend({"name": "%sJoint%d" % (name, i)} for i in range(EXTRA))
        nodes.append({"name": name + "Tip", "translation": [0, 1, 0]})
        skins.append({"name": name + "Rig", "joints": [root] + [root + 1 + i for i in range(EXTRA)] + [root + 1 + EXTRA],
                      "inverseBindMatrices": ibm, "skeleton": root})
        slide = acc(add(f(0, 0, 0, 0.5 * dir_, 0, 0, 1.0 * dir_, 0, 0)), 5126, 3, "VEC3")
        samplers.append({"input": t3, "output": slide, "interpolation": "STEP"})
        channels.append({"sampler": skin, "target": {"node": root, "path": "translation"}})
        scene_nodes += [column, root]
    gltf = {
        "asset": {"version": "2.0", "generator": "make_skinned_two_skins.py"},
        "scene": 0, "scenes": [{"nodes": scene_nodes}], "nodes": nodes, "meshes": meshes, "skins": skins,
        "animations": [{"name": "Slide", "samplers": samplers, "channels": channels}],
        "bufferViews": views, "accessors": accessors,
        "buffers": [{"byteLength": len(blob), "uri": "data:application/octet-stream;base64," + base64.b64encode(bytes(blob)).decode()}],
    }
    out = pathlib.Path(__file__).parent / "skinned_two_skins.gltf"
    out.write_text(json.dumps(gltf, indent=1))
    print("wrote", out)


main()
