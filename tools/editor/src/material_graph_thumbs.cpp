#include "material_graph_thumbs.h"

#include <algorithm>

#include "fa/core/fs.h"
#include "fa/tooling/project_fs.h"

namespace fa::editor {

namespace {

constexpr std::uint64_t kFnvStart = 14695981039346656037ull;

std::uint64_t mix(std::uint64_t h, const std::string& text) {
    for (const char c : text) h = (h ^ std::uint64_t(static_cast<unsigned char>(c))) * 1099511628211ull;
    return (h ^ 0xffu) * 1099511628211ull;
}

const Json* member(const Json& object, const char* key) {
    if (!object.is_object()) return nullptr;
    const auto it = object.find(key);
    return it == object.end() ? nullptr : &*it;
}

std::string text_of(const Json& object, const char* key) {
    const Json* v = member(object, key);
    return v && v->is_string() ? v->get<std::string>() : std::string();
}

constexpr const char* kNoRoom = "No picture: too many nodes are in sight. Zoom in.";

}  // namespace

std::map<std::string, std::uint64_t> GraphThumbs::node_hashes(const Json& document, std::uint64_t salt) {
    std::map<std::string, std::uint64_t> out;
    const Json* graph = member(document, "graph");
    const Json* nodes = graph ? member(*graph, "nodes") : nullptr;
    if (!nodes || !nodes->is_array()) return out;
    const std::string kind = text_of(document, "kind") + "#" + std::to_string(salt);

    struct Node {
        std::string id;
        std::uint64_t own = 0;
        std::vector<std::pair<std::size_t, std::string>> from;  // source node, "input<output"
        int state = 0;                                          // 0 not seen, 1 on the stack, 2 done
        std::uint64_t all = 0;
    };
    std::vector<Node> list;
    std::map<std::string, std::size_t> index;
    for (const Json& n : *nodes) {
        Node node;
        node.id = text_of(n, "id");
        if (node.id.empty() || index.count(node.id)) continue;
        node.own = mix(mix(kFnvStart, kind), text_of(n, "type"));
        if (const Json* in = member(n, "inputs")) node.own = mix(node.own, in->dump());
        for (const auto& [ref, section] : {std::pair<const char*, const char*>{"param", "params"},
                                           std::pair<const char*, const char*>{"texture", "textures"}}) {
            const std::string name = text_of(n, ref);
            if (name.empty()) continue;
            node.own = mix(node.own, name);
            if (const Json* all = member(document, section))
                if (const Json* entry = member(*all, name.c_str())) node.own = mix(node.own, entry->dump());
        }
        index[node.id] = list.size();
        list.push_back(std::move(node));
    }
    if (const Json* links = member(*graph, "links"); links && links->is_array())
        for (const Json& l : *links) {
            const std::string from = text_of(l, "from"), to = text_of(l, "to");
            const std::size_t a = from.find('.'), b = to.find('.');
            if (a == std::string::npos || b == std::string::npos) continue;
            const auto source = index.find(from.substr(0, a));
            const auto target = index.find(to.substr(0, b));
            if (source == index.end() || target == index.end()) continue;
            list[target->second].from.emplace_back(source->second, to.substr(b + 1) + "<" + from.substr(a + 1));
        }
    for (Node& n : list)
        std::sort(n.from.begin(), n.from.end(), [](const auto& a, const auto& b) { return a.second < b.second; });
    // Sources before what they feed, with a stack of our own: a chain can be as long as the graph. A link that closes a
    // cycle counts for nothing (the checker refuses the graph anyway).
    std::vector<std::pair<std::size_t, std::size_t>> stack;  // node, next source to look at
    for (std::size_t start = 0; start < list.size(); ++start) {
        if (list[start].state != 0) continue;
        list[start].state = 1;
        stack.emplace_back(start, 0);
        while (!stack.empty()) {
            const std::size_t at = stack.back().first;
            const std::size_t next = stack.back().second++;
            Node& node = list[at];
            if (next < node.from.size()) {
                const std::size_t source = node.from[next].first;
                if (list[source].state == 0) {
                    list[source].state = 1;
                    stack.emplace_back(source, 0);
                }
                continue;
            }
            std::uint64_t h = node.own;
            for (const auto& [source, port] : node.from) h = mix(mix(h, port), std::to_string(list[source].all));
            node.all = h;
            node.state = 2;
            stack.pop_back();
        }
    }
    for (const Node& n : list) out[n.id] = n.all;
    return out;
}

GraphThumbs::GraphThumbs(PictureStore& store, bool threaded) : store_(store), threaded_(threaded) {}

GraphThumbs::~GraphThumbs() {
    join();
    if (texture_) store_.destroy(texture_);
}

void GraphThumbs::join() {
    if (worker_.joinable()) worker_.join();
    running_ = false;
    job_.reset();
}

void GraphThumbs::clear() {
    join();
    entries_.clear();
    slots_.clear();
    program_.reset();
    programRevision_ = programSalt_ = revision_ = salt_ = 0;
    document_ = nullptr;
    material_.clear();
    projectDir_.clear();
    stale_ = false;
}

void GraphThumbs::set_document(const std::string& projectDir, const std::string& material, const Json* document,
                               std::uint64_t revision, std::uint64_t salt) {
    if (material != material_ || projectDir != projectDir_) {
        clear();
        projectDir_ = projectDir;
        material_ = material;
    }
    document_ = document;
    revision_ = revision;
    salt_ = salt;
}

void GraphThumbs::run(Job& job) {
    if (!job.program) {
        auto program = std::make_shared<Program>();
        program->hashes = node_hashes(job.document, job.salt);
        const std::string dir = job.projectDir;
        auto made = GraphNodePreviews::load(job.projectDir, job.material, job.document,
                                            [dir](const std::string& rel) -> Result<Image> {
                                                auto path = resolve_project_path(dir, rel);
                                                if (!path.ok()) return path.error();
                                                return load_image(fs::path_to_utf8(*path));
                                            });
        if (made.ok())
            program->previews = std::make_shared<const GraphNodePreviews>(std::move(*made));
        else
            program->error = made.error().message;
        job.program = std::move(program);
    } else if (job.program->previews) {
        job.image = job.program->previews->render(job.node, kGraphThumbSide);
    }
    job.done = true;
}

void GraphThumbs::start(std::unique_ptr<Job> job) {
    join();
    job_ = std::move(job);
    running_ = true;
    ++jobCount_;
    if (!threaded_) {
        run(*job_);
        return;
    }
    Job* at = job_.get();
    worker_ = std::thread([at] { run(*at); });
}

int GraphThumbs::take_slot() {
    if (slots_.size() < std::size_t(kGraphThumbSlots)) {
        slots_.emplace_back();
        return int(slots_.size()) - 1;
    }
    std::size_t oldest = 0;
    std::uint64_t age = ~std::uint64_t(0);
    for (std::size_t i = 0; i < slots_.size(); ++i) {
        const auto it = entries_.find(slots_[i]);
        const std::uint64_t used = it == entries_.end() || it->second.slot != int(i) ? 0 : it->second.used;
        if (used < age) {
            age = used;
            oldest = i;
        }
    }
    if (age >= tick_) return -1;
    if (const auto it = entries_.find(slots_[oldest]); it != entries_.end() && it->second.slot == int(oldest))
        entries_.erase(it);
    return int(oldest);
}

void GraphThumbs::put(const std::string& node, std::uint64_t hash, const Image& image) {
    const int side = kGraphThumbSide * kGraphThumbColumns;
    if (!texture_) texture_ = store_.make(side, side);
    Entry& e = entries_[node];
    e.hash = hash;
    e.used = tick_;
    e.why.clear();
    if (!texture_ || image.width != kGraphThumbSide || image.height != kGraphThumbSide) {
        e.why = "No picture: it could not be drawn.";
        return;
    }
    if (e.slot < 0) {
        const int slot = take_slot();
        if (slot < 0) {
            entries_.erase(node);  // update() says why, and asks again when there is room
            return;
        }
        entries_[node].slot = slot;  // take_slot may have erased another entry: not this one, it had no slot
        slots_[std::size_t(slot)] = node;
    }
    const int slot = entries_[node].slot;
    store_.update(texture_, (slot % kGraphThumbColumns) * kGraphThumbSide,
                  (slot / kGraphThumbColumns) * kGraphThumbSide, kGraphThumbSide, kGraphThumbSide, image.rgba.data(),
                  kGraphThumbSide * 4);
}

bool GraphThumbs::finish() {
    if (!running_ || !job_->done) return false;
    if (worker_.joinable()) worker_.join();
    running_ = false;
    const std::unique_ptr<Job> job = std::move(job_);
    if (job->node.empty()) {
        program_ = job->program;
        programRevision_ = job->revision;
        programSalt_ = job->salt;
        return true;
    }
    const auto hash = job->program->hashes.find(job->node);
    if (hash == job->program->hashes.end()) return false;
    put(job->node, hash->second, job->image);
    ++made_;
    return true;
}

bool GraphThumbs::update(const std::vector<std::string>& wanted) {
    ++tick_;
    // Marked before a finished picture looks for a slot: it must not take one that is on screen.
    const std::size_t room = std::min(wanted.size(), std::size_t(kGraphThumbSlots));
    for (std::size_t i = 0; i < room; ++i)
        if (const auto it = entries_.find(wanted[i]); it != entries_.end()) it->second.used = tick_;
    bool changed = finish();
    stale_ = false;
    if (running_) {
        stale_ = !wanted.empty();
        return changed;
    }
    if (wanted.empty() || material_.empty()) return changed;
    if (!program_ || programRevision_ != revision_ || programSalt_ != salt_) {
        stale_ = true;
        if (!document_) return changed;
        auto job = std::make_unique<Job>();
        job->projectDir = projectDir_;
        job->material = material_;
        job->document = *document_;
        job->revision = revision_;
        job->salt = salt_;
        start(std::move(job));
        return changed;
    }
    // Those past the room there is keep the picture they have, or say why there is none.
    for (std::size_t i = room; i < wanted.size(); ++i) {
        const auto [it, added] = entries_.try_emplace(wanted[i]);
        if (!added) continue;
        it->second.why = kNoRoom;
        it->second.used = tick_;
        changed = true;
    }
    for (std::size_t i = 0; i < room; ++i) {
        const std::string& id = wanted[i];
        const auto hash = program_->hashes.find(id);
        if (hash == program_->hashes.end()) continue;
        const auto have = entries_.find(id);
        if (have != entries_.end() && have->second.hash == hash->second) continue;
        const std::string why = program_->previews ? program_->previews->why_not(id) : program_->error;
        if (!why.empty()) {
            Entry& e = entries_[id];
            if (e.slot >= 0 && std::size_t(e.slot) < slots_.size()) slots_[std::size_t(e.slot)].clear();
            e = Entry{hash->second, -1, why, tick_};
            changed = true;
            continue;
        }
        stale_ = true;
        auto job = std::make_unique<Job>();
        job->program = program_;
        job->node = id;
        start(std::move(job));
        break;
    }
    return changed;
}

GraphThumbs::Picture GraphThumbs::picture(const std::string& node) const {
    Picture out;
    const auto it = entries_.find(node);
    if (it == entries_.end()) return out;
    out.why = it->second.why;
    if (it->second.slot < 0 || !texture_ || !out.why.empty()) return out;
    const int slot = it->second.slot;
    const float cell = 1.0f / float(kGraphThumbColumns);
    const float inset = 0.5f / float(kGraphThumbSide * kGraphThumbColumns);
    const float x = float(slot % kGraphThumbColumns) * cell, y = float(slot / kGraphThumbColumns) * cell;
    out.view = store_.view(texture_);
    out.uv0 = {x + inset, y + inset};
    out.uv1 = {x + cell - inset, y + cell - inset};
    return out;
}

}  // namespace fa::editor
