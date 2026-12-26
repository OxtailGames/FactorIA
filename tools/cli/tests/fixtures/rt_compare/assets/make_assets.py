# Writes checker.png, fence.png and fence.gltf next to this file (standard library only). skinned.gltf is a copy of
# engine/render/tests/data/skinned_two_bone_uv.gltf with its
# triangles wound outwards (the original's face inwards, so a rasteriser shows the far walls of the column).
import base64
import json
import pathlib
import struct
import zlib

HERE = pathlib.Path(__file__).resolve().parent
SIZE = 64


def png(name, pixel):
    rows = b"".join(b"\0" + b"".join(bytes(pixel(x, y)) for x in range(SIZE)) for y in range(SIZE))

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    head = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)
    (HERE / name).write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", head) + chunk(b"IDAT", zlib.compress(rows, 9)) +
                              chunk(b"IEND", b""))


def checker(x, y):
    return (220, 200, 90, 255) if (x // 16 + y // 16) % 2 == 0 else (40, 70, 150, 255)


def fence(x, y):
    solid = x % 16 < 6 or 10 <= y < 18 or 46 <= y < 54
    return (170, 120, 70, 255 if solid else 0)


def fence_gltf():
    # A 2 x 1.2 m quad standing on y = 0, facing +z, two-sided, alpha MASK.
    positions = [(-1.0, 0.0, 0.0), (1.0, 0.0, 0.0), (1.0, 1.2, 0.0), (-1.0, 1.2, 0.0)]
    normals = [(0.0, 0.0, 1.0)] * 4
    uvs = [(0.0, 1.0), (2.0, 1.0), (2.0, 0.0), (0.0, 0.0)]
    indices = [0, 1, 2, 0, 2, 3]
    parts = [b"".join(struct.pack("<3f", *p) for p in positions), b"".join(struct.pack("<3f", *n) for n in normals),
             b"".join(struct.pack("<2f", *t) for t in uvs), struct.pack("<6H", *indices)]
    views, offset = [], 0
    for part in parts:
        views.append({"buffer": 0, "byteOffset": offset, "byteLength": len(part)})
        offset += len(part)
    blob = b"".join(parts)
    doc = {
        "asset": {"version": "2.0", "generator": "make_assets.py"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": "Fence", "mesh": 0}],
        "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3,
                                    "material": 0}]}],
        "materials": [{"name": "Fence", "alphaMode": "MASK", "alphaCutoff": 0.5, "doubleSided": True,
                       "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0.0,
                                                "roughnessFactor": 0.8}}],
        "textures": [{"source": 0}],
        "images": [{"uri": "fence.png"}],
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": 4, "type": "VEC3", "min": [-1.0, 0.0, 0.0],
             "max": [1.0, 1.2, 0.0]},
            {"bufferView": 1, "componentType": 5126, "count": 4, "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": 4, "type": "VEC2"},
            {"bufferView": 3, "componentType": 5123, "count": 6, "type": "SCALAR"},
        ],
        "bufferViews": views,
        "buffers": [{"byteLength": len(blob),
                     "uri": "data:application/octet-stream;base64," + base64.b64encode(blob).decode("ascii")}],
    }
    (HERE / "fence.gltf").write_text(json.dumps(doc, indent=1) + "\n", encoding="utf-8", newline="\n")


png("checker.png", checker)
png("fence.png", fence)
fence_gltf()
