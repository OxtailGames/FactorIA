// Mesh step of an export (export.meshes of factoria.json, the import settings quantize and compress of assets.json): every
// shipped .glb and .gltf is rewritten with KHR_mesh_quantization and EXT_meshopt_compression (fa/scene/gltf_compress.h), or kept
// as it is. The result of a file is kept in <cacheDir> under the SHA-256 of its content and of the steps, so a second export
// encodes nothing. A file that cannot be rewritten (damaged, nothing to gain) ships as it is; a damaged one adds a warning.
//
// A .gltf keeps its names: the rewritten JSON and the new .bin replace the old two under the same paths, so scenes, prefabs and
// the other files that name them keep working. A .bin that more than one .gltf names stays as it is (rewriting it for one file
// would break the other).
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <map>
#include <set>

#include "assets_internal.h"
#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/perf.h"
#include "fa/scene/gltf_compress.h"
#include "fa/scene/gltf_mesh.h"
#include "setup_internal.h"

namespace fa::export_detail {

namespace {

// Part of every cache key: bump it when the encoder or its choices change.
constexpr const char* kCacheTag = "fa-meshes-3 meshopt-1.3";
// A model smaller than this is not worth the extension's overhead (its JSON grows by about 400 bytes).
constexpr std::size_t kMinBytes = 4096;

std::string setting(const Json& s, const char* key) {
    const auto it = s.find(key);
    return it != s.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// What the cache keeps of one file: the outcome, so a second export reports the same.
struct Outcome {
    bool changed = false, quantized = false, compressed = false;
    std::uint64_t before = 0, after = 0, meshesQuantized = 0;
    bool loadMeasured = false;  // loadMs* hold a measurement (a cache entry of an older version has none)
    double loadMsBefore = 0, loadMsAfter = 0;
    std::vector<std::string> notes;
};

Json to_json(const Outcome& o) {
    return Json::object({{"changed", o.changed},
                         {"quantized", o.quantized},
                         {"compressed", o.compressed},
                         {"before", o.before},
                         {"after", o.after},
                         {"meshesQuantized", o.meshesQuantized},
                         {"loadMeasured", o.loadMeasured},
                         {"loadMsBefore", o.loadMsBefore},
                         {"loadMsAfter", o.loadMsAfter},
                         {"notes", o.notes}});
}

std::optional<Outcome> outcome_of(const Json& j) {
    if (!j.is_object()) return std::nullopt;
    auto flag = [&](const char* k) { return j.contains(k) && j[k].is_boolean() && j[k].get<bool>(); };
    auto whole = [&](const char* k) -> std::uint64_t {
        return j.contains(k) && j[k].is_number_unsigned() ? j[k].get<std::uint64_t>() : 0;
    };
    Outcome o;
    o.changed = flag("changed");
    o.quantized = flag("quantized");
    o.compressed = flag("compressed");
    o.before = whole("before");
    o.after = whole("after");
    o.meshesQuantized = whole("meshesQuantized");
    o.loadMeasured = flag("loadMeasured");
    auto ms = [&](const char* k) {
        return j.contains(k) && j[k].is_number() ? std::max(0.0, j[k].get<double>()) : 0.0;
    };
    o.loadMsBefore = ms("loadMsBefore");
    o.loadMsAfter = ms("loadMsAfter");
    if (j.contains("notes") && j["notes"].is_array())
        for (const Json& n : j["notes"])
            if (n.is_string() && o.notes.size() < 8) o.notes.push_back(n.get<std::string>());
    return o;
}

// The project-relative path of the .bin a .gltf names, or "" when it names none that can be replaced (a data URI, an address, a
// percent-escaped or parent-relative path, no uri at all, more than one buffer).
std::string bin_path_of(const std::string& gltfPath, const std::string& json) {
    auto doc = parse_json(json, gltfPath);
    if (!doc.ok() || !doc->is_object() || !doc->contains("buffers") || !(*doc)["buffers"].is_array() ||
        (*doc)["buffers"].size() != 1)
        return {};
    const Json& b = (*doc)["buffers"][0];
    if (!b.is_object() || !b.contains("uri") || !b["uri"].is_string()) return {};
    const std::string uri = b["uri"].get<std::string>();
    if (uri.empty() || uri.find('%') != std::string::npos || uri.find(':') != std::string::npos || uri[0] == '/' ||
        uri.find('\\') != std::string::npos)
        return {};
    const stdfs::path joined =
        (fs::path_from_utf8(gltfPath).parent_path() / fs::path_from_utf8(uri)).lexically_normal();
    const std::string rel = generic(joined);
    if (rel.empty() || rel.starts_with("../") || rel == "..") return {};
    return rel;
}

// The median CPU time in milliseconds (one decimal) of decoding a model with the glTF reader of the engine, which is what a game
// does when it loads it. Up to 5 decodes of the file, and the repeats stop once they would add up to more than about a second of
// CPU: the FIRST decode always runs, so a file that takes 3 s to decode costs 3 s (and the export decodes the project's copy and
// the shipped one, so twice that). Never the wall clock, and the CPU time of THIS thread only (the editor draws on another thread
// while an export runs: process_cpu_seconds would count it). A file the reader refuses gives 0 and `why` says so. A model that
// decodes in less than the clock's step (a few ms on Windows) honestly reports 0.
constexpr int kLoadRuns = 5;
constexpr double kLoadBudgetSeconds = 1.0;

double load_ms(const stdfs::path& file, const ImportLimits& limits, std::string& why) {
    const std::string utf8 = fs::path_to_utf8(file);
    std::vector<double> times;
    int runs = kLoadRuns;
    for (int i = 0; i < runs; ++i) {
        const double t0 = thread_cpu_seconds();
        auto r = read_gltf_mesh(utf8, limits);
        const double dt = std::max(0.0, thread_cpu_seconds() - t0);
        if (!r.ok()) {
            why = r.error().message;
            return 0;
        }
        times.push_back(dt);
        if (i == 0 && dt * kLoadRuns > kLoadBudgetSeconds)
            runs = std::max(1, std::min(kLoadRuns, int(kLoadBudgetSeconds / dt)));
    }
    std::sort(times.begin(), times.end());
    const double median =
        times.size() % 2 ? times[times.size() / 2] : (times[times.size() / 2 - 1] + times[times.size() / 2]) / 2.0;
    return std::round(median * 1e4) / 10.0;
}

}  // namespace

Result<void> convert_meshes(ExportAssets& ea) {
    const MeshExportSettings& meshes = ea.project.settings.meshes;
    std::vector<std::string> models;
    for (const std::string& f : ea.files) {
        const std::string ext = fs::extension(f);
        if (assets::kind_of(f) == assets::AssetKind::Model && (ext == ".glb" || ext == ".gltf")) models.push_back(f);
    }
    if (models.empty()) return {};
    const ImportLimits limits = assets_detail::project_import_limits_or_default(ea.project.dir);

    // Which .gltf names which .bin: a .bin of two files is not rewritten.
    std::map<std::string, std::string> binOf;  // .gltf -> .bin ("" = none)
    std::map<std::string, int> binUsers;
    std::map<std::string, std::string> jsonOf;
    for (const std::string& m : models) {
        if (fs::extension(m) != ".gltf") continue;
        auto text = read_file(ea.project.dir / fs::path_from_utf8(m));
        if (!text) continue;
        const std::string bin = bin_path_of(m, *text);
        binOf[m] = bin;
        if (!bin.empty()) ++binUsers[bin];
        jsonOf[m] = std::move(*text);
    }

    std::set<std::string> usedCache;
    for (const std::string& path : models) {
        const Json import = assets::import_settings(ea.manifest, path);
        auto mode = [&](const char* key, const std::string& projectMode) {
            const std::string v = setting(import, key);
            if (v == "auto" || v == "on" || v == "off") return v;
            if (!v.empty())
                ea.report.warnings.push_back(
                    path + ": the import setting " + key + " is \"" + v +
                    "\", which is not \"auto\", \"on\" or \"off\"; the project's export.meshes." + key + " (\"" +
                    projectMode + "\") is used");
            return projectMode;
        };
        const bool quantize = mesh_step_enabled(mode("quantize", meshes.quantize), true, ea.platform);
        const bool compress = mesh_step_enabled(mode("compress", meshes.compress), false, ea.platform);
        if (!quantize && !compress) continue;

        const bool isGltf = fs::extension(path) == ".gltf";
        std::string binPath;
        std::string first, second;  // the file (a .glb, or the .gltf's JSON) and the .bin
        if (isGltf) {
            auto it = jsonOf.find(path);
            if (it == jsonOf.end()) continue;  // not readable: the pack step reports it
            binPath = binOf[path];
            if (binPath.empty() || binUsers[binPath] != 1 ||
                std::find(ea.files.begin(), ea.files.end(), binPath) == ea.files.end()) {
                if (!binPath.empty() && binUsers[binPath] > 1)
                    ea.report.warnings.push_back(
                        path + " ships as it is: its buffer " + binPath +
                        " is also used by another .gltf, and rewriting it would break that file");
                continue;  // embedded data, or a buffer the export does not hold: nothing to replace
            }
            first = it->second;
            auto bin = read_file(ea.project.dir / fs::path_from_utf8(binPath));
            if (!bin) continue;
            second = std::move(*bin);
        } else {
            auto bytes = read_file(ea.project.dir / fs::path_from_utf8(path));
            if (!bytes) continue;
            first = std::move(*bytes);
        }

        Sha256 h;
        h.update(std::string_view(kCacheTag));
        h.update(std::string_view(quantize ? "q1" : "q0"));
        h.update(std::string_view(compress ? "c1" : "c0"));
        h.update(std::string_view(isGltf ? "gltf" : "glb"));
        const std::uint64_t firstSize = first.size();
        h.update(&firstSize, sizeof firstSize);
        h.update(first);
        h.update(second);
        const std::string key = h.finish_hex();
        const std::string metaName = "mesh-" + key + ".json";
        const std::string mainName = "mesh-" + key + (isGltf ? ".gltf" : ".glb");
        const std::string binName = "mesh-" + key + ".bin";
        const stdfs::path metaFile = ea.cacheDir / metaName, mainFile = ea.cacheDir / mainName,
                          binFile = ea.cacheDir / binName;
        usedCache.insert(metaName);
        usedCache.insert(mainName);
        usedCache.insert(binName);

        std::optional<Outcome> outcome;
        bool fresh = false;
        std::error_code ec;
        if (stdfs::exists(os_path(metaFile), ec)) {  // the name carries the hash of what the files hold
            if (auto text = read_file(metaFile)) {
                auto parsed = parse_json(*text, metaName);
                if (parsed.ok()) outcome = outcome_of(*parsed);
            }
            if (outcome && outcome->changed &&
                (!stdfs::exists(os_path(mainFile), ec) || (isGltf && !stdfs::exists(os_path(binFile), ec))))
                outcome.reset();  // a file of the pair went missing: encode again
        }
        if (!outcome) {
            GltfCompressOptions o;
            o.quantize = quantize;
            o.compress = compress;
            o.minBytes = kMinBytes;
            o.path = path;
            o.limits = limits;
            Result<GltfCompressed> r = isGltf ? compress_gltf(first, second, o) : compress_glb(first, o);
            Outcome out;
            out.before = first.size() + second.size();
            out.after = out.before;
            if (!r.ok()) {
                ea.report.warnings.push_back(path + " ships as it is: it could not be compressed (" +
                                             r.error().message + (r.error().hint.empty() ? "" : " " + r.error().hint) +
                                             ")");
                continue;  // not cached: the file may be fixed, and the warning must come back every export
            }
            out.notes = r->notes;
            const std::uint64_t after = r->bytes.size() + r->bin.size();
            if (r->changed && after < out.before) {
                std::string why;
                const bool ok = write_file(mainFile, r->bytes, &why) && (!isGltf || write_file(binFile, r->bin, &why));
                if (!ok) {
                    ea.report.warnings.push_back(path + " ships as it is: the rewritten model could not be written (" +
                                                 why + ")");
                    continue;
                }
                out.changed = true;
                out.quantized = r->quantized;
                out.compressed = r->compressed;
                out.meshesQuantized = r->meshesQuantized;
                out.after = after;
            } else if (r->changed) {
                out.notes.push_back("the rewritten file was not smaller");
            }
            fresh = true;
            outcome = std::move(out);
        }
        if (fresh || !outcome->loadMeasured) {
            // What loading the model costs before and after: measured once per cache entry, on this machine.
            std::string why;
            outcome->loadMsBefore = load_ms(ea.project.dir / fs::path_from_utf8(path), limits, why);
            outcome->loadMsAfter = outcome->loadMsBefore;
            if (outcome->changed) {
                stdfs::path probe = mainFile;
                stdfs::path probeDir;
                if (isGltf) {  // the .gltf names its .bin by a relative uri: lay both out under the project's names
                    // The process and a counter are in the name: two exports at once (two editors, two threads) never share a folder.
                    static std::atomic<unsigned> probeCounter{0};
                    probeDir =
                        ea.cacheDir / ("probe-" + key + "-" + std::to_string(setup_detail::current_process_id()) + "-" +
                                       std::to_string(probeCounter.fetch_add(1)));
                    probe = probeDir / fs::path_from_utf8(path);
                    std::error_code pe;
                    stdfs::create_directories(os_path(probe.parent_path()), pe);
                    stdfs::create_directories(os_path((probeDir / fs::path_from_utf8(binPath)).parent_path()), pe);
                    stdfs::copy_file(os_path(mainFile), os_path(probe), stdfs::copy_options::overwrite_existing, pe);
                    stdfs::copy_file(os_path(binFile), os_path(probeDir / fs::path_from_utf8(binPath)),
                                     stdfs::copy_options::overwrite_existing, pe);
                }
                outcome->loadMsAfter = load_ms(probe, limits, why);
                if (!probeDir.empty()) {
                    std::error_code pe;
                    stdfs::remove_all(os_path(probeDir), pe);
                }
            }
            if (!why.empty() && outcome->notes.size() < 8) outcome->notes.push_back("load time not measured: " + why);
            outcome->loadMeasured = why.empty();  // a failed measure is made again by the next export
            std::string werr;
            if (!write_file(metaFile, to_json(*outcome).dump(), &werr))
                ea.report.warnings.push_back(path + ": the export cache could not be written (" + werr +
                                             "), so the next export encodes it again");
        }

        ExportGeometry row;
        row.file = path;
        row.bytesBefore = outcome->before;
        row.bytesAfter = outcome->changed ? outcome->after : outcome->before;
        row.quantized = outcome->changed && outcome->quantized;
        row.compressed = outcome->changed && outcome->compressed;
        row.notes = outcome->notes;
        row.loadMsBefore = outcome->loadMsBefore;
        row.loadMsAfter = outcome->loadMsAfter;
        ea.report.geometry.push_back(std::move(row));
        if (!outcome->changed) continue;
        ea.replace(path, path, mainFile);
        if (isGltf) ea.replace(binPath, binPath, binFile);
    }

    std::sort(ea.report.geometry.begin(), ea.report.geometry.end(),
              [](const ExportGeometry& a, const ExportGeometry& b) { return a.file < b.file; });
    if (!ea.report.geometry.empty()) {
        const bool q = mesh_step_enabled(meshes.quantize, true, ea.platform);
        const bool c = mesh_step_enabled(meshes.compress, false, ea.platform);
        ea.report.meshSteps = q && c ? "quantize + compress" : q ? "quantize" : c ? "compress" : "none";
        if (meshes.quantize == "auto" || meshes.compress == "auto")
            ea.report.meshSteps += " (auto on " + ea.platform + ")";
    }

    // The cache keeps what this export used, but not what no longer matches any model.
    std::error_code ec;
    for (stdfs::directory_iterator it(os_path(ea.cacheDir), ec), end; !ec && it != end; it.increment(ec)) {
        const std::string name = it->path().filename().string();
        if (name.starts_with("mesh-") && !usedCache.contains(name)) stdfs::remove(it->path(), ec);
        // A probe folder lives for milliseconds; one that is still here was left by an export that died. Only the old ones go: a
        // younger one may belong to an export running right now.
        if (name.starts_with("probe-")) {
            std::error_code te;
            const auto age = stdfs::file_time_type::clock::now() - stdfs::last_write_time(it->path(), te);
            if (!te && age > std::chrono::minutes(10)) stdfs::remove_all(it->path(), te);
        }
    }
    return {};
}

}  // namespace fa::export_detail
