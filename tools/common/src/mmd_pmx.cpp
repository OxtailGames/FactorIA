// The .pmx reader (2.0 and 2.1), written from public descriptions of the layout (mmd_model.h). The soft bodies that
// close a 2.1 file are counted and not read.
#include <algorithm>
#include <array>
#include <bit>
#include <format>

#include "fa/core/types.h"
#include "mmd_model.h"
#include "mmd_reader.h"
#include "sjis.h"

namespace fa::mmd {

namespace {

struct Pmx {
    Reader r;
    std::string_view file;
    const ImportLimits& limits;
    Model model;
    bool utf8 = false;
    int extraUvs = 0;
    int vertexSize = 1, textureSize = 1, materialSize = 1, boneSize = 1, morphSize = 1, bodySize = 1;
    const char* section = "header";
    Error failed{};

    std::string raw_text() {
        const std::int32_t length = r.i32();
        if (length < 0 || !r.fits(std::uint64_t(length), 1)) {
            r.fail();
            return {};
        }
        const std::string_view b = r.bytes(std::size_t(length));
        return utf8 ? clean_utf8(b, model.replacedText) : decode_utf16le(b, model.replacedText);
    }
    std::string name() { return clean_name(raw_text()); }

    // A section's count: refused when the records cannot be in what is left, or over the project's limit.
    std::size_t count(std::uint64_t minBytes, ImportLimit limit, const char* what) {
        const std::int32_t n = r.i32();
        if (n < 0 || !r.fits(std::uint64_t(n), minBytes)) {
            r.fail();
            return 0;
        }
        if (auto ok = check_import_limit(limits, limit, std::uint64_t(n), file, what); !ok.ok()) {
            failed = ok.error();
            r.fail();
            return 0;
        }
        return std::size_t(n);
    }

    void vertices() {
        section = "vertices";
        const std::size_t n = count(37u + std::uint64_t(extraUvs) * 16u, ImportLimit::Vertices, "vertices");
        model.vertices.reserve(n);
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Vertex v;
            v.position = r.vec3();
            v.normal = r.vec3();
            v.uv.x = r.f32();
            v.uv.y = r.f32();
            r.bytes(std::size_t(extraUvs) * 16u);
            const std::uint8_t kind = r.u8();
            if (kind == 0) {
                v.bones[0] = r.index(boneSize);
                v.weights[0] = 1.0f;
            } else if (kind == 1 || kind == 3) {
                v.bones[0] = r.index(boneSize);
                v.bones[1] = r.index(boneSize);
                v.weights[0] = std::clamp(r.f32(), 0.0f, 1.0f);
                v.weights[1] = 1.0f - v.weights[0];
                if (kind == 3) {
                    r.bytes(36);  // C, R0 and R1 of the spherical blend
                    ++model.sdef;
                }
            } else if (kind == 2 || kind == 4) {
                for (int& b : v.bones) b = r.index(boneSize);
                for (float& w : v.weights) w = std::max(r.f32(), 0.0f);
                if (kind == 4) ++model.qdef;
            } else {
                r.fail();
                failed = make_error(std::format("{}: vertex {} has the unknown weight kind {}.", file, i, int(kind)),
                                    "The file is damaged or newer than PMX 2.1.");
            }
            v.edge = r.f32();
            model.vertices.push_back(v);
        }
    }

    void faces() {
        section = "faces";
        const std::int32_t n = r.i32();
        if (n < 0 || !r.fits(std::uint64_t(n), std::uint64_t(vertexSize))) {
            r.fail();
            return;
        }
        model.indices.reserve(std::size_t(n));
        for (std::int32_t i = 0; i < n; ++i) model.indices.push_back(r.unsigned_of(std::size_t(vertexSize)));
        model.indices.resize(model.indices.size() - model.indices.size() % 3);
    }

    void materials() {
        section = "textures";
        std::vector<std::string> textures;
        const std::size_t t = count(4, ImportLimit::Nodes, "textures");
        for (std::size_t i = 0; i < t && r.ok(); ++i) textures.push_back(cut_text(raw_text(), 1024));
        auto texture = [&](int i) {
            return i >= 0 && std::size_t(i) < textures.size() ? textures[std::size_t(i)] : std::string();
        };
        section = "materials";
        const std::size_t n = count(84, ImportLimit::Nodes, "materials");
        std::uint64_t used = 0;
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Material m;
            m.name = name();
            m.nameEnglish = name();
            m.diffuse = r.four();
            m.specular = r.vec3();
            m.shininess = r.f32();
            m.ambient = r.vec3();
            const std::uint8_t flags = r.u8();
            m.doubleSided = (flags & 0x01) != 0;
            m.edge = (flags & 0x10) != 0;
            m.edgeColor = r.four();
            m.edgeSize = r.f32();
            m.texture = texture(r.index(textureSize));
            m.sphere = texture(r.index(textureSize));
            m.sphereMode = r.u8();
            if (m.sphereMode > 3) m.sphereMode = 0;
            if (r.u8() == 0) {
                m.toon = texture(r.index(textureSize));
            } else {
                const int shared = r.u8();
                m.sharedToon = shared < 10 ? shared : -1;
            }
            r.bytes(std::size_t(std::max(r.i32(), 0)));  // a memo
            const std::int32_t surfaces = r.i32();
            const std::uint64_t left = model.indices.size() - used;
            m.indexCount = std::uint32_t(std::min<std::uint64_t>(std::uint64_t(std::max(surfaces, 0)), left));
            m.indexCount -= m.indexCount % 3;
            used += m.indexCount;
            model.materials.push_back(std::move(m));
        }
        if (r.ok() && used < model.indices.size())
            model.warnings.push_back(std::format("{} triangles belong to no material and were left out.",
                                                 (model.indices.size() - used) / 3));
    }

    void bones() {
        section = "bones";
        const std::size_t n = count(27, ImportLimit::Nodes, "bones");
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Bone b;
            b.name = name();
            b.nameEnglish = name();
            b.position = r.vec3();
            b.parent = r.index(boneSize);
            b.layer = std::clamp(r.i32(), -1000000, 1000000);
            const std::uint16_t flags = r.u16();
            b.translatable = (flags & 0x0004) != 0;
            b.afterPhysics = (flags & 0x1000) != 0;
            if (flags & 0x0001)
                r.index(boneSize);  // the tail is a bone
            else
                r.vec3();
            if (flags & 0x0300) {
                b.appendRotate = (flags & 0x0100) != 0;
                b.appendTranslate = (flags & 0x0200) != 0;
                b.appendLocal = (flags & 0x0080) != 0;
                b.appendSource = r.index(boneSize);
                b.appendRatio = r.f32();
            }
            if (flags & 0x0400) r.vec3();  // a fixed axis
            if (flags & 0x0800) r.bytes(24);  // local axes
            if (flags & 0x2000) r.i32();      // an external parent
            if (flags & 0x0020) {
                b.ikTarget = r.index(boneSize);
                b.ikLoops = std::clamp(r.i32(), 0, kMaxIkLoops);
                b.ikLimit = r.f32();
                const std::int32_t links = r.i32();
                if (links < 0 || !r.fits(std::uint64_t(links), std::uint64_t(boneSize) + 1)) {
                    r.fail();
                    break;
                }
                for (std::int32_t k = 0; k < links && r.ok(); ++k) {
                    IkLink l;
                    l.bone = r.index(boneSize);
                    l.limited = r.u8() != 0;
                    if (l.limited) {
                        l.min = r.vec3();
                        l.max = r.vec3();
                    }
                    if (b.links.size() < kMaxIkLinks) b.links.push_back(l);
                }
                if (std::size_t(links) > kMaxIkLinks)
                    model.warnings.push_back(std::format("IK bone {}: only its first {} links were kept.", i,
                                                         kMaxIkLinks));
            }
            model.bones.push_back(std::move(b));
        }
    }

    void morphs() {
        section = "morphs";
        const std::size_t n = count(14, ImportLimit::Nodes, "morphs");
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            Morph m;
            m.name = name();
            m.nameEnglish = name();
            r.u8();  // the panel it is listed in
            m.type = r.u8();
            const std::int32_t offsets = r.i32();
            const std::array<int, 11> sizes{morphSize + 4,     vertexSize + 12,   boneSize + 28,   vertexSize + 16,
                                            vertexSize + 16,   vertexSize + 16,   vertexSize + 16, vertexSize + 16,
                                            materialSize + 113, morphSize + 4,    bodySize + 25};
            if (r.ok() && m.type > 10) {
                failed = make_error(std::format("{}: morph {} is of the unknown type {}.", file, i, m.type),
                                    "The file is damaged or newer than PMX 2.1.");
                r.fail();
            }
            if (!r.ok() || offsets < 0 || !r.fits(std::uint64_t(offsets), std::uint64_t(sizes[std::size_t(m.type)]))) {
                r.fail();
                break;
            }
            for (std::int32_t k = 0; k < offsets && r.ok(); ++k) {
                if (m.type == 0) {
                    GroupEntry e;
                    e.morph = r.index(morphSize);
                    e.weight = r.f32();
                    m.group.push_back(e);
                } else if (m.type == 1) {
                    VertexOffset o;
                    o.vertex = std::bit_cast<int>(r.unsigned_of(std::size_t(vertexSize)));
                    o.offset = r.vec3();
                    m.vertices.push_back(o);
                } else if (m.type == 2) {
                    BoneOffset o;
                    o.bone = r.index(boneSize);
                    o.translation = r.vec3();
                    const std::array<float, 4> q = r.four();
                    o.rotation = Quat{q[0], q[1], q[2], q[3]};
                    m.bones.push_back(o);
                } else {
                    r.bytes(std::size_t(sizes[std::size_t(m.type)]));
                }
            }
            model.morphs.push_back(std::move(m));
        }
    }

    void frames() {
        section = "display frames";
        const std::size_t n = count(13, ImportLimit::Nodes, "display frames");
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            raw_text();
            raw_text();
            r.u8();
            const std::int32_t entries = r.i32();
            if (entries < 0 || !r.fits(std::uint64_t(entries), 2)) {
                r.fail();
                break;
            }
            for (std::int32_t k = 0; k < entries && r.ok(); ++k) r.index(r.u8() == 0 ? boneSize : morphSize);
        }
    }

    void physics() {
        section = "rigid bodies";
        const std::size_t n = count(70, ImportLimit::Nodes, "rigid bodies");
        for (std::size_t i = 0; i < n && r.ok(); ++i) {
            RigidBody b;
            b.name = name();
            name();
            b.bone = r.index(boneSize);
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
            model.bodies.push_back(std::move(b));
        }
        section = "joints";
        const std::size_t joints = count(107, ImportLimit::Nodes, "joints");
        for (std::size_t i = 0; i < joints && r.ok(); ++i) {
            Joint j;
            j.name = name();
            name();
            j.type = r.u8();
            j.a = r.index(bodySize);
            j.b = r.index(bodySize);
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

    bool header() {
        if (r.bytes(4) != "PMX ") return false;
        const float version = r.f32();
        if (version != 2.0f && version != 2.1f) {
            failed = make_error(std::format("{}: PMX version {} is not read.", file, version),
                                "Save it as PMX 2.0 or 2.1.");
            return false;
        }
        model.format = version == 2.0f ? "pmx 2.0" : "pmx 2.1";
        const int globals = r.u8();
        if (globals < 8) return false;
        const std::string_view g = r.bytes(std::size_t(globals));
        if (g.size() < 8) return false;
        auto at = [&](std::size_t i) { return int(std::uint8_t(g[i])); };
        if (at(0) > 1 || at(1) > 4) return false;
        utf8 = at(0) == 1;
        extraUvs = at(1);
        for (std::size_t i = 2; i < 8; ++i)
            if (at(i) != 1 && at(i) != 2 && at(i) != 4) return false;
        vertexSize = at(2);
        textureSize = at(3);
        materialSize = at(4);
        boneSize = at(5);
        morphSize = at(6);
        bodySize = at(7);
        return true;
    }
};

}  // namespace

Result<Model> read_pmx(std::span<const std::uint8_t> bytes, std::string_view file, const ImportLimits& limits) {
    Pmx p{Reader(bytes), file, limits, {}};
    if (!p.header()) {
        if (!p.failed.message.empty()) return p.failed;
        return make_error(std::format("{}: it is not a PMX model (bad or cut header).", file),
                          "Give a .pmx file saved by the modelling program; a .pmd is read by its own extension.");
    }
    p.model.name = p.name();
    p.model.nameEnglish = p.name();
    p.model.comment = clean_text(p.raw_text(), kMaxCommentBytes);
    p.model.commentEnglish = clean_text(p.raw_text(), kMaxCommentBytes);
    p.vertices();
    if (p.r.ok()) p.faces();
    if (p.r.ok()) p.materials();
    if (p.r.ok()) p.bones();
    if (p.r.ok()) p.morphs();
    if (p.r.ok()) p.frames();
    if (p.r.ok()) p.physics();
    if (p.r.ok() && p.model.format == "pmx 2.1" && p.r.remaining() >= 4)
        p.model.softBodies = std::size_t(std::max(p.r.i32(), 0));
    if (!p.r.ok()) {
        if (!p.failed.message.empty()) return p.failed;
        return make_error(std::format("{}: cut short or damaged in the {} (at byte {}).", file, p.section, p.r.pos()),
                          "Export the model again.");
    }
    if (auto ok = finish_model(p.model, file, p.r.badNumbers); !ok.ok()) return ok.error();
    return std::move(p.model);
}

}  // namespace fa::mmd
