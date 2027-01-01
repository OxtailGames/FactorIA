// shadow_tint.h: the programs, pipelines and draws of the shadows of what is not solid (M127.2).
#include "shadow_tint.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstddef>
#include <cstring>
#include <tuple>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/scene/particle_store.h"
#include "frame.h"
#include "fullscreen_gpu.h"
#include "gpu/sokol_shaders.h"
#include "mesh_batch.h"
#include "shadow_cascades.h"
#include "local_shadows.h"
#include "color_space.h"
#include "shader_cache.h"
#include "shaders/shadow_tint.glsl.h"

namespace fa::render {

static_assert(sizeof(TintScreen) == sizeof(shadow_tint_screen_params_t));

namespace {
float unit(float v) { return std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : 1.0f; }
}  // namespace

TintTerms tint_glass_terms(const Color& base, const PartTransmission& t, float metalness) {
    TintTerms out;
    const float pass = std::clamp(t.transmission, 0.0f, 1.0f) * (1.0f - std::clamp(metalness, 0.0f, 1.0f));
    const float tint[3] = {unit(base.r) * pass, unit(base.g) * pass, unit(base.b) * pass};
    const float ior = std::clamp(t.ior, 1.0f, 3.0f);
    const float r = (1.0f - ior) / (1.0f + ior);
    const float keep = 1.0f - r * r;  // what one surface does not reflect
    if (t.thickness <= 0.0f) {
        for (int i = 0; i < 3; ++i) out.factor[i] = tint[i] * keep;
        return out;
    }
    out.mode = 1.0f;
    for (int i = 0; i < 3; ++i) {
        out.factor[i] = tint[i];
        out.coef[i] = t.attenuationDistance > 0.0f
                          ? -std::log(std::clamp(t.attenuationColor[i], 1e-4f, 1.0f)) / t.attenuationDistance
                          : 0.0f;
    }
    out.coef[3] = keep;
    return out;
}

TintTerms tint_film_terms(const Color& base) {
    TintTerms out;
    out.factor[0] = unit(base.r);
    out.factor[1] = unit(base.g);
    out.factor[2] = unit(base.b);
    out.factor[3] = unit(base.a);
    out.mode = 2.0f;
    return out;
}

int place_tint_tiles(std::vector<TintView>& views) {
    int x = 0, y = 0, row = 0;
    for (TintView& v : views) {
        v.size = std::clamp(v.size, 1, kTintMapWidth);
        if (x + v.size > kTintMapWidth) {
            x = 0;
            y += row;
            row = 0;
        }
        v.x = x;
        v.y = y;
        x += v.size;
        row = std::max(row, v.size);
    }
    return y + row;
}

std::uint64_t gather_tint_casters(const MeshItem& mi, bool linear, TextureAsset* white, std::vector<TintCaster>& out) {
    const MeshRenderer& mr = *mi.mr;
    const MaterialAsset* mat = mi.material;
    // What the maps cannot draw as the main pass does (a pose, a shape or places of the GPU's own) casts as ever.
    if (!mi.mesh || !mr.castShadows || mr.solidShadow || mi.lodFade < 0.0f || mi.anim || mi.morph || mi.geoCache ||
        mi.geoAnim || mi.water || mi.terrain || mi.impostor || mi.shell || mr.instances > 0)
        return 0;
    if (mat && (!mat->ok || mat->full || !mat->buffers.empty())) return 0;
    const bool unlit = mr.unlit || (mat && mat->lighting == "unlit");
    std::uint64_t mask = 0;
    for (std::size_t p = 0; p < mi.mesh->parts.size() && p < 64; ++p) {
        const SubMesh& part = mi.mesh->parts[p];
        const PartTransmission pt = resolve_part_transmission(mr, part, linear);
        const float metalness = std::clamp(part.hasPbr ? part.metallic : mr.metallic, 0.0f, 1.0f);
        const bool glass = !unlit && pt.transmission > 0.0f && metalness < 1.0f;
        bool authored = false;
        const Color pc = part_base_color(mr, part, &authored);
        const float alpha = mr.color.a * pc.a;
        const bool film =
            !glass && mr.translucentShadow && (mat ? mat->alphaMode == "blend" : part.blended || alpha < 0.999f);
        if (!glass && !film) continue;
        // The colour the rays take (rt_scene.cpp) without the tint of the instance, which travels with it.
        Color base = to_scene(mr.color, linear) * (authored ? to_scene(pc, linear) : pc);
        base.a = alpha;
        TintCaster c;
        c.vertices = part.vb;
        c.vertexOffset = part.vertex_offset();
        c.indices = part.ib;
        c.indexOffset = part.ibOffset;
        c.indexCount = part.indexCount;
        TextureAsset* tex = white;
        if (film) tex = mi.tex ? mi.tex : part.texture ? part.texture : white;
        c.texture = tex->gpu_view();
        c.textureFix = tex == white ? 0 : tex->tex_fix(linear, true);
        c.terms = glass ? tint_glass_terms(base, pt, metalness) : tint_film_terms(base);
        c.uvScale[0] = mr.uvScale.x;
        c.uvScale[1] = mr.uvScale.y;
        c.model = mi.model;
        c.tint = pack_instance_tint(mi.tint);
        c.bmin = mi.bmin;
        c.bmax = mi.bmax;
        c.noCull = mi.noCull;
        out.push_back(c);
        mask |= std::uint64_t(1) << p;
    }
    return mask;
}

int tint_particle_step(int live, long long asked) {
    long long most = std::min(live, kTintParticleQuads);
    if (asked > kTintParticleFrame) most = most * kTintParticleFrame / asked;
    most = std::max(most, 1LL);
    return int((live + most - 1) / most);
}

void gather_tint_particles(World& world, Frame& f, std::vector<TintCaster>& out) {
    auto& all = world.particles();
    TextureAsset* white = f.assets->white();
    // The state of an emitter that is drawn, or null.
    const auto drawn = [&](Entity e, const ParticleEmitter& em) -> const ParticleEmitterState* {
        const ParticleEmitterState* st = all.find(e);
        const bool shown = st && !st->sim.empty() && !particle_screen_space(em) && entity_active(world, f, e) &&
                           f.mask.draws(world, e);
        return shown ? st : nullptr;
    };
    const auto casts = [](const ParticleEmitter& c, int live) {
        return c.castShadow && c.blend != BlendMode::Additive && live > 0;
    };
    // Many emitters share the frame's records: each gives up the same part of its own.
    long long asked = 0;
    world.each<ParticleEmitter>([&](Entity e, ParticleEmitter& em) {
        const ParticleEmitterState* st = drawn(e, em);
        for (int g = 0; st && g < st->sim.group_count(); ++g) {
            const int live = st->sim.live(g);
            if (casts(st->sim.group_emitter(g, em), live)) asked += std::min(live, kTintParticleQuads);
        }
    });
    if (asked == 0) return;
    world.each<ParticleEmitter>([&](Entity e, ParticleEmitter& em) {
        const ParticleEmitterState* st = drawn(e, em);
        if (!st) return;
        const ParticleSim& sim = st->sim;
        const Mat4 m = world.world_matrix(e);
        const Color tint = inherited_tint(world, f, e, true);
        for (int g = 0; g < sim.group_count(); ++g) {
            const ParticleEmitter& c = sim.group_emitter(g, em);
            const int live = sim.live(g);
            if (!casts(c, live)) continue;
            const ParticleStyle& style = sim.group_style(g);
            const bool soft = c.texture.empty() && !c.pixelMode;
            TextureAsset* tex = c.texture.empty() || c.pixelMode ? white : f.assets->texture(c.texture);
            const bool flipbook = !soft && !c.pixelMode && flipbook_frame_count(c) > 1;
            const float cw = float(tex->width) / float(std::max(1, c.flipbookColumns));
            const float ch = float(tex->height) / float(std::max(1, c.flipbookRows));
            const int step = tint_particle_step(live, asked);
            TintCaster caster;
            caster.quads.reserve(std::size_t((live + step - 1) / step));
            caster.texture = tex->gpu_view();
            caster.textureFix = tex == white ? 0 : tex->tex_fix(f.linear, true);
            caster.terms.mode = soft ? 3.0f : 4.0f;
            caster.model = Mat4::identity();
            caster.bmin = Vec3{1e30f, 1e30f, 1e30f};
            caster.bmax = caster.bmin * -1.0f;
            int at = 0;
            for (const Particle& p : sim.particles) {
                if (p.group != g || at++ % step != 0) continue;
                const float t = p.age / p.life;
                const float half = 0.5f * lerp(c.startSize, c.endSize, t) * style.size.eval_or(t, 1.0f) * p.sizeScale;
                Color colour = (style.color.empty() ? lerp(c.startColor, c.endColor, t) : style.color.eval(t)) * tint;
                const float alpha = std::clamp(colour.a * style.alpha.eval_or(t, 1.0f), 0.0f, 1.0f);
                if (!(half > 0.0f) || !(alpha > 0.0f)) continue;
                colour = to_scene(colour, f.linear);
                const Vec3 pos = em.worldSpace ? p.pos : m.transform_point(p.pos);
                Vec2 a{-1.0f, 1.0f}, b{1.0f, -1.0f};  // the soft dot
                if (!soft) {
                    if (flipbook) {
                        const FlipbookFrame fr = flipbook_frame(c, p.age, p.life, p.random);
                        a = tex->uv(float(fr.column) * cw, float(fr.row) * ch);
                        b = tex->uv(float(fr.column + 1) * cw, float(fr.row + 1) * ch);
                    } else {
                        a = tex->uv(0.0f, 0.0f);
                        b = tex->uv(float(tex->width), float(tex->height));
                    }
                }
                float sn = 0.0f, cs = 1.0f;
                det::sin_cos(radians(p.rotation), sn, cs);
                Mat4 q;
                const float record[16] = {pos.x, pos.y, pos.z, half, colour.r, colour.g, colour.b,    alpha,
                                          a.x,   a.y,   b.x,   b.y,  cs,       sn,       float(step), 0.0f};
                std::memcpy(q.m, record, sizeof record);
                caster.quads.push_back(q);
                const Vec3 reach{half * 1.415f, half * 1.415f, half * 1.415f};
                caster.bmin = min(caster.bmin, pos - reach);
                caster.bmax = max(caster.bmax, pos + reach);
            }
            if (!caster.quads.empty()) out.push_back(std::move(caster));
        }
    });
}

// The draws of the plan's views: the casters each one sees, those of one mesh part and material as one instanced draw.
static void build_tint_draws(ShadowTintPlan& plan, const std::vector<TintCaster>& casters, bool zeroToOne) {
    plan.draws.clear();
    plan.instanceData.clear();
    // Casters that differ only in where they stand (and in their tint) share a draw: sorted by all the rest, the casters of a
    // group are neighbours, in the order they were gathered. An emitter is a group of its own.
    const auto order = [&](std::size_t x, std::size_t y) {
        const TintCaster &a = casters[x], &b = casters[y];
        const auto key = [](const TintCaster& c) {
            return std::make_tuple(c.quads.empty(), c.vertices.id, c.vertexOffset, c.indices.id, c.indexOffset,
                                   c.indexCount, c.texture.id, c.textureFix, std::bit_cast<std::uint32_t>(c.uvScale[0]),
                                   std::bit_cast<std::uint32_t>(c.uvScale[1]));
        };
        const auto ka = key(a), kb = key(b);
        if (ka != kb) return ka < kb ? -1 : 1;
        return std::memcmp(&a.terms, &b.terms, sizeof a.terms);
    };
    std::vector<std::size_t> sorted(casters.size());
    for (std::size_t i = 0; i < casters.size(); ++i) sorted[i] = i;
    std::sort(sorted.begin(), sorted.end(), [&](std::size_t x, std::size_t y) {
        const int c = order(x, y);
        return c != 0 ? c < 0 : x < y;
    });
    struct Group {
        std::size_t begin, end;  // of `sorted`
    };
    std::vector<Group> groups;
    for (std::size_t i = 0; i < sorted.size(); ++i) {
        const bool joins = !groups.empty() && casters[sorted[i]].quads.empty() && order(sorted[i - 1], sorted[i]) == 0;
        if (joins)
            groups.back().end = i + 1;
        else
            groups.push_back({i, i + 1});
    }
    std::sort(groups.begin(), groups.end(),
              [&](const Group& a, const Group& b) { return sorted[a.begin] < sorted[b.begin]; });
    // The particles' records are uploaded once, whatever the number of views that draw them.
    std::vector<int> recordsAt(casters.size(), 0);
    for (std::size_t i = 0; i < casters.size(); ++i) {
        recordsAt[i] = int(plan.instanceData.size() * sizeof(Mat4));
        plan.instanceData.insert(plan.instanceData.end(), casters[i].quads.begin(), casters[i].quads.end());
    }
    for (std::size_t v = 0; v < plan.views.size(); ++v) {
        const auto seen = [&](const TintCaster& c) {
            return c.noCull || box_in_frustum(plan.views[v].viewProj, zeroToOne, c.bmin, c.bmax, c.model);
        };
        for (const Group& group : groups) {
            const std::size_t first = sorted[group.begin];
            const TintCaster& c = casters[first];
            TintDraw d;
            d.instanceOffset = int(plan.instanceData.size() * sizeof(Mat4));
            if (!c.quads.empty() && seen(c)) {
                d.particles = true;
                d.instanceOffset = recordsAt[first];
                d.instances = int(c.quads.size());
            }
            for (std::size_t i = group.begin; c.quads.empty() && i < group.end; ++i) {
                const TintCaster& one = casters[sorted[i]];
                if (!seen(one)) continue;
                Mat4 m = one.model;
                set_instance_extra(m, -1, -1, one.tint);
                plan.instanceData.push_back(m);
                ++d.instances;
            }
            if (d.instances == 0) continue;
            d.vertices = c.vertices;
            d.vertexOffset = c.vertexOffset;
            d.indices = c.indices;
            d.indexOffset = c.indexOffset;
            d.indexCount = c.indexCount;
            d.tintView = int(v);
            d.texture = c.texture;
            d.textureFix = c.textureFix;
            d.terms = c.terms;
            d.uvScale[0] = c.uvScale[0];
            d.uvScale[1] = c.uvScale[1];
            d.centre = (c.bmin + c.bmax) * 0.5f;
            plan.draws.push_back(d);
        }
    }
}

// Sample matrix of a view in the maps' image: world -> (texel x, texel y, depth 0..1), before the divide by w.
static void tint_matrix(float* out, const TintView& v, int width, int height, bool zeroToOne, bool isGl) {
    CascadeFit fit;
    fit.viewProj = v.viewProj;
    Mat4 m = shadow_sample_matrix(fit, ShadowTile{v.x, v.y, v.size}, width, height, zeroToOne, isGl);
    for (int c = 0; c < 4; ++c) {
        m.at(c, 0) *= float(width);
        m.at(c, 1) *= float(height);
    }
    std::memcpy(out, m.m, sizeof(float) * 16);
}

static void tint_rect(float* out, const TintView& v, int height, bool isGl) {
    const float y0 = float(isGl ? height - v.y - v.size : v.y);
    out[0] = float(v.x);
    out[1] = y0;
    out[2] = float(v.x + v.size);
    out[3] = y0 + float(v.size);
}

void plan_tint_views(ShadowTintPlan& plan, const TintViewsIn& in, const std::vector<TintCaster>& casters) {
    plan = ShadowTintPlan{};
    if (casters.empty()) return;
    // The lights that have a caster within their range, the most important first.
    std::vector<const TintLight*> lights;
    for (const TintLight& l : in.lights) {
        bool reached = false;
        for (const TintCaster& c : casters) {
            const Vec3 centre = c.model.transform_point((c.bmin + c.bmax) * 0.5f);
            float scale = 0.0f;
            for (int a = 0; a < 3; ++a)
                scale = std::max(scale, length(Vec3{c.model.at(a, 0), c.model.at(a, 1), c.model.at(a, 2)}));
            reached = c.noCull || length(centre - l.position) <= l.range + 0.5f * length(c.bmax - c.bmin) * scale;
            if (reached) break;
        }
        if (reached) lights.push_back(&l);
    }
    std::stable_sort(lights.begin(), lights.end(),
                     [](const TintLight* a, const TintLight* b) { return a->importance > b->importance; });
    if (lights.size() > std::size_t(kTintLocalLights)) lights.resize(std::size_t(kTintLocalLights));
    int localViews = 0;
    for (const TintLight* l : lights) localViews += l->cube ? 6 : 1;
    const int localSize = std::min(in.localTile, localViews > 6 ? 256 : 512);
    for (int c = 0; c < std::min(in.sunCascades, 4); ++c) {
        TintView v;
        v.size = in.sunTile;
        v.viewProj = in.sunViewProj[c];
        v.light[0] = -in.sunDirection.x;  // the way the light travels
        v.light[1] = -in.sunDirection.y;
        v.light[2] = -in.sunDirection.z;
        plan.views.push_back(v);
    }
    const std::size_t sunViews = plan.views.size();
    for (const TintLight* l : lights)
        for (int f = 0; f < (l->cube ? 6 : 1); ++f) {
            Vec3 fwd, up;
            float tanHalf = 1.0f;
            if (l->cube) {
                const CubeFace face = cube_face_basis(f);
                fwd = face.forward;
                up = face.up;
            } else {
                spot_tile_basis(l->direction, fwd, up);
                tanHalf = std::tan(radians(l->spotAngle));
            }
            TintView v;
            v.size = localSize;
            v.viewProj = fit_local_tile(l->position, fwd, up, tanHalf, localSize, l->range, in.zeroToOne).viewProj;
            v.light[0] = l->position.x;
            v.light[1] = l->position.y;
            v.light[2] = l->position.z;
            v.light[3] = 1.0f;
            plan.views.push_back(v);
        }
    build_tint_draws(plan, casters, in.zeroToOne);
    if (plan.draws.empty()) {
        plan = ShadowTintPlan{};
        return;
    }
    // A view no caster is in has no map.
    std::vector<int> place(plan.views.size(), -1);
    std::vector<TintView> used;
    for (const TintDraw& d : plan.draws) place[std::size_t(d.tintView)] = 0;
    for (std::size_t v = 0; v < plan.views.size(); ++v)
        if (place[v] == 0) {
            place[v] = int(used.size());
            used.push_back(plan.views[v]);
        }
    for (TintDraw& d : plan.draws) d.tintView = place[std::size_t(d.tintView)];
    // A map that only particles are in needs no more texels than a soft cloud has detail.
    std::vector<char> solid(used.size(), 0);
    for (const TintDraw& d : plan.draws)
        if (!d.particles) solid[std::size_t(d.tintView)] = 1;
    for (std::size_t v = 0; v < used.size(); ++v)
        if (!solid[v])
            used[v].size = std::min(used[v].size, used[v].light[3] > 0.5f ? kTintParticleTile / 2 : kTintParticleTile);
    plan.height = place_tint_tiles(used);
    plan.width = kTintMapWidth;
    plan.views = std::move(used);

    TintScreen& s = plan.screen;
    std::memcpy(s.invViewProj, in.invViewProj.m, sizeof s.invViewProj);
    const Vec3 fwd = normalize(in.forward);
    s.eye[0] = in.eye.x;
    s.eye[1] = in.eye.y;
    s.eye[2] = in.eye.z;
    s.eye[3] = 0.03f;
    s.fwd[0] = fwd.x;
    s.fwd[1] = fwd.y;
    s.fwd[2] = fwd.z;
    s.fwd[3] = -dot(fwd, in.eye);
    s.size[0] = float(in.width);
    s.size[1] = float(in.height);
    s.size[2] = in.isGl ? 1.0f : 0.0f;
    for (std::size_t c = 0; c < sunViews; ++c) {
        s.split[c] = in.sunSplits[c];
        if (place[c] < 0) continue;
        const TintView& v = plan.views[std::size_t(place[c])];
        tint_matrix(s.sunMat[c], v, plan.width, plan.height, in.zeroToOne, in.isGl);
        tint_rect(s.sunRect[c], v, plan.height, in.isGl);
        plan.sun = true;
    }
    if (plan.sun) {
        s.sunDir[0] = in.sunDirection.x;
        s.sunDir[1] = in.sunDirection.y;
        s.sunDir[2] = in.sunDirection.z;
        s.sunDir[3] = float(sunViews);
    }
    std::size_t next = sunViews;
    for (const TintLight* l : lights) {
        const int tiles = l->cube ? 6 : 1;
        const std::size_t first = next;
        next += std::size_t(tiles);
        bool drawn = false;
        for (int f = 0; f < tiles; ++f) drawn = drawn || place[first + std::size_t(f)] >= 0;
        if (!drawn) continue;
        const int slot = plan.locals++;
        plan.localLight[std::size_t(slot)] = l->light;
        s.lightPos[slot][0] = l->position.x;
        s.lightPos[slot][1] = l->position.y;
        s.lightPos[slot][2] = l->position.z;
        s.lightPos[slot][3] = float(tiles);
        for (int f = 0; f < tiles; ++f) {
            const int at = place[first + std::size_t(f)];
            if (at < 0) continue;
            const TintView& v = plan.views[std::size_t(at)];
            tint_matrix(s.lightMat[slot * 6 + f], v, plan.width, plan.height, in.zeroToOne, in.isGl);
            tint_rect(s.lightRect[slot * 6 + f], v, plan.height, in.isGl);
        }
    }
    plan.on = true;
}

bool ShadowTint::ready(gpu::Device& device) {
    if (state_ != 0) return state_ > 0;
    state_ = -1;
    device_ = &device;
    const gpu::PixelFormatCaps maps = device.pixel_format_caps(maps_format().color);
    const gpu::PixelFormatCaps image = device.pixel_format_caps(screen_format().color);
    if (!maps.render || !maps.blend || !image.render) {
        FA_WARN("render", "This GPU cannot draw coloured shadows from shadow maps: translucent meshes cast solid "
                          "shadows. Hint: render.supports {{\"feature\": \"translucentShadows\"}} says why.");
        return false;
    }
    casterShader_ =
        make_shader(device, gpu::generated_shader_desc(device, shadow_tint_caster_shader_desc), "shadow_tint_caster");
    particleShader_ = make_shader(device, gpu::generated_shader_desc(device, shadow_tint_particle_shader_desc),
                                  "shadow_tint_particle");
    screenShader_ =
        make_shader(device, gpu::generated_shader_desc(device, shadow_tint_screen_shader_desc), "shadow_tint_screen");
    if (casterShader_.id && screenShader_.id && device.state(casterShader_) == gpu::ResourceState::Valid &&
        device.state(screenShader_) == gpu::ResourceState::Valid) {
        gpu::PipelineDesc d{};
        d.shader = casterShader_;
        d.layout.buffers[0].stride = sizeof(MeshVertex);
        auto attr = [&d](int at, gpu::VertexFormat format, int offset, int buffer) {
            d.layout.attrs[at].format = format;
            d.layout.attrs[at].offset = offset;
            d.layout.attrs[at].bufferIndex = buffer;
        };
        attr(ATTR_shadow_tint_caster_pos, gpu::VertexFormat::Float3, 0, 0);
        attr(ATTR_shadow_tint_caster_uv0, gpu::VertexFormat::Float2, int(offsetof(MeshVertex, u)), 0);
        attr(ATTR_shadow_tint_caster_color0, gpu::VertexFormat::Ubyte4N, int(offsetof(MeshVertex, color)), 0);
        d.layout.buffers[1].stride = kMeshInstanceBytes;
        d.layout.buffers[1].stepFunc = gpu::VertexStep::PerInstance;
        for (int i = 0; i < 4; ++i) attr(ATTR_shadow_tint_caster_inst_m0 + i, gpu::VertexFormat::Float4, i * 16, 1);
        d.indexType = gpu::IndexType::Uint32;
        d.cullMode = gpu::CullMode::None;
        d.faceWinding = gpu::FaceWinding::Ccw;
        d.depth.compare = gpu::CompareFunc::Always;
        d.depth.writeEnabled = false;
        d.depth.pixelFormat = gpu::PixelFormat::None;
        d.colors[0].pixelFormat = maps_format().color;
        // The optical depths add up, so the order of the casters does not matter; alpha keeps the first one (1 - depth).
        d.colors[0].blend.enabled = true;
        d.colors[0].blend.srcFactorRgb = gpu::BlendFactor::One;
        d.colors[0].blend.dstFactorRgb = gpu::BlendFactor::One;
        d.colors[0].blend.srcFactorAlpha = gpu::BlendFactor::One;
        d.colors[0].blend.dstFactorAlpha = gpu::BlendFactor::One;
        d.colors[0].blend.opAlpha = gpu::BlendOp::Max;
        d.sampleCount = 1;
        d.label = "shadow-tint-caster";
        caster_ = device.make_pipeline(d);
        d.shader = particleShader_;
        d.layout = gpu::VertexLayout{};  // (GCC 13 refuses a bare {} here)
        d.layout.buffers[0].stride = kMeshInstanceBytes;
        d.layout.buffers[0].stepFunc = gpu::VertexStep::PerInstance;
        for (int i = 0; i < 4; ++i) attr(ATTR_shadow_tint_particle_inst_m0 + i, gpu::VertexFormat::Float4, i * 16, 0);
        d.indexType = gpu::IndexType::None;
        d.label = "shadow-tint-particle";
        if (particleShader_.id && device.state(particleShader_) == gpu::ResourceState::Valid)
            particle_ = device.make_pipeline(d);
        screen_ = make_triangle_pipeline(device, screenShader_, screen_format(), "shadow-tint-screen",
                                         ATTR_shadow_tint_screen_pos);
    }
    if (caster_.id && particle_.id && device.state(particle_) == gpu::ResourceState::Valid && screen_.id &&
        device.state(caster_) == gpu::ResourceState::Valid && device.state(screen_) == gpu::ResourceState::Valid) {
        state_ = 1;
        return true;
    }
    FA_WARN("render", "The programs of the coloured shadows could not be made on this device: translucent meshes cast "
                      "solid shadows. Hint: update the graphics driver; render.stats says what runs.");
    release();
    state_ = -1;
    return false;
}

void ShadowTint::release() {
    if (!device_) return;
    gpu::Device& device = *device_;
    if (caster_.id) device.destroy_pipeline(caster_);
    if (particle_.id) device.destroy_pipeline(particle_);
    if (screen_.id) device.destroy_pipeline(screen_);
    if (casterShader_.id) device.destroy_shader(casterShader_);
    if (particleShader_.id) device.destroy_shader(particleShader_);
    if (screenShader_.id) device.destroy_shader(screenShader_);
    caster_ = particle_ = screen_ = {};
    casterShader_ = particleShader_ = screenShader_ = {};
    state_ = 0;
    device_ = nullptr;
}

void ShadowTint::draw_maps(gpu::CommandList& list, const ShadowTintPlan& plan, gpu::Sampler sampler, int& drawCalls) {
    for (const TintDraw& d : plan.draws) {
        list.set_pipeline(d.particles ? particle_ : caster_);
        const TintView& v = plan.views[std::size_t(d.tintView)];
        list.set_viewport(v.x, v.y, v.size, v.size, true);
        list.set_scissor(v.x, v.y, v.size, v.size, true);
        gpu::Bindings b;
        if (d.particles) {
            b.vertexBuffers[0] = plan.instances;
            b.vertexBufferOffsets[0] = d.instanceOffset;
        } else {
            b.vertexBuffers[0] = d.vertices;
            b.vertexBufferOffsets[0] = d.vertexOffset;
            b.vertexBuffers[1] = plan.instances;
            b.vertexBufferOffsets[1] = d.instanceOffset;
            b.indexBuffer = d.indices;
            b.indexBufferOffset = d.indexOffset;
        }
        b.views[VIEW_shadow_tint_base_tex] = d.texture;
        b.samplers[SMP_shadow_tint_base_smp] = sampler;
        list.set_bindings(b);
        shadow_tint_caster_vs_params_t vu{};
        for (int c = 0; c < 4; ++c)
            for (int r = 0; r < 4; ++r) vu.light_vp[c * 4 + r] = v.viewProj.at(c, r);
        vu.uv_scale[0] = d.uvScale[0];
        vu.uv_scale[1] = d.uvScale[1];
        vu.centre[0] = d.centre.x;
        vu.centre[1] = d.centre.y;
        vu.centre[2] = d.centre.z;
        if (d.particles) std::memcpy(vu.centre, v.light, sizeof vu.centre);
        list.set_uniforms(UB_shadow_tint_caster_vs_params, gpu::Range{&vu, sizeof vu});
        shadow_tint_caster_fs_params_t fu{};
        std::memcpy(fu.factor, d.terms.factor, sizeof fu.factor);
        std::memcpy(fu.coef, d.terms.coef, sizeof fu.coef);
        std::memcpy(fu.light, v.light, sizeof fu.light);
        fu.mode[0] = d.terms.mode;
        fu.mode[1] = float(d.textureFix);
        list.set_uniforms(UB_shadow_tint_caster_fs_params, gpu::Range{&fu, sizeof fu});
        list.draw(0, d.particles ? 6 : d.indexCount, d.instances);
        ++drawCalls;
    }
}

void ShadowTint::draw_screen(gpu::CommandList& list, const ShadowTintPlan& plan, gpu::Buffer triangle,
                             gpu::View prepass, gpu::View maps, gpu::Sampler nearest, int& drawCalls) {
    list.set_pipeline(screen_);
    gpu::Bindings b;
    b.vertexBuffers[0] = triangle;
    b.views[VIEW_shadow_tint_pre_tex] = prepass;
    b.views[VIEW_shadow_tint_maps_tex] = maps;
    b.samplers[SMP_shadow_tint_point_smp] = nearest;
    list.set_bindings(b);
    shadow_tint_screen_params_t u;
    std::memcpy(&u, &plan.screen, sizeof u);
    list.set_uniforms(UB_shadow_tint_screen_params, gpu::Range{&u, sizeof u});
    list.draw(0, 3, 1);
    ++drawCalls;
}

}  // namespace fa::render
