#include "cluster_pages.h"

#include "fa/core/fs.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/mesh_displacement.h"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <format>
#include <numeric>

namespace fa::render {

namespace {

std::uint32_t snorm16(float v) {
    return std::uint32_t(std::uint16_t(std::int16_t(std::lround(std::clamp(v, -1.0f, 1.0f) * 32767.0f))));
}

// A unit vector as two numbers in -1..1 (the octahedral mapping mesh_cluster.glsl reads back).
std::array<float, 2> octahedral(float x, float y, float z) {
    const float sum = std::abs(x) + std::abs(y) + std::abs(z);
    if (!(sum > 0.0f)) return {0.0f, 0.0f};
    x /= sum;
    y /= sum;
    if (z >= 0.0f) return {x, y};
    return {(1.0f - std::abs(y)) * (x >= 0.0f ? 1.0f : -1.0f), (1.0f - std::abs(x)) * (y >= 0.0f ? 1.0f : -1.0f)};
}

std::uint32_t pack_normal(const Vec3& n) {
    const auto o = octahedral(n.x, n.y, n.z);
    return snorm16(o[0]) | (snorm16(o[1]) << 16);
}

// The same, with the handedness in the lowest bit of the second number.
std::uint32_t pack_tangent(const Vec4& t) {
    const auto o = octahedral(t.x, t.y, t.z);
    const auto y = std::int32_t(std::lround(std::clamp(o[1], -1.0f, 1.0f) * 16383.0f));
    return snorm16(o[0]) | (std::uint32_t(y) << 17) | (t.w < 0.0f ? 1u << 16 : 0u);
}

std::uint32_t pack_cone(const std::array<std::int8_t, 3>& axis, std::int8_t cutoff) {
    return std::uint32_t(std::uint8_t(axis[0])) | (std::uint32_t(std::uint8_t(axis[1])) << 8) |
           (std::uint32_t(std::uint8_t(axis[2])) << 16) | (std::uint32_t(std::uint8_t(cutoff)) << 24);
}

float span(const Vec3& a, const Vec3& b) {
    return std::sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y) + (a.z - b.z) * (a.z - b.z));
}

constexpr const char* kImportAgain = clusters::kImportAgain;

ClusterTables no_tables(std::string why, std::string fix) {
    ClusterTables out;
    out.why = std::move(why);
    out.fix = std::move(fix);
    return out;
}

clusters::Reader file_reader(const std::string& file) {
    return [file](std::uint64_t offset, std::uint64_t n) { return fs::read_range(file, offset, n); };
}

// load_cluster_tables, with the file it went to and its time also when it could not be used.
ClusterTables read_tables(const std::string& model, const ImportLimits& limits, std::string& used,
                          std::int64_t& usedTime) {
    // An export packs the file beside its model, which it may have packed in another form: no key to compare there.
    std::string file = model + clusters::kClusterExtension;
    // A displaced mesh (M129.5a) has one file, which its bake job made: nothing is built here.
    if (displacement::is_name(model)) {
        file = displacement::packed_path(model);
        if (!fs::exists(file)) file = displacement::cache_path(model);
        if (!fs::exists(file)) return no_tables("its cluster file is gone", "Save its displacement map again.");
    } else if (!fs::exists(file)) {
        const auto made = clusters::cluster_model(model, clusters::Mode::On, limits, {}, clusters::Make::Cached);
        if (!made) return no_tables(made.error().message, made.error().hint);
        if (made->file.empty()) return no_tables(made->why, made->fix);
        file = made->file;
    }
    used = file;
    usedTime = fs::modified_time(file);  // before it is read: a write while it is read is seen later
    const std::string again = kImportAgain;
    const std::int64_t size = fs::file_size(file);
    if (size < 0) return no_tables("its cluster file cannot be read", again);
    auto read = clusters::read_cluster_info(file_reader(file), std::uint64_t(size), file);
    if (!read) return no_tables("its cluster file is damaged: " + read.error().message, again);
    auto info = std::make_shared<const clusters::FileInfo>(std::move(*read));

    const std::size_t clusterCount = info->clusters.size();
    const std::size_t partCount = info->parts.size();
    const std::size_t groupCount = info->groups.size();
    const std::size_t pageCount = info->pages.size();
    if (!clusterCount || !partCount || info->slots.size() != clusterCount || !pageCount)
        return no_tables("its cluster file is empty", again);
    if (partCount > kClusterMaxParts)
        return no_tables(
            std::format("it has {} materials, more than the {} clusters are drawn with", partCount, kClusterMaxParts),
            "Join materials in the model.");

    ClusterTables out;
    out.attributes = info->attributes;
    out.joints = (out.attributes & clusters::kHasSkin) ? info->joints : 0u;
    out.stride = 4u + ((out.attributes & clusters::kHasTangents) ? 1u : 0u) +
                 ((out.attributes & clusters::kHasUv0) ? 2u : 0u) +
                 ((out.attributes & clusters::kHasColors) ? 1u : 0u) +
                 ((out.attributes & clusters::kHasColors1) ? 1u : 0u) + (out.joints ? 4u : 0u);
    if (out.joints && info->bones.size() != clusterCount) return no_tables("its cluster file is empty", again);
    out.clusters = std::uint32_t(clusterCount);
    out.sourceTriangles = info->sourceTriangles;
    out.boundsMin = info->boundsMin;
    out.boundsMax = info->boundsMax;
    out.residentPages = std::min(info->residentPages, std::uint32_t(pageCount));
    out.info = info;

    // The level of each cluster (of the group that made it), and the file page of the clusters each group replaces: one
    // page a group, which is what lets the pages come and go.
    std::vector<std::uint32_t> level(clusterCount, 0);
    constexpr std::uint32_t kNoPage = 0xffffffffu;
    out.groupPage.assign(groupCount, kNoPage);
    std::uint32_t levels = 1;
    std::uint64_t roots = 0;
    for (std::size_t i = 0; i < clusterCount; ++i) {
        const clusters::Cluster& c = info->clusters[i];
        const std::uint32_t page = info->slots[i].page;
        if (c.part >= partCount || c.group >= std::int64_t(groupCount) || c.parent >= std::int64_t(groupCount) ||
            c.vertexCount > 128u || c.triangleCount > 128u || page >= pageCount)
            return no_tables("its cluster file is damaged: a cluster points outside the file", again);
        if (c.group >= 0) level[i] = info->groups[std::size_t(c.group)].level;
        if (level[i] >= kClusterMaxLevels)
            return no_tables("its hierarchy has more levels than are drawn", "Split the model.");
        levels = std::max(levels, level[i] + 1);
        if (c.parent < 0) {
            ++roots;
            // A root is always drawn when nothing finer is: its page stays.
            if (page >= out.residentPages)
                return no_tables("its cluster file is damaged: a root cluster is outside the first pages", again);
        } else {
            std::uint32_t& at = out.groupPage[std::size_t(c.parent)];
            if (at != kNoPage && at != page)
                return no_tables("its cluster file is damaged: a group is split between two pages", again);
            at = page;
        }
    }
    for (std::uint32_t& page : out.groupPage)
        if (page == kNoPage) page = 0;  // a group no cluster names: it replaces nothing
    out.levels = levels;

    // The clusters in the order of their levels, so the kernel can pass over a level at a time.
    std::vector<std::uint32_t>& order = out.recordId;
    order.reserve(clusterCount);
    for (std::uint32_t l = 0; l < levels; ++l)
        for (std::uint32_t i = 0; i < clusterCount; ++i)
            if (level[i] == l) order.push_back(i);
    std::vector<std::uint32_t> record(clusterCount, 0);  // of each cluster of the file
    out.recordPage.resize(clusterCount);
    for (std::uint32_t n = 0; n < clusterCount; ++n) {
        record[order[n]] = n;
        out.recordPage[n] = info->slots[order[n]].page;
    }

    // Where every cluster goes within its page: whole clusters into sub pages of a slot, in the order of the file.
    out.pages.resize(pageCount);
    {
        std::vector<std::vector<std::uint32_t>> inPage(pageCount);
        for (std::uint32_t i = 0; i < clusterCount; ++i) inPage[info->slots[i].page].push_back(i);
        for (std::size_t p = 0; p < pageCount; ++p) {
            std::sort(inPage[p].begin(), inPage[p].end(),
                      [&](std::uint32_t a, std::uint32_t b) { return info->slots[a].index < info->slots[b].index; });
            ClusterFilePage& page = out.pages[p];
            page.records.reserve(inPage[p].size());
            for (const std::uint32_t i : inPage[p]) page.records.push_back(record[i]);
        }
    }
    out.places.resize(clusterCount);
    for (std::size_t p = 0; p < pageCount; ++p) {
        ClusterFilePage& page = out.pages[p];
        for (const std::uint32_t n : page.records) {
            const clusters::Cluster& c = info->clusters[order[n]];
            const std::uint32_t vertices = c.vertexCount * out.stride;
            const std::uint32_t words = vertices + c.triangleCount;
            if (page.subWords.empty() || page.subWords.back() + words > kClusterSlotWords) page.subWords.push_back(0);
            ClusterPlace& place = out.places[n];
            place.sub = std::uint32_t(page.subWords.size() - 1);
            place.vertexAt = page.subWords.back();
            place.triangleAt = place.vertexAt + vertices;
            page.subWords.back() += words;
        }
    }
    for (std::uint32_t g = 0; g < groupCount; ++g) out.pages[out.groupPage[g]].groups.push_back(g);

    // Which groups replace the clusters each group made, and the groups coarse first.
    {
        std::vector<std::vector<std::uint32_t>> above(groupCount);
        for (const clusters::Cluster& c : info->clusters)
            if (c.group >= 0 && c.parent >= 0) {
                if (info->groups[std::size_t(c.parent)].level <= info->groups[std::size_t(c.group)].level)
                    return no_tables("its cluster file is damaged: a group does not replace coarser clusters", again);
                above[std::size_t(c.group)].push_back(std::uint32_t(c.parent));
            }
        out.parentsAt.reserve(groupCount + 1);
        out.parentsAt.push_back(0);
        for (auto& v : above) {
            std::sort(v.begin(), v.end());
            v.erase(std::unique(v.begin(), v.end()), v.end());
            out.parents.insert(out.parents.end(), v.begin(), v.end());
            out.parentsAt.push_back(std::uint32_t(out.parents.size()));
        }
        out.groupOrder.resize(groupCount);
        std::iota(out.groupOrder.begin(), out.groupOrder.end(), 0u);
        std::stable_sort(out.groupOrder.begin(), out.groupOrder.end(), [&](std::uint32_t a, std::uint32_t b) {
            return info->groups[a].level > info->groups[b].level;
        });
    }

    const std::uint64_t boneWords = out.joints ? std::uint64_t(clusterCount) * kClusterBoneWords : 0u;
    const std::uint64_t total = kClusterHeaderWords + std::uint64_t(partCount + levels) * 4 + roots +
                                std::uint64_t(clusterCount) * kClusterRecordWords +
                                std::uint64_t(groupCount) * kClusterGroupWords + boneWords;
    out.words.assign(std::size_t(total), 0);
    out.parts.resize(partCount);
    std::vector<std::uint32_t>& w = out.words;
    const std::uint32_t partsAt = kClusterHeaderWords;
    const std::uint32_t levelsAt = partsAt + std::uint32_t(partCount) * 4;
    const std::uint32_t rootsAt = levelsAt + levels * 4;
    const std::uint32_t clustersAt = rootsAt + std::uint32_t(roots);
    const std::uint32_t groupsAt = clustersAt + std::uint32_t(clusterCount) * kClusterRecordWords;

    // The sphere every group and cluster of the mesh is inside: what the kernel bounds their errors on screen with.
    const Vec3 centre{(info->boundsMin.x + info->boundsMax.x) * 0.5f, (info->boundsMin.y + info->boundsMax.y) * 0.5f,
                      (info->boundsMin.z + info->boundsMax.z) * 0.5f};
    float radius = 0.0f;
    for (const clusters::Group& g : info->groups)
        radius = std::max(radius, span(g.sphere.center, centre) + g.sphere.radius);
    for (const clusters::Cluster& c : info->clusters)
        radius = std::max(radius, span(c.bounds.center, centre) + c.bounds.radius);
    radius = radius * 1.00001f + 1.0e-6f;

    const auto put = [&](std::uint32_t at, float v) { w[at] = std::bit_cast<std::uint32_t>(v); };
    w[0] = out.clusters;
    w[1] = std::uint32_t(groupCount);
    w[2] = std::uint32_t(partCount);
    w[3] = levels;
    w[4] = out.stride;
    w[5] = out.attributes;
    w[6] = clustersAt;
    w[7] = groupsAt;
    w[8] = levelsAt;
    w[9] = rootsAt;
    if (out.joints) {
        // The joints of each cluster, in the order of the records, after the groups.
        const std::uint32_t bonesAt = groupsAt + std::uint32_t(groupCount) * kClusterGroupWords;
        w[10] = bonesAt;
        w[11] = out.joints;
        for (std::uint32_t n = 0; n < order.size(); ++n) {
            const clusters::ClusterBones& b = info->bones[order[n]];
            const std::uint32_t at = bonesAt + n * kClusterBoneWords;
            w[at] = std::uint32_t(b.count) | (std::uint32_t(b.bones[0]) << 16);
            for (std::size_t k = 1; k < b.bones.size(); ++k)
                w[at + 1 + (k - 1) / 2] |= std::uint32_t(b.bones[k]) << (((k - 1) & 1u) * 16u);
        }
    }
    put(12, centre.x);
    put(13, centre.y);
    put(14, centre.z);
    put(15, radius);

    std::uint32_t rootAt = rootsAt;
    for (std::uint32_t p = 0; p < partCount; ++p) {
        ClusterPart& part = out.parts[p];
        part.material = info->parts[p].material;
        part.rootsOffset = rootAt;
        for (std::uint32_t n = 0; n < order.size(); ++n) {
            const clusters::Cluster& c = info->clusters[order[n]];
            if (c.part != p) continue;
            ++part.clusters;
            if (c.group < 0) ++part.leafClusters;
            if (c.parent < 0) w[rootAt++] = n;
        }
        part.rootsCount = rootAt - part.rootsOffset;
        w[partsAt + p * 4] = part.rootsOffset;
        w[partsAt + p * 4 + 1] = part.rootsCount;
        w[partsAt + p * 4 + 2] = part.leafClusters;
        w[partsAt + p * 4 + 3] = part.clusters;
    }

    constexpr float kNever = 3.0e38f;
    std::uint32_t first = 0;
    for (std::uint32_t l = 0; l < levels; ++l) {
        std::uint32_t end = first;
        float parentError = 0.0f, ownError = kNever;
        for (; end < order.size() && level[order[end]] == l; ++end) {
            const clusters::Cluster& c = info->clusters[order[end]];
            parentError = std::max(parentError, c.parent < 0 ? kNever : info->groups[std::size_t(c.parent)].error);
            ownError = std::min(ownError, c.group < 0 ? 0.0f : info->groups[std::size_t(c.group)].error);
        }
        w[levelsAt + l * 4] = first;
        w[levelsAt + l * 4 + 1] = end;
        put(levelsAt + l * 4 + 2, parentError);
        put(levelsAt + l * 4 + 3, end > first ? ownError : 0.0f);
        first = end;
    }

    for (std::uint32_t g = 0; g < groupCount; ++g) {
        const clusters::Group& group = info->groups[g];
        const std::uint32_t at = groupsAt + g * kClusterGroupWords;
        put(at, group.sphere.center.x);
        put(at + 1, group.sphere.center.y);
        put(at + 2, group.sphere.center.z);
        put(at + 3, group.sphere.radius);
        put(at + kGroupErrorWord, group.error);
        put(at + kGroupTrueErrorWord, group.error);
        w[at + kGroupPageWord] = out.groupPage[g];
    }

    for (std::uint32_t n = 0; n < order.size(); ++n) {
        const clusters::Cluster& c = info->clusters[order[n]];
        const std::uint32_t at = clustersAt + n * kClusterRecordWords;
        w[at] = std::uint32_t(c.group);
        w[at + 1] = std::uint32_t(c.parent);
        put(at + 2, c.bounds.center.x);
        put(at + 3, c.bounds.center.y);
        put(at + 4, c.bounds.center.z);
        put(at + 5, c.bounds.radius);
        w[at + 6] = pack_cone(c.coneAxis, c.coneCutoff);
        w[at + 9] = std::uint32_t(c.vertexCount) | (std::uint32_t(c.triangleCount) << 16);
        w[at + 10] = c.part | (std::uint32_t(c.wind) << 16);  // cluster_cull.glsl grows its sphere by the sway
        w[at + 11] = level[order[n]];
    }
    return out;
}

}  // namespace

ClusterTables load_cluster_tables(const std::string& model, const ImportLimits& limits) {
    std::string used;
    std::int64_t usedTime = -1;
    ClusterTables out = read_tables(model, limits, used, usedTime);
    out.file = std::move(used);
    out.fileTime = usedTime;
    return out;
}

std::vector<std::vector<std::uint32_t>> load_cluster_page(const ClusterTables& tables, std::uint32_t page,
                                                          std::string& why) {
    const auto fail = [&](std::string message) {
        why = std::move(message);
        return std::vector<std::vector<std::uint32_t>>{};
    };
    if (!tables.info || page >= tables.pages.size()) return fail("there is no such page");
    const clusters::FileInfo& info = *tables.info;
    auto bytes = clusters::read_cluster_page(file_reader(tables.file), info, page, tables.file);
    if (!bytes) return fail("its cluster file is damaged: " + bytes.error().message);

    const ClusterFilePage& layout = tables.pages[page];
    std::vector<std::vector<std::uint32_t>> out(layout.subWords.size());
    for (std::size_t s = 0; s < out.size(); ++s) out[s].assign(layout.subWords[s], 0);
    for (const std::uint32_t n : layout.records) {
        const std::uint32_t i = tables.recordId[n];
        const clusters::Cluster& c = info.clusters[i];
        const auto decoded = clusters::decode_cluster(info, *bytes, i);
        if (!decoded || decoded->positions.size() != c.vertexCount ||
            decoded->triangles.size() != c.triangleCount * 3u ||
            (tables.joints && (decoded->joints.size() != c.vertexCount || decoded->weights.size() != c.vertexCount)))
            return fail("its cluster file is damaged: a cluster cannot be decoded");
        const ClusterPlace& place = tables.places[n];
        std::vector<std::uint32_t>& w = out[place.sub];
        std::uint32_t at = place.vertexAt;
        const auto put = [&](float v) { w[at++] = std::bit_cast<std::uint32_t>(v); };
        for (std::size_t v = 0; v < decoded->positions.size(); ++v) {
            put(decoded->positions[v].x);
            put(decoded->positions[v].y);
            put(decoded->positions[v].z);
            w[at++] = pack_normal(decoded->normals[v]);
            if (tables.attributes & clusters::kHasTangents) w[at++] = pack_tangent(decoded->tangents[v]);
            if (tables.attributes & clusters::kHasUv0) {
                put(decoded->uv0[v].x);
                put(decoded->uv0[v].y);
            }
            if (tables.attributes & clusters::kHasColors) w[at++] = decoded->colors[v];
            if (tables.attributes & clusters::kHasColors1) w[at++] = decoded->colors1[v];
            if (tables.joints) {
                const auto two = [](std::uint16_t a, std::uint16_t b) {
                    return std::uint32_t(a) | (std::uint32_t(b) << 16);
                };
                const std::array<std::uint16_t, 4>& j = decoded->joints[v];
                const std::array<std::uint16_t, 4>& weight = decoded->weights[v];
                w[at++] = two(j[0], j[1]);
                w[at++] = two(j[2], j[3]);
                w[at++] = two(weight[0], weight[1]);
                w[at++] = two(weight[2], weight[3]);
            }
        }
        at = place.triangleAt;
        for (std::size_t t = 0; t < c.triangleCount; ++t) {
            const std::uint8_t* tri = &decoded->triangles[t * 3];
            if (tri[0] >= c.vertexCount || tri[1] >= c.vertexCount || tri[2] >= c.vertexCount)
                return fail("its cluster file is damaged: a triangle points outside its cluster");
            w[at++] = std::uint32_t(tri[0]) | (std::uint32_t(tri[1]) << 8) | (std::uint32_t(tri[2]) << 16);
        }
    }
    return out;
}

void usable_groups(const ClusterTables& tables, const std::vector<std::uint8_t>& resident,
                   std::vector<std::uint8_t>& usable) {
    usable.assign(tables.groupPage.size(), 0);
    for (const std::uint32_t g : tables.groupOrder) {
        const std::uint32_t page = tables.groupPage[g];
        bool can = page < resident.size() && resident[page] != 0;
        for (std::uint32_t k = tables.parentsAt[g]; can && k < tables.parentsAt[g + 1]; ++k)
            can = usable[tables.parents[k]] != 0;
        usable[g] = can ? 1 : 0;
    }
}

void apply_usable(const ClusterTables& tables, const std::vector<std::uint8_t>& usable,
                  std::vector<std::uint32_t>& words, std::vector<std::uint32_t>& changed) {
    if (!tables.info || words.size() != tables.words.size()) return;
    const clusters::FileInfo& info = *tables.info;
    const std::uint32_t groupsAt = words[7], levelsAt = words[8];
    constexpr float kNever = 3.0e38f;
    std::vector<float> smallest(tables.levels, kNever);
    for (std::uint32_t g = 0; g < usable.size(); ++g) {
        const std::uint32_t at = groupsAt + g * kClusterGroupWords + kGroupErrorWord;
        const float error = usable[g] ? info.groups[g].error : 0.0f;
        const std::uint32_t bits = std::bit_cast<std::uint32_t>(error);
        if (words[at] != bits) {
            words[at] = bits;
            changed.push_back(at);
        }
        // The level of the clusters this group made.
        const std::uint32_t l = info.groups[g].level;
        if (l < tables.levels) smallest[l] = std::min(smallest[l], error);
    }
    for (std::uint32_t l = 0; l < tables.levels; ++l) {
        const std::uint32_t at = levelsAt + l * 4 + 3;
        const float error = l == 0 || smallest[l] == kNever ? 0.0f : smallest[l];
        const std::uint32_t bits = std::bit_cast<std::uint32_t>(error);
        if (words[at] != bits) {
            words[at] = bits;
            changed.push_back(at);
        }
    }
}

}  // namespace fa::render
