// The .pmd reader (version 1.0), written from public descriptions of the layout (mmd_model.h). Its bone types become the
// appended transforms of a .pmx, its base morph disappears into the others, and the sections a file may end without
// (English names, toon names, rigid bodies and joints) are read when they are there.
#include <algorithm>
#include <array>
#include <bit>
#include <format>

#include "fa/core/types.h"
#include "fa/core/strings.h"
#include "mmd_model.h"
#include "mmd_reader.h"
#include "sjis.h"

namespace fa::mmd {

namespace {

struct Pmd {
    Reader r;
    std::string_view file;
    const ImportLimits& limits;
    Model model;
    const char* section = "header";
    Error failed{};
    std::vector<std::uint16_t> tails;  // per bone: the tail field (a ratio for a bone of type 9)
    std::vector<int> types, ikParents;
    std::size_t morphDisplays = 0, boneGroups = 0;

    std::string text(std::size_t length) { return decode_cp932(r.bytes(length), model.replacedText); }
    std::string name(std::size_t length) { return clean_name(text(length)); }
    static int bone_of(std::uint16_t v) { return v == 0xFFFF ? -1 : int(v); }

    std::size_t count(std::uint64_t n, std::uint64_t minBytes, ImportLimit limit, const char* what) {
        if (!r.fits(n, minBytes)) return 0;
        if (auto ok = check_import_limit(limits, limit, n, file, what); !ok.ok()) {
            failed = ok.error();
            r.fail();
            return 0;
        }
        return std::size_t(n);
    }

    void vertices() {
        section = "vertices";
        const std::size_t n = count(r.u32(), 38, ImportLimit::Vertices, "vertices");
        model.vertices.reserve(n);
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Vertex v;
            v.position = r.vec3();
            v.normal = r.vec3();
            v.uv.x = r.f32();
            v.uv.y = r.f32();
            v.bones[0] = bone_of(r.u16());
            v.bones[1] = bone_of(r.u16());
            v.weights[0] = float(std::min<int>(r.u8(), 100)) / 100.0f;
            v.weights[1] = 1.0f - v.weights[0];
            v.edge = r.u8() == 0 ? 1.0f : 0.0f;
            model.vertices.push_back(v);
        }
        section = "faces";
        const std::uint32_t indices = r.u32();
        if (!r.fits(indices, 2)) return;
        model.indices.reserve(indices);
        for (std::uint32_t i = 0; i < indices; ++i) model.indices.push_back(r.u16());
        model.indices.resize(model.indices.size() - model.indices.size() % 3);
    }

    void materials() {
        section = "materials";
        const std::size_t n = count(r.u32(), 70, ImportLimit::Nodes, "materials");
        std::uint64_t used = 0;
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Material m;
            m.diffuse = r.four();
            m.shininess = r.f32();
            m.specular = r.vec3();
            m.ambient = r.vec3();
            const int toon = r.u8();
            m.sharedToon = toon < 10 ? toon : -1;
            m.edge = r.u8() != 0;
            m.edgeSize = 1.0f;
            // The program draws a material that is not fully opaque on both sides.
            m.doubleSided = m.diffuse[3] < 1.0f;
            const std::uint32_t surfaces = r.u32();
            const std::uint64_t left = model.indices.size() - used;
            m.indexCount = std::uint32_t(std::min<std::uint64_t>(surfaces, left));
            m.indexCount -= m.indexCount % 3;
            used += m.indexCount;
            // "texture*sphere": the sphere map is told by its extension.
            const std::string both = text(20);
            std::size_t start = 0;
            while (start <= both.size()) {
                const std::size_t star = std::min(both.find('*', start), both.size());
                const std::string part = both.substr(start, star - start);
                const std::string end = part.size() > 4 ? to_lower(part.substr(part.size() - 4)) : std::string();
                if (end == ".sph" || end == ".spa") {
                    m.sphere = part;
                    m.sphereMode = end == ".sph" ? 1 : 2;
                } else if (!part.empty()) {
                    m.texture = part;
                }
                start = star + 1;
            }
            model.materials.push_back(std::move(m));
        }
        if (r.ok() && used < model.indices.size())
            model.warnings.push_back(std::format("{} triangles belong to no material and were left out.",
                                                 (model.indices.size() - used) / 3));
    }

    void bones() {
        section = "bones";
        const std::size_t n = count(r.u16(), 39, ImportLimit::Nodes, "bones");
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Bone b;
            b.name = name(20);
            b.parent = bone_of(r.u16());
            tails.push_back(r.u16());
            types.push_back(r.u8());
            ikParents.push_back(bone_of(r.u16()));
            b.position = r.vec3();
            const int type = types.back();
            b.translatable = type == 1 || type == 2;
            // 5: turns with another bone; 9: turns by a share of another bone (the share is in the tail field).
            if ((type == 5 || type == 9) && ikParents.back() >= 0) {
                b.appendSource = ikParents.back();
                b.appendRotate = true;
                b.appendRatio = type == 5 ? 1.0f : float(std::bit_cast<std::int16_t>(tails.back())) / 100.0f;
                b.layer = 1;  // after every IK chain, which may move its source
            }
            model.bones.push_back(std::move(b));
        }
        section = "IK chains";
        const std::size_t chains = count(r.u16(), 11, ImportLimit::Nodes, "IK chains");
        for (std::size_t i = 0; i < chains && r.ok(); ++i) {
            const int bone = bone_of(r.u16());
            const int target = bone_of(r.u16());
            const std::size_t length = r.u8();
            const int loops = std::min<int>(r.u16(), kMaxIkLoops);
            const float weight = r.f32();
            std::vector<IkLink> links;
            for (std::size_t k = 0; k < length && r.ok(); ++k) {
                IkLink l;
                l.bone = bone_of(r.u16());
                // The program bends a knee one way only; the file does not say so, its name does.
                if (l.bone >= 0 && std::size_t(l.bone) < model.bones.size() &&
                    model.bones[std::size_t(l.bone)].name.find("ひざ") != std::string::npos) {
                    l.limited = true;
                    l.min = {radians(-180.0f), 0.0f, 0.0f};
                    l.max = {radians(-0.5f), 0.0f, 0.0f};
                }
                if (links.size() < kMaxIkLinks) links.push_back(l);
            }
            if (bone < 0 || std::size_t(bone) >= model.bones.size()) continue;
            Bone& b = model.bones[std::size_t(bone)];
            b.ikTarget = target;
            b.ikLoops = loops;
            b.ikLimit = weight * 4.0f;
            b.links = std::move(links);
        }
    }

    void morphs() {
        section = "morphs";
        const std::size_t n = count(r.u16(), 25, ImportLimit::Nodes, "morphs");
        std::vector<int> base;  // the vertices the offsets of the other morphs index
        bool stray = false;
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Morph m;
            m.name = name(20);
            const std::uint32_t vertexCount = r.u32();
            const int type = r.u8();
            if (!r.fits(vertexCount, 16)) return;
            for (std::uint32_t k = 0; k < vertexCount && r.ok(); ++k) {
                const std::uint32_t index = r.u32();
                const Vec3 p = r.vec3();
                if (type == 0)
                    base.push_back(std::bit_cast<int>(index));
                else if (index < base.size())
                    m.vertices.push_back({base[index], p});
                else
                    stray = true;
            }
            // The base morph keeps its place: the English names count the others.
            m.type = type == 0 ? -1 : 1;
            model.morphs.push_back(std::move(m));
        }
        if (stray)
            model.warnings.push_back("Some morph offsets name a vertex their base morph lacks and were dropped.");
    }

    void rest() {
        section = "display lists";
        morphDisplays = r.u8();
        r.bytes(morphDisplays * 2);
        boneGroups = r.u8();
        r.bytes(boneGroups * 50);
        const std::uint32_t entries = r.u32();
        if (!r.fits(entries, 3)) return;
        r.bytes(std::size_t(entries) * 3);
        if (!r.ok() || r.remaining() == 0) return;
        section = "English names";
        if (r.u8() != 0) {
            model.nameEnglish = name(20);
            model.commentEnglish = clean_text(text(256), kMaxCommentBytes);
            for (std::size_t i = 0; i < model.bones.size() && r.ok(); ++i) model.bones[i].nameEnglish = name(20);
            bool first = true;
            for (Morph& m : model.morphs) {
                if (m.type == -1 && first) {
                    first = false;
                    continue;
                }
                if (!r.ok()) break;
                m.nameEnglish = name(20);
            }
            r.bytes(boneGroups * 50);
        }
        if (!r.ok() || r.remaining() == 0) return;
        section = "toon names";
        std::array<std::string, 10> toons;
        for (std::size_t i = 0; i < toons.size(); ++i) toons[i] = text(100);
        // A name that is not the program's own is a ramp that comes with the model.
        for (Material& m : model.materials) {
            if (m.sharedToon < 0) continue;
            const std::string& own = toons[std::size_t(m.sharedToon)];
            if (own.empty() || to_lower(own) == std::format("toon{:02}.bmp", m.sharedToon + 1)) continue;
            m.toon = own;
            m.sharedToon = -1;
        }
        if (!r.ok() || r.remaining() == 0) return;
        section = "rigid bodies";
        const std::size_t n = count(r.u32(), 83, ImportLimit::Nodes, "rigid bodies");
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            RigidBody b;
            b.name = name(20);
            b.bone = bone_of(r.u16());
            b.group = r.u8();
            b.mask = r.u16();
            b.shape = r.u8();
            b.size = r.vec3();
            b.position = r.vec3();
            b.rotation = r.vec3();
            b.mass = r.f32();
            b.moveDamping = r.f32();
            b.turnDamping = r.f32();
            b.restitution = r.f32();
            b.friction = r.f32();
            b.mode = r.u8();
            // A .pmd places a body from its bone (from the first bone when it has none).
            const std::size_t from = b.bone >= 0 ? std::size_t(b.bone) : 0;
            if (from < model.bones.size()) b.position += model.bones[from].position;
            model.bodies.push_back(std::move(b));
        }
        section = "joints";
        const std::size_t joints = count(r.u32(), 124, ImportLimit::Nodes, "joints");
        for (std::size_t i = 0; i < joints && r.ok(); ++i) {
            Joint j;
            j.name = name(20);
            j.a = std::bit_cast<int>(r.u32());
            j.b = std::bit_cast<int>(r.u32());
            j.position = r.vec3();
            j.rotation = r.vec3();
            j.positionMin = r.vec3();
            j.positionMax = r.vec3();
            j.rotationMin = r.vec3();
            j.rotationMax = r.vec3();
            j.positionSpring = r.vec3();
            j.rotationSpring = r.vec3();
            model.joints.push_back(std::move(j));
        }
    }
};

}  // namespace

Result<Model> read_pmd(std::span<const std::uint8_t> bytes, std::string_view file, const ImportLimits& limits) {
    Pmd p{Reader(bytes), file, limits, {}};
    if (p.r.bytes(3) != "Pmd" || p.r.f32() != 1.0f)
        return make_error(std::format("{}: it is not a PMD model (version 1.0).", file),
                          "Give a .pmd file saved by the modelling program; a .pmx is read by its own extension.");
    p.model.format = "pmd 1.0";
    p.model.name = p.name(20);
    p.model.comment = clean_text(p.text(256), kMaxCommentBytes);
    p.vertices();
    if (p.r.ok()) p.materials();
    if (p.r.ok()) p.bones();
    if (p.r.ok()) p.morphs();
    if (p.r.ok()) p.rest();
    if (!p.r.ok()) {
        if (!p.failed.message.empty()) return p.failed;
        return make_error(std::format("{}: cut short or damaged in the {} (at byte {}).", file, p.section, p.r.pos()),
                          "Export the model again.");
    }
    // The base morph has given its vertex list; what names a morph by its place is not in a .pmd.
    std::erase_if(p.model.morphs, [](const Morph& m) { return m.type == -1; });
    if (auto ok = finish_model(p.model, file, p.r.badNumbers); !ok.ok()) return ok.error();
    return std::move(p.model);
}

}  // namespace fa::mmd
