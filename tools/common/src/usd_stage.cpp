// Composition of USD layers (usd_stage.h). Sizes are bounded as the stage grows: the composed prims and the nodes of
// their indices are counted against the node limit before they are made, arcs nest at most kMaxArcs deep, and an arc
// that would compose a prim inside itself is an error that names the chain.
#include <algorithm>
#include <cmath>
#include <format>
#include <iterator>
#include <list>
#include <tuple>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "usd_stage.h"

namespace fa::usd {

std::string_view path_name(std::string_view path) { return path.substr(path.find_last_of('/') + 1); }

std::string_view path_parent(std::string_view path) {
    const std::size_t slash = path.find_last_of('/');
    return slash == std::string_view::npos ? std::string_view() : path.substr(0, slash);
}

bool path_within(std::string_view path, std::string_view prefix) {
    return path.starts_with(prefix) && (path.size() == prefix.size() || path[prefix.size()] == '/');
}

namespace {

constexpr std::size_t kMaxArcs = 64;
constexpr std::size_t kMaxSublayers = 256;
constexpr std::size_t kMaxStageWarnings = 200;

double time_codes(const Layer& layer) {
    const double v = layer.timeCodesPerSecond.value_or(layer.framesPerSecond.value_or(24.0));
    return v > 0 && v < 1e6 ? v : 24.0;
}

// A prim path an arc may name: absolute, of prims only.
bool prim_path(std::string_view path) {
    if (path.size() < 2 || path.front() != '/' || path.back() == '/') return false;
    if (path.find_first_of(".{}[]") != std::string_view::npos || path.find("//") != std::string_view::npos)
        return false;
    return std::count(path.begin(), path.end(), '/') <= kMaxDepth;
}

// A list being composed: in order, each item once, found by its value without walking the list.
template <class T>
class Ordered {
public:
    using Item = std::pair<T, const Site*>;

    void clear() {
        at_.clear();
        items_.clear();
    }
    void erase(const T& item) {
        if (const auto it = at_.find(&item); it != at_.end()) {
            const auto node = it->second;
            at_.erase(it);
            items_.erase(node);
        }
    }
    // At the back, or at the front; an item the list has stays where it is.
    void add(const T& item, const Site* site) {
        if (!at_.contains(&item)) insert(items_.end(), item, site);
    }
    // To the back, or to the front, from wherever it is.
    void append(const T& item, const Site* site) {
        erase(item);
        insert(items_.end(), item, site);
    }
    void prepend(const T& item, const Site* site) {
        erase(item);
        insert(items_.begin(), item, site);
    }
    std::vector<Item> take() {
        std::vector<Item> out(std::make_move_iterator(items_.begin()), std::make_move_iterator(items_.end()));
        clear();
        return out;
    }

private:
    struct Less {
        static std::tuple<const std::string&> key(const std::string& s) { return std::tie(s); }
        static auto key(const Arc& a) { return std::tie(a.asset, a.prim, a.offset, a.scale); }
        bool operator()(const T* a, const T* b) const { return key(*a) < key(*b); }
    };
    void insert(typename std::list<Item>::iterator where, const T& item, const Site* site) {
        const auto node = items_.insert(where, {item, site});
        at_.emplace(&node->first, node);
    }

    std::list<Item> items_;
    std::map<const T*, typename std::list<Item>::iterator, Less> at_;
};

// The items of a list after every layer's edits, the strongest first, each with the site that put it there.
template <class T>
std::vector<std::pair<T, const Site*>> compose_list(const std::vector<Site>& sites, ListOp<T> PrimSpec::* member) {
    Ordered<T> out;
    for (std::size_t i = sites.size(); i-- > 0;) {
        const ListOp<T>& op = sites[i].spec->*member;
        if (op.empty()) continue;
        if (op.isExplicit) {
            out.clear();
            for (const T& item : op.explicitItems) out.add(item, &sites[i]);
            continue;
        }
        for (const T& item : op.deleted) out.erase(item);
        for (std::size_t k = op.prepended.size(); k-- > 0;) out.prepend(op.prepended[k], &sites[i]);
        for (const T& item : op.added) out.add(item, &sites[i]);
        for (const T& item : op.appended) out.append(item, &sites[i]);
    }
    return out.take();
}

// How many entries compose_list goes through.
template <class T>
std::uint64_t list_items(const std::vector<Site>& sites, ListOp<T> PrimSpec::* member) {
    std::uint64_t count = 0;
    for (const Site& s : sites) {
        const ListOp<T>& op = s.spec->*member;
        count +=
            op.explicitItems.size() + op.deleted.size() + op.prepended.size() + op.added.size() + op.appended.size();
    }
    return count;
}

// A path a layer authored, in the namespace of the stage. False when it points outside what an arc brought in.
bool translate(const PathMapPtr& map, std::string& path) {
    const std::size_t dot = path.find('.');
    std::string prim = path.substr(0, dot);
    const std::string rest = dot == std::string::npos ? std::string() : path.substr(dot);
    for (const PathMap* m = map.get(); m; m = m->outer.get()) {
        if (path_within(prim, m->from))
            prim = m->to + prim.substr(m->from.size());
        else if (!m->keepOutside)
            return false;
    }
    path = prim + rest;
    return true;
}

// A target written relative to the prim that holds it ("../Material", ".outputs:x").
std::string absolute_target(const std::string& target, const std::string& prim) {
    if (target.empty() || target.front() == '/') return target;
    std::string_view base = prim, rest = target;  // views: a target may climb many levels
    while (rest.starts_with("../")) {
        base = path_parent(base);
        rest.remove_prefix(3);
    }
    if (rest == "..") return std::string(path_parent(base));
    if (rest.starts_with("./")) rest.remove_prefix(2);
    if (rest == ".") return std::string(base);
    if (rest.starts_with(".")) return std::string(base) + std::string(rest);
    return std::string(base) + "/" + std::string(rest);
}

bool held_type(std::string_view typeName) {
    return typeName.starts_with("int") || typeName.starts_with("uint") || typeName.starts_with("bool") ||
           typeName.starts_with("uchar");
}

}  // namespace

// ---- attributes -------------------------------------------------------------------------------------------------

ValuePtr Attribute::rest() const {
    if (!property) return nullptr;
    const ValuePtr v = property->samples.empty() ? property->value : property->samples.front().second;
    return v && v->kind != Value::Kind::Block ? v : nullptr;
}

ValuePtr Attribute::at(double stageTime) const {
    if (!property || property->samples.empty()) return rest();
    const auto& samples = property->samples;
    const double t = (stageTime - site->offset) / site->scale;
    auto value = [](const ValuePtr& v) { return v && v->kind != Value::Kind::Block ? v : nullptr; };
    const auto above = std::upper_bound(samples.begin(), samples.end(), t + 1e-9,
                                        [](double time, const auto& s) { return time < s.first; });
    if (above == samples.begin()) return value(samples.front().second);
    const auto below = above - 1;
    if (above == samples.end() || std::abs(t - below->first) <= 1e-9) return value(below->second);
    const ValuePtr a = value(below->second), b = value(above->second);
    if (!a || !b || a->kind != Value::Kind::Number || b->kind != Value::Kind::Number ||
        a->numbers.size() != b->numbers.size() || held_type(property->typeName))
        return a;
    const double f = (t - below->first) / (above->first - below->first);
    auto out = std::make_shared<Value>(*a);
    const bool quat = property->typeName.starts_with("quat");
    for (std::size_t i = 0; i < out->numbers.size(); i += quat ? 4 : 1) {
        if (!quat) {
            out->numbers[i] = a->numbers[i] + (b->numbers[i] - a->numbers[i]) * f;
            continue;
        }
        if (i + 4 > out->numbers.size()) break;
        double dot = 0, la = 0, lb = 0, length = 0;
        for (std::size_t k = 0; k < 4; ++k) {
            dot += a->numbers[i + k] * b->numbers[i + k];
            la += a->numbers[i + k] * a->numbers[i + k];
            lb += b->numbers[i + k] * b->numbers[i + k];
        }
        // Spherical, the short way round; quaternions that are almost the same are blended linearly.
        const double cosine = la > 0 && lb > 0 ? std::fabs(dot) / std::sqrt(la * lb) : 1.0;
        double from = 1 - f, to = f;
        if (cosine < 0.9995) {
            const double angle = det::f64::acos(cosine), sine = det::f64::sin(angle);
            from = det::f64::sin((1 - f) * angle) / sine;
            to = det::f64::sin(f * angle) / sine;
        }
        for (std::size_t k = 0; k < 4; ++k) {
            double& v = out->numbers[i + k];
            v = a->numbers[i + k] * from + b->numbers[i + k] * (dot < 0 ? -to : to);
            length += v * v;
        }
        length = std::sqrt(length);
        if (length > 0)
            for (std::size_t k = 0; k < 4; ++k) out->numbers[i + k] /= length;
    }
    return out;
}

Attribute Stage::attribute(const Prim& prim, std::string_view name) const {
    for (const Site& s : prim.sites) {
        const Property* p = s.spec->property(name);
        if (p && !p->relationship && (p->value || !p->samples.empty())) return {p, &s};
    }
    return {};
}

std::vector<std::string> Stage::property_names(const Prim& prim, std::string_view prefix) const {
    std::vector<std::string> out;
    std::set<std::string_view> seen;
    for (const Site& s : prim.sites)
        for (const auto& [name, p] : s.spec->properties)
            if (name.starts_with(prefix) && seen.insert(name).second) out.push_back(name);
    return out;
}

std::vector<std::string> Stage::targets(const Prim& prim, std::string_view name) const {
    Ordered<std::string> out;
    for (std::size_t i = prim.sites.size(); i-- > 0;) {
        const Site& s = prim.sites[i];
        const Property* p = s.spec->property(name);
        if (!p || p->targets.empty()) continue;
        auto mapped = [&](const std::vector<std::string>& items) {
            std::vector<std::string> paths;
            for (const std::string& item : items) {
                const bool relative = !item.empty() && item.front() != '/';
                std::string path = relative ? absolute_target(item, prim.path) : item;
                if (!relative && !translate(s.map, path)) path.clear();
                // A short target can become a long path, once per prim that inherits the list: the text and its copy
                // in the ordered list count, and so does an entry that is left out.
                if (!budget_.take(2 * (path.size() + sizeof(std::string)), file_).ok()) return paths;
                if (!path.empty()) paths.push_back(std::move(path));
            }
            return paths;
        };
        const ListOp<std::string>& op = p->targets;
        if (op.isExplicit) {
            out.clear();
            for (const std::string& path : mapped(op.explicitItems)) out.add(path, &s);
            continue;
        }
        for (const std::string& path : mapped(op.deleted)) out.erase(path);
        const std::vector<std::string> front = mapped(op.prepended);
        for (std::size_t k = front.size(); k-- > 0;) out.prepend(front[k], &s);
        for (const std::string& path : mapped(op.added)) out.add(path, &s);
        for (const std::string& path : mapped(op.appended)) out.append(path, &s);
    }
    std::vector<std::string> paths;
    if (!budget_.take(0, file_).ok()) return paths;  // spent: a part of the list would mislead
    for (auto& [path, site] : out.take()) paths.push_back(std::move(path));
    return paths;
}

std::string Stage::interpolation(const Prim& prim, std::string_view name) const {
    for (const Site& s : prim.sites)
        if (const Property* p = s.spec->property(name); p && !p->interpolation.empty()) return p->interpolation;
    return {};
}

std::string Stage::color_space(const Prim& prim, std::string_view name) const {
    for (const Site& s : prim.sites)
        if (const Property* p = s.spec->property(name); p && !p->colorSpace.empty()) return p->colorSpace;
    return {};
}

int Stage::element_size(const Prim& prim, std::string_view name) const {
    for (const Site& s : prim.sites)
        if (const Property* p = s.spec->property(name); p && p->elementSize > 0) return p->elementSize;
    return 0;
}

bool Stage::stronger_than_descendants(const Prim& prim, std::string_view name) const {
    for (const Site& s : prim.sites)
        if (const Property* p = s.spec->property(name); p && p->strongerThanDescendants) return true;
    return false;
}

// ---- layer stacks -----------------------------------------------------------------------------------------------

void Stage::warn(const std::string& what) {
    // Capped: a file can make one per prim.
    if (warnings_.size() > kMaxStageWarnings) return;
    if (warnings_.size() == kMaxStageWarnings)
        warnings_.push_back("Further warnings about the composition are left out.");
    else if (warned_.insert(what).second)
        warnings_.push_back(what);
}

Result<const LayerStack*> Stage::stack_for(const Loaded& loaded) {
    if (const auto it = stackOf_.find(loaded.layer.get()); it != stackOf_.end()) return it->second;
    auto stack = std::make_unique<LayerStack>();
    stack->timeCodesPerSecond = time_codes(*loaded.layer);
    stack->defaultPrim = loaded.layer->defaultPrim;
    std::vector<const Layer*> chain;
    std::vector<std::string> names;
    if (auto r = add_layers(*stack, loaded, 0.0, 1.0, chain, names); !r.ok()) return r.error();
    const LayerStack* out = stack.get();
    stacks_.push_back(std::move(stack));
    stackOf_.emplace(loaded.layer.get(), out);
    return out;
}

Result<void> Stage::add_layers(LayerStack& stack, const Loaded& loaded, double offset, double scale,
                               std::vector<const Layer*>& chain, std::vector<std::string>& names) {
    names.push_back(loaded.name);
    if (std::find(chain.begin(), chain.end(), loaded.layer.get()) != chain.end())
        return Error{std::format("{}: the sublayers form a cycle: {}.", loaded.name, join(names, " -> ")),
                     "Remove one of these entries from a subLayers list."};
    const auto listed = [&](const auto& e) { return e.layer == loaded.layer; };
    if (std::any_of(stack.layers.begin(), stack.layers.end(), listed)) {  // the same layer by two routes
        names.pop_back();
        return {};
    }
    if (stack.layers.size() >= kMaxSublayers || chain.size() >= kMaxArcs)
        return Error{std::format("{}: more than {} sublayers.", loaded.name, kMaxSublayers),
                     "Flatten the scene before exporting it."};
    stack.layers.push_back({loaded.layer, loaded.anchor, loaded.name, offset, scale});
    for (const std::string& what : loaded.layer->warnings)
        warn(std::format("Not imported: {} (in {}).", what, loaded.name));
    chain.push_back(loaded.layer.get());
    for (const SubLayer& sub : loaded.layer->subLayers) {
        auto found = files_.find(loaded.anchor, sub.asset);
        if (!found.ok()) {  // a path that is not read: like a file that is not there
            warn(std::format("A sublayer of {} is left out, what it says is missing: {} {}", loaded.name,
                             found.error().message, found.error().hint));
            continue;
        }
        if (!*found) {
            warn(
                std::format("The sublayer '{}' of {} was not found: what it says is missing.", sub.asset, loaded.name));
            continue;
        }
        auto layer = files_.layer(**found);
        if (!layer.ok()) return layer.error();
        const double ratio = time_codes(*loaded.layer) / time_codes(*layer->layer);
        if (auto r = add_layers(stack, *layer, offset + scale * sub.offset, scale * sub.scale * ratio, chain, names);
            !r.ok())
            return r;
    }
    chain.pop_back();
    names.pop_back();
    return {};
}

// ---- prim indices -----------------------------------------------------------------------------------------------

Result<bool> Stage::count_node(std::uint64_t count) {
    // Indices hold several nodes per prim.
    nodes_ += count;
    if (nodes_ / 8 > budget_.limits.maxNodes)
        return check_import_limit(budget_.limits, ImportLimit::Nodes, nodes_ / 8, file_,
                                  "prims, counting what their arcs bring in")
            .error();
    return true;
}

IndexNode Stage::stack_root(const LayerStack& stack) const {
    IndexNode node;
    node.stack = &stack;
    for (const LayerStack::Entry& e : stack.layers)
        node.sites.push_back({&e.layer->root, &e, e.offset, e.scale, nullptr});
    return node;
}

Result<IndexNode> Stage::compose_path(const LayerStack& stack, const std::string& path, PathMapPtr map,
                                      std::shared_ptr<const ArcUp> up, double offset, double scale, Chain& chain) {
    IndexNode node = stack_root(stack);
    node.map = map;
    node.up = std::move(up);
    node.offset = offset;
    node.scale = scale;
    for (Site& s : node.sites) {
        s.offset = offset + scale * s.entry->offset;
        s.scale = scale * s.entry->scale;
        s.map = map;
    }
    std::size_t start = 1;
    while (start <= path.size() && !node.empty()) {
        std::size_t end = path.find('/', start);
        if (end == std::string::npos) end = path.size();
        auto child = derive(node, std::string_view(path).substr(start, end - start), chain);
        if (!child.ok()) return child.error();
        node = std::move(*child);
        start = end + 1;
    }
    return node;
}

Result<IndexNode> Stage::derive(const IndexNode& node, std::string_view name, Chain& chain) {
    if (auto r = count_node(); !r.ok()) return r.error();
    // Every node of an index keeps its path: the bytes count, so long names cannot fill the memory.
    if (auto r = budget_.take(node.path.size() + name.size() + sizeof(IndexNode), file_); !r.ok()) return r.error();
    IndexNode child;
    child.stack = node.stack;
    child.path = node.path + "/";
    child.path += name;
    child.map = node.map;
    child.up = node.up;
    child.offset = node.offset;
    child.scale = node.scale;
    for (const Site& s : node.sites)
        if (const PrimSpec* spec = s.spec->child(name))
            child.sites.push_back({spec, s.entry, s.offset, s.scale, s.map});
    if (chain.size() >= kMaxArcs)
        return Error{std::format("{}: composition arcs nest more than {} deep.", child.path, kMaxArcs),
                     "Flatten the scene before exporting it."};
    chain.emplace_back(child.stack, child.path);
    auto below = [&](const std::vector<IndexNode>& from, std::vector<IndexNode>& to) -> Result<void> {
        for (const IndexNode& n : from) {
            auto d = derive(n, name, chain);
            if (!d.ok()) return d.error();
            if (!d->empty()) to.push_back(std::move(*d));
        }
        return {};
    };
    if (auto r = below(node.inherits, child.inherits); !r.ok()) return r.error();
    if (auto r = below(node.variants, child.variants); !r.ok()) return r.error();
    if (auto r = below(node.references, child.references); !r.ok()) return r.error();
    if (auto r = below(node.payloads, child.payloads); !r.ok()) return r.error();
    if (auto r = below(node.specializes, child.specializes); !r.ok()) return r.error();
    if (auto r = expand(child, chain); !r.ok()) return r.error();
    chain.pop_back();
    return child;
}

// The arcs a node's own specs add, ahead of those its ancestors brought.
Result<void> Stage::expand(IndexNode& node, Chain& chain) {
    std::vector<IndexNode> inherits, references, payloads, specializes;
    if (auto r = expand_classes(node, false, chain, inherits); !r.ok()) return r;
    if (auto r = expand_arcs(node, false, chain, references); !r.ok()) return r;
    if (auto r = expand_arcs(node, true, chain, payloads); !r.ok()) return r;
    if (auto r = expand_classes(node, true, chain, specializes); !r.ok()) return r;
    auto prepend = [](std::vector<IndexNode>& to, std::vector<IndexNode>& from) {
        to.insert(to.begin(), std::make_move_iterator(from.begin()), std::make_move_iterator(from.end()));
    };
    prepend(node.inherits, inherits);
    prepend(node.references, references);
    prepend(node.payloads, payloads);
    prepend(node.specializes, specializes);
    return {};
}

Result<void> Stage::check_cycle(const LayerStack& stack, const std::string& path, const Chain& chain) const {
    for (const auto& [at, held] : chain) {
        if (at != &stack || (!path_within(held, path) && !path_within(path, held))) continue;
        std::string text;
        for (const auto& [s, p] : chain) text += (s->layers.empty() ? "" : s->layers.front().name) + p + " -> ";
        text += stack.layers.front().name + path;
        return Error{"the composition arcs form a cycle: " + text + ".",
                     "A prim cannot bring in itself or a prim above or below it: remove one of these arcs."};
    }
    return {};
}

// Inherits and specializes. A class a referenced layer inherits is also looked up in every layer stack above the
// reference, stronger first, so the referencing scene can override it.
Result<void> Stage::expand_classes(IndexNode& node, bool specialize, Chain& chain, std::vector<IndexNode>& out) {
    const auto member = specialize ? &PrimSpec::specializes : &PrimSpec::inherits;
    // The entries count even when they bring nothing: every prim that inherits the list goes through it again.
    if (auto r = count_node(list_items(node.sites, member)); !r.ok()) return r.error();
    const auto list = compose_list(node.sites, member);
    for (const auto& [target, site] : list) {
        if (!prim_path(target)) {
            warn(std::format("{}: <{}> is not a prim path: it is ignored.", node.path, target));
            continue;
        }
        struct Level {
            const LayerStack* stack;
            PathMapPtr map;
            std::shared_ptr<const ArcUp> up;
            double offset, scale;
            std::string cls, instance;
        };
        std::vector<Level> levels{{node.stack, node.map, node.up, node.offset, node.scale, target, node.path}};
        while (levels.back().up && levels.size() < kMaxArcs) {
            const Level& low = levels.back();
            const ArcUp& up = *low.up;
            auto lifted = [&up](const std::string& path) {
                return path_within(path, up.from) ? up.to + path.substr(up.from.size()) : path;
            };
            Level high{up.stack, up.map, up.up, up.offset, up.scale, lifted(low.cls), lifted(low.instance)};
            levels.push_back(std::move(high));
        }
        bool found = false;
        std::set<std::pair<const LayerStack*, std::string>> done;
        for (std::size_t i = levels.size(); i-- > 0;) {
            const Level& level = levels[i];
            if (!done.emplace(level.stack, level.cls).second) continue;
            if (auto r = check_cycle(*level.stack, level.cls, chain); !r.ok()) return r;
            auto map = std::make_shared<PathMap>(PathMap{level.cls, level.instance, true, level.map});
            auto composed =
                compose_path(*level.stack, level.cls, std::move(map), level.up, level.offset, level.scale, chain);
            if (!composed.ok()) return composed.error();
            if (composed->empty()) continue;
            found = true;
            out.push_back(std::move(*composed));
        }
        if (!found)
            warn(std::format("{}: the class <{}> it {} is not defined.", node.path, target,
                             specialize ? "specializes" : "inherits"));
    }
    return {};
}

// References and payloads.
Result<void> Stage::expand_arcs(IndexNode& node, bool payload, Chain& chain, std::vector<IndexNode>& out) {
    const auto member = payload ? &PrimSpec::payloads : &PrimSpec::references;
    if (auto r = count_node(list_items(node.sites, member)); !r.ok()) return r.error();
    const auto list = compose_list(node.sites, member);
    const char* const kind = payload ? "payload" : "reference";
    for (const auto& [arc, site] : list) {
        const LayerStack* target = node.stack;
        if (!arc.asset.empty()) {
            auto found = files_.find(site->entry->anchor, arc.asset);
            if (!found.ok()) {  // a path that is not read: like a file that is not there
                warn(std::format("The {} of {} (in {}) is left out, what it holds is missing: {} {}", kind, node.path,
                                 site->entry->name, found.error().message, found.error().hint));
                continue;
            }
            if (!*found) {
                warn(std::format("The {} of {} to '{}' was not found: what it holds is missing.", kind, node.path,
                                 arc.asset));
                continue;
            }
            auto layer = files_.layer(**found);
            if (!layer.ok()) return layer.error();
            auto stack = stack_for(*layer);
            if (!stack.ok()) return stack.error();
            target = *stack;
        }
        std::string prim = arc.prim;
        if (prim.empty() && !target->defaultPrim.empty())
            prim = target->defaultPrim.front() == '/' ? target->defaultPrim : "/" + target->defaultPrim;
        if (!prim_path(prim)) {
            warn(std::format("The {} of {} to '{}' names no prim and that layer has no usable defaultPrim: it is "
                             "ignored.",
                             kind, node.path, arc.asset));
            continue;
        }
        if (auto r = check_cycle(*target, prim, chain); !r.ok()) return r;
        auto map = std::make_shared<PathMap>(PathMap{prim, node.path, false, node.map});
        auto up =
            std::make_shared<ArcUp>(ArcUp{node.stack, node.map, node.offset, node.scale, prim, node.path, node.up});
        const double ratio = time_codes(*site->entry->layer) / target->timeCodesPerSecond;
        const double offset = site->offset + site->scale * arc.offset, scale = site->scale * arc.scale * ratio;
        auto composed = compose_path(*target, prim, std::move(map), std::move(up), offset, scale, chain);
        if (!composed.ok()) return composed.error();
        if (composed->empty()) {
            warn(std::format("The {} of {} names <{}>{}{}, which is not there.", kind, node.path, prim,
                             arc.asset.empty() ? "" : " of ", arc.asset));
            continue;
        }
        out.push_back(std::move(*composed));
    }
    return {};
}

Result<void> Stage::expand_variants(Prim& prim, IndexNode& node, Chain& chain) {
    chain.emplace_back(node.stack, node.path);
    std::vector<std::string> sets;
    std::set<std::string_view> listed;
    // What the node's own specs say of each set, found once.
    std::map<std::string_view, std::vector<std::pair<const VariantSetSpec*, const Site*>>> specs;
    const auto named = compose_list(node.sites, &PrimSpec::variantSetNames);
    for (const auto& [name, site] : named)
        if (listed.insert(name).second) sets.push_back(name);
    for (const Site& s : node.sites)
        for (const auto& set : s.spec->variantSets) {
            specs[set->name].emplace_back(set.get(), &s);
            if (listed.insert(set->name).second) sets.push_back(set->name);
        }
    std::vector<Site> all, weakest;  // the prim's specs, strongest first: where a selection comes from
    bool flattened = false;
    std::vector<IndexNode> added;
    for (const std::string& set : sets) {
        knownSets_.insert(set);
        std::vector<std::string> options;
        IndexNode variant;
        variant.stack = node.stack;
        variant.path = node.path;
        variant.map = node.map;
        variant.up = node.up;
        variant.offset = node.offset;
        variant.scale = node.scale;
        std::set<std::string_view> known;
        std::uint64_t bytes = 0;
        for (const auto& [spec, site] : specs[set])
            for (const auto& v : spec->variants)
                if (known.insert(v->name).second) {
                    options.push_back(v->name);
                    bytes += v->name.size() + sizeof(std::string);
                }
        if (options.empty()) continue;
        if (auto r = budget_.take(bytes + node.path.size(), file_); !r.ok()) return r;

        std::string selected;
        const std::string own = prim.path + "{" + set + "}";
        auto choice = chosen_.find(own);
        if (choice == chosen_.end()) choice = chosen_.find(set);
        if (choice != chosen_.end()) {
            usedChoices_.insert(choice->first);
            selected = choice->second;
            if (!known.contains(selected)) {
                return Error{std::format("/variants/{}: the variant set '{}' of {} has no variant '{}'.", choice->first,
                                         set, prim.path, selected),
                             did_you_mean(selected, options)};
            }
        } else {
            if (!flattened) {
                flattened = true;
                flatten(prim.index, all, weakest);
                all.insert(all.end(), weakest.begin(), weakest.end());
            }
            for (const Site& s : all)
                if (const auto it = s.spec->variantSelections.find(set); it != s.spec->variantSelections.end()) {
                    selected = it->second;
                    break;
                }
        }
        if (variantReports_.size() < 200) variantReports_.push_back({prim.path, set, selected, options});
        if (selected.empty()) continue;
        for (const auto& [spec, s] : specs[set])
            for (const auto& v : spec->variants)
                if (v->name == selected) variant.sites.push_back({v.get(), s->entry, s->offset, s->scale, s->map});
        if (variant.sites.empty()) {
            warn(std::format("{}: the variant '{}' of set '{}' that is selected does not exist.", prim.path, selected,
                             set));
            continue;
        }
        if (auto r = count_node(); !r.ok()) return r.error();
        if (auto r = expand(variant, chain); !r.ok()) return r;
        added.push_back(std::move(variant));
    }
    node.variants.insert(node.variants.begin(), std::make_move_iterator(added.begin()),
                         std::make_move_iterator(added.end()));
    // Nested sets: in the variants just added, and in whatever the other arcs brought.
    if (chain.size() > kMaxArcs)
        return Error{std::format("{}: variant sets nest more than {} deep.", prim.path, kMaxArcs),
                     "Flatten the scene before exporting it."};
    for (std::vector<IndexNode>* list :
         {&node.inherits, &node.variants, &node.references, &node.payloads, &node.specializes})
        for (std::size_t i = 0; i < list->size(); ++i)
            if (auto r = expand_variants(prim, (*list)[i], chain); !r.ok()) return r;
    chain.pop_back();
    return {};
}

void Stage::flatten(const IndexNode& node, std::vector<Site>& out, std::vector<Site>& weakest) const {
    out.insert(out.end(), node.sites.begin(), node.sites.end());
    for (const std::vector<IndexNode>* list : {&node.inherits, &node.variants, &node.references, &node.payloads})
        for (const IndexNode& n : *list) flatten(n, out, weakest);
    for (const IndexNode& n : node.specializes) flatten(n, weakest, weakest);
}

void Stage::finish(Prim& prim) {
    std::vector<Site> weakest;
    prim.sites.clear();
    flatten(prim.index, prim.sites, weakest);
    prim.sites.insert(prim.sites.end(), weakest.begin(), weakest.end());
    for (const Site& s : prim.sites)
        if (s.spec->specifier != Specifier::Over) {
            prim.specifier = s.spec->specifier;
            break;
        }
    for (const Site& s : prim.sites)
        if (!s.spec->typeName.empty()) {
            prim.typeName = s.spec->typeName;
            break;
        }
    for (const Site& s : prim.sites)
        if (s.spec->active) {
            prim.active = *s.spec->active;
            break;
        }
    for (const Site& s : prim.sites)
        if (s.spec->displayName) {
            prim.displayName = *s.spec->displayName;
            break;
        }
    for (const Site& s : prim.sites)
        if (s.spec->instanceable) {
            prim.instanceable = *s.spec->instanceable;
            break;
        }
}

// ---- the stage --------------------------------------------------------------------------------------------------

Result<void> Stage::open(const Loaded& root, const std::map<std::string, std::string>& variants) {
    chosen_ = variants;
    file_ = root.name;
    auto stack = stack_for(root);
    if (!stack.ok()) return stack.error();
    root_.index = stack_root(**stack);
    root_.specifier = Specifier::Def;
    std::vector<Site> weakest;
    flatten(root_.index, root_.sites, weakest);
    return {};
}

Result<std::vector<Prim*>> Stage::children(Prim& prim) {
    std::vector<Prim*> out;
    if (prim.childrenComposed) {
        for (const auto& c : prim.children) out.push_back(c.get());
        return out;
    }
    prim.childrenComposed = true;
    if (!prim.active) return out;
    std::vector<std::string_view> names;  // views of the specs' names, which the layers keep
    std::set<std::string_view> seen;
    for (std::size_t i = prim.sites.size(); i-- > 0;)
        for (const auto& child : prim.sites[i].spec->children)
            if (seen.insert(child->name).second) names.push_back(child->name);
    if (names.empty()) return out;
    if (prim.depth >= kMaxDepth)
        return Error{std::format("{}: prims nest more than {} deep.", prim.path, kMaxDepth),
                     "Flatten the hierarchy before exporting it."};
    prims_ += names.size();
    if (auto r = check_import_limit(budget_.limits, ImportLimit::Nodes, prims_, file_, "prims"); !r.ok())
        return r.error();
    // What a layer says below an instance, outside its arcs, does not apply.
    std::optional<IndexNode> instance;
    if (prim.instanceable && prim.index.has_arcs()) {
        instance = prim.index;
        for (const Site& s : instance->sites)
            if (!s.spec->children.empty()) {
                warn(
                    std::format("{} is instanceable: what is written under it beside its arcs is ignored.", prim.path));
                break;
            }
        instance->sites.clear();
    }
    for (const std::string_view name : names) {
        if (auto r = budget_.take(prim.path.size() + 2 * name.size() + sizeof(Prim), file_); !r.ok()) return r.error();
        auto c = std::make_unique<Prim>();
        c->name = name;
        c->path = prim.path + "/";
        c->path += name;
        c->depth = prim.depth + 1;
        c->parent = &prim;
        Chain chain;
        auto index = derive(instance ? *instance : prim.index, name, chain);
        if (!index.ok()) return index.error();
        if (index->empty()) continue;
        c->index = std::move(*index);
        chain.clear();
        if (auto r = expand_variants(*c, c->index, chain); !r.ok()) return r.error();
        finish(*c);
        if (auto r = budget_.take(c->typeName.size() + c->displayName.size(), file_); !r.ok()) return r.error();
        out.push_back(c.get());
        prim.byName.emplace(c->name, c.get());
        prim.children.push_back(std::move(c));
    }
    return out;
}

Result<Prim*> Stage::find(std::string_view path) {
    Prim* at = &root_;
    std::size_t start = 1;
    while (start < path.size()) {
        std::size_t end = path.find('/', start);
        if (end == std::string_view::npos) end = path.size();
        if (!at->childrenComposed)
            if (auto kids = children(*at); !kids.ok()) return kids.error();
        const auto next = at->byName.find(path.substr(start, end - start));
        if (next == at->byName.end()) return static_cast<Prim*>(nullptr);
        at = next->second;
        start = end + 1;
    }
    return at;
}

std::vector<std::string> Stage::unused_variants() const {
    std::vector<std::string> out;
    for (const auto& [key, value] : chosen_)
        if (!usedChoices_.contains(key)) out.push_back(key);
    return out;
}

std::vector<std::string> Stage::known_variant_sets() const { return {knownSets_.begin(), knownSets_.end()}; }

}  // namespace fa::usd
