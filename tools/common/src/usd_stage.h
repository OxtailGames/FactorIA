// The composed stage of a USD source: the layers it is made of (usd_package.cpp finds and reads them) and what they say
// together (usd_stage.cpp). Private to the usd_*.cpp files.
//
// Composition follows the documented strength order: the layer stack itself (a layer, then its sublayers), then what it
// inherits, its variant sets, its references, its payloads and, weakest of all, what it specializes. A prim's "index" is
// that tree of arcs; its children are composed from the children of every node of the tree.
#pragma once

#include <filesystem>
#include <set>

#include "usd_layer.h"

namespace fa::usd {

// ---- files -----------------------------------------------------------------------------------------------------

using BytesPtr = std::shared_ptr<const std::vector<std::uint8_t>>;

// A .usdz package: a zip whose entries are stored, not compressed.
struct Package {
    struct Entry {
        std::string name;
        std::size_t offset = 0, size = 0;
    };
    BytesPtr bytes;
    std::vector<Entry> entries;  // in the order of the package; the first is its default layer
    std::map<std::string, std::size_t, std::less<>> byName;

    std::span<const std::uint8_t> data(const Entry& e) const { return std::span(*bytes).subspan(e.offset, e.size); }
};

Result<std::shared_ptr<const Package>> read_package(BytesPtr bytes, std::string_view file);

// Where a layer lives, to resolve the paths it names: a folder below the folder of the source, or a folder inside a
// package. Folders are UTF-8 with '/' and no "." or ".." ("" is the root).
struct Anchor {
    std::shared_ptr<const Package> package;
    std::string folder;
};

// A file the source names.
struct Found {
    std::shared_ptr<const Package> package;
    std::string path;
};

struct Loaded {
    std::shared_ptr<const Layer> layer;
    Anchor anchor;
    std::string name;  // what errors and warnings call it
};

class Files {
public:
    // `root` is the folder of the source; empty reads no other file from disk.
    Files(std::filesystem::path root, Budget& budget) : root_(std::move(root)), budget_(budget) {}

    // The file an asset path names, seen from a layer at `from`. Nullopt when there is no such file. An error when the
    // path is remote, absolute or leads out of the folder of the source (or of the package).
    Result<std::optional<Found>> find(const Anchor& from, std::string_view asset) const;
    Result<BytesPtr> read(const Found& file);
    // The layer of a file, read once (of a .usdz, its default layer).
    Result<Loaded> layer(const Found& file);
    // The layer of bytes in memory: the source itself.
    Result<Loaded> open(BytesPtr bytes, const Anchor& anchor, const std::string& name, const std::string& key);

private:
    std::filesystem::path root_;
    Budget& budget_;
    std::map<std::pair<const Package*, std::string>, Loaded> layers_;
    std::map<std::string, Loaded> loaded_;
    std::map<std::pair<const Package*, std::string>, BytesPtr> bytes_;
};

// ---- composition ------------------------------------------------------------------------------------------------

struct LayerStack {
    struct Entry {
        std::shared_ptr<const Layer> layer;
        Anchor anchor;
        std::string name;
        double offset = 0.0, scale = 1.0;  // time in the stack = offset + scale * time in the layer
    };
    std::vector<Entry> layers;  // strongest first
    double timeCodesPerSecond = 24.0;
    std::string defaultPrim;
};

// Translates the paths a layer authors (targets, connections) to the namespace of the stage.
struct PathMap {
    std::string from, to;
    bool keepOutside = false;  // an inherited class: paths outside it are the same paths
    std::shared_ptr<const PathMap> outer;
};
using PathMapPtr = std::shared_ptr<const PathMap>;

// One spec that says something about a prim.
struct Site {
    const PrimSpec* spec = nullptr;
    const LayerStack::Entry* entry = nullptr;
    double offset = 0.0, scale = 1.0;  // stage time = offset + scale * layer time
    PathMapPtr map;
};

// The reference and payload arcs above a node, for classes that a stronger layer stack also overrides.
struct ArcUp {
    const LayerStack* stack = nullptr;
    PathMapPtr map;
    double offset = 0.0, scale = 1.0;
    std::string from, to;  // the arc's prim there, and the prim that holds the arc
    std::shared_ptr<const ArcUp> up;
};

struct IndexNode {
    const LayerStack* stack = nullptr;
    std::string path;  // in the namespace of its layer stack
    PathMapPtr map;
    std::shared_ptr<const ArcUp> up;
    double offset = 0.0, scale = 1.0;
    std::vector<Site> sites;  // strongest first
    std::vector<IndexNode> inherits, variants, references, payloads, specializes;

    bool has_arcs() const {
        return !inherits.empty() || !variants.empty() || !references.empty() || !payloads.empty() ||
               !specializes.empty();
    }
    bool empty() const { return sites.empty() && !has_arcs(); }
};

struct Prim {
    std::string name, path;
    Specifier specifier = Specifier::Over;
    std::string typeName;
    std::string displayName;  // "" = none
    bool active = true, instanceable = false;
    int depth = 0;
    IndexNode index;
    std::vector<Site> sites;  // the specs of the index, strongest first
    std::vector<std::unique_ptr<Prim>> children;
    std::map<std::string_view, Prim*> byName;  // the children, for Stage::find
    bool childrenComposed = false;
    Prim* parent = nullptr;
};

// An attribute: the strongest spec that gives it a value or time samples.
struct Attribute {
    const Property* property = nullptr;
    const Site* site = nullptr;
    explicit operator bool() const { return property != nullptr; }
    bool animated() const { return property && !property->samples.empty(); }
    // The value at a stage time (between samples: linear for numbers, spherical for quaternions, held for text and
    // whole numbers). Without a time (rest), the pose the import stands in: the first sample when there are samples,
    // else the default. Null when there is none, or the value is blocked there.
    ValuePtr at(double stageTime) const;
    ValuePtr rest() const;
};

struct VariantReport {
    std::string prim, set, selected;
    std::vector<std::string> options;
};

class Stage {
public:
    Stage(Files& files, Budget& budget) : files_(files), budget_(budget) {}

    // Opens the root layer's stack. `variants` picks variants by set name, or by "/Prim{set}".
    Result<void> open(const Loaded& root, const std::map<std::string, std::string>& variants);

    Prim& root() { return root_; }
    const Layer& root_layer() const { return *stacks_.front()->layers.front().layer; }
    // The children of a prim, composed on the first call. Instances and inactive prims are handled here.
    Result<std::vector<Prim*>> children(Prim& prim);
    // The prim at a stage path, or null.
    Result<Prim*> find(std::string_view path);

    Attribute attribute(const Prim& prim, std::string_view name) const;
    // The names of the prim's properties that start with `prefix`, each once.
    std::vector<std::string> property_names(const Prim& prim, std::string_view prefix) const;
    // The targets of a relationship or the connections of an attribute, as stage paths. Each path counts against the
    // budget; once it is spent the list is empty and Budget::take refuses from then on.
    std::vector<std::string> targets(const Prim& prim, std::string_view name) const;
    // The metadata of an attribute, from the strongest spec that authors it.
    std::string interpolation(const Prim& prim, std::string_view name) const;
    std::string color_space(const Prim& prim, std::string_view name) const;
    int element_size(const Prim& prim, std::string_view name) const;
    bool stronger_than_descendants(const Prim& prim, std::string_view name) const;

    const std::vector<std::string>& warnings() const { return warnings_; }
    const std::vector<VariantReport>& variants() const { return variantReports_; }
    // The variant options of the user that no prim composed so far has.
    std::vector<std::string> unused_variants() const;
    std::vector<std::string> known_variant_sets() const;
    void warn(const std::string& what);

private:
    using Chain = std::vector<std::pair<const LayerStack*, std::string>>;

    Result<const LayerStack*> stack_for(const Loaded& loaded);
    Result<void> add_layers(LayerStack& stack, const Loaded& loaded, double offset, double scale,
                            std::vector<const Layer*>& chain, std::vector<std::string>& names);
    Result<bool> count_node(std::uint64_t count = 1);
    IndexNode stack_root(const LayerStack& stack) const;
    // The index of `path` in a layer stack, with the arcs of its ancestors.
    Result<IndexNode> compose_path(const LayerStack& stack, const std::string& path, PathMapPtr map,
                                   std::shared_ptr<const ArcUp> up, double offset, double scale, Chain& chain);
    Result<IndexNode> derive(const IndexNode& node, std::string_view name, Chain& chain);
    Result<void> expand(IndexNode& node, Chain& chain);
    Result<void> expand_classes(IndexNode& node, bool specialize, Chain& chain, std::vector<IndexNode>& out);
    Result<void> expand_arcs(IndexNode& node, bool payload, Chain& chain, std::vector<IndexNode>& out);
    Result<void> expand_variants(Prim& prim, IndexNode& node, Chain& chain);
    Result<void> check_cycle(const LayerStack& stack, const std::string& path, const Chain& chain) const;
    void flatten(const IndexNode& node, std::vector<Site>& out, std::vector<Site>& weakest) const;
    void finish(Prim& prim);

    Files& files_;
    Budget& budget_;
    std::vector<std::unique_ptr<LayerStack>> stacks_;
    std::map<const Layer*, const LayerStack*> stackOf_;
    Prim root_;
    std::map<std::string, std::string> chosen_;
    std::set<std::string> usedChoices_, knownSets_;
    std::vector<VariantReport> variantReports_;
    std::vector<std::string> warnings_;
    std::set<std::string> warned_;
    std::uint64_t nodes_ = 0, prims_ = 0;
    std::string file_;  // the source, in errors
};

// The last part of a path ("/A/B" -> "B") and the rest ("/A"; "" above the root).
std::string_view path_name(std::string_view path);
std::string_view path_parent(std::string_view path);
// True when `path` is `prefix` or lies below it.
bool path_within(std::string_view path, std::string_view prefix);

}  // namespace fa::usd
