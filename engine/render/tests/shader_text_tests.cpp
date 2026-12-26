// The text of the built-in shaders (M78): the generated headers keep the OpenGL, Direct3D and Metal dialects as zstd frames and
// engine/render/src/shader_text.h decodes them on first use (tools/shaders/shader_pack). This file sees every packed header at once
// (shader_text_index.h, written by tools/shaders/compile_shaders.sh: it defines FA_SHADER_TEXT_CHECK, so the frames and their tables
// are there on any backend, and the backends' macros, so the shader_desc functions of every packed dialect exist). It needs no GPU.
#include <doctest.h>

#include <atomic>
#include <cstdint>
#include <cstring>
#include <set>
#include <span>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/compress.h"
#include "shader_text.h"
#include "shader_text_index.h"

namespace {

using fa::shader_text::Entry;
using fa::shader_text::Pack;
using fa::shader_text::Texts;

const Entry* find_entry(const std::string& name) {
    for (const Texts* texts : kShaderTexts)
        for (std::size_t i = 0; i < texts->count; ++i)
            if (name == texts->entries[i].name) return &texts->entries[i];
    return nullptr;
}

const Texts* find_texts(const std::string& label) {
    for (const Texts* texts : kShaderTexts)
        if (label == texts->label) return texts;
    return nullptr;
}

// The dialects the headers pack, the backends that ask for each one, and how sokol-shdc starts every text of it.
struct Dialect {
    const char* name;
    std::vector<sg_backend> backends;
    std::vector<std::string> starts;
};

const std::vector<Dialect>& dialects() {
    static const std::vector<Dialect> all = {
        {"glsl300es", {SG_BACKEND_GLES3}, {"#version 300 es"}},
        {"glsl430", {SG_BACKEND_GLCORE}, {"#version 430"}},
        {"hlsl5", {SG_BACKEND_D3D11}, {}},
        {"metal",
         {SG_BACKEND_METAL_MACOS, SG_BACKEND_METAL_IOS, SG_BACKEND_METAL_SIMULATOR},
         {"#include <metal_stdlib>", "#pragma clang diagnostic"}},
    };
    return all;
}

bool is_of(const Texts& texts, const Dialect& d) {
    const std::string label = texts.label;
    return label.substr(label.rfind('.') + 1) == d.name;
}

bool starts_as(const char* text, const Dialect& d) {
    if (d.starts.empty()) return text[0] != '\0' && std::strstr(text, "#version") == nullptr;
    for (const std::string& start : d.starts)
        if (std::strncmp(text, start.c_str(), start.size()) == 0) return true;
    return false;
}

}  // namespace

// Declared in glsl_source.h: the tests that read a shader's GLSL ES text (highp checks) get it from the frames.
std::string glsl_source_from_header(const std::string& headerName, const std::string& key) {
    std::string name = key;
    if (!name.empty() && name.back() == '[') name.pop_back();
    const std::string base = headerName.substr(0, headerName.find('.'));
    const Texts* texts = find_texts(base + ".glsl300es");
    if (!texts) return {};
    for (std::size_t i = 0; i < texts->count; ++i) {
        const Entry& e = texts->entries[i];
        if (name != e.name) continue;
        const char* all = fa::shader_text::decoded(*texts->pack);
        return all ? std::string(all + e.offset, e.size - 1) : std::string();
    }
    return {};
}

TEST_CASE("shader text: every packed text decodes to the bytes sokol-shdc wrote (the hash taken when the header was "
          "generated)") {
    REQUIRE(std::size(kShaderTexts) > 0);
    // Every dialect of every packed header is listed, and no two entries share a label.
    std::set<std::string> labels;
    for (const Texts* t : kShaderTexts) CHECK(labels.insert(t->label).second);
    for (const char* label :
         {"mesh.glsl300es", "mesh.glsl430", "mesh.hlsl5", "mesh.metal", "blit.glsl300es", "hiz.glsl430"})
        CHECK(find_texts(label));
    std::size_t texts = 0;
    for (const Texts* t : kShaderTexts) {
        CAPTURE(t->label);
        const char* all = fa::shader_text::decoded(*t->pack);
        REQUIRE(all != nullptr);
        // The entries tile the decoded pack: each one starts where the one before ended, with a NUL last.
        std::size_t next = 0;
        for (std::size_t i = 0; i < t->count; ++i) {
            const Entry& e = t->entries[i];
            CAPTURE(e.name);
            CHECK(e.offset == next);
            REQUIRE(e.size > 1);
            REQUIRE(e.offset + e.size <= t->pack->textSize);
            CHECK(all[e.offset + e.size - 1] == '\0');
            CHECK(std::strlen(all + e.offset) == e.size - 1);
            CHECK(fa::shader_text::fnv1a64(all + e.offset, e.size) == e.hash);
            next = e.offset + e.size;
            ++texts;
        }
        CHECK(next == t->pack->textSize);
        // It is of the dialect its name says.
        bool known = false;
        for (const Dialect& d : dialects())
            if (is_of(*t, d)) known = starts_as(all, d);
        CHECK(known);
    }
    CHECK(texts > 100);
    // A floor far under what is there (more than 35 headers, up to four packs each): the sweep over the headers must not shrink to nothing unnoticed.
    CHECK(std::size(kShaderTexts) > 20);
}

TEST_CASE("shader text: a text is decoded once and the same pointer comes back") {
    const Texts* mesh = find_texts("mesh.glsl300es");
    REQUIRE(mesh != nullptr);
    const char* first = fa::shader_text::get(*mesh->pack, mesh->entries[0].offset);
    const char* second = fa::shader_text::get(*mesh->pack, mesh->entries[0].offset);
    CHECK(first == second);
    const std::size_t decoded = fa::shader_text::decoded_count();
    for (std::size_t i = 0; i < mesh->count; ++i)
        CHECK(fa::shader_text::get(*mesh->pack, mesh->entries[i].offset) != nullptr);
    CHECK(fa::shader_text::decoded_count() == decoded);  // the other texts of the pack were already there
    // A copy of the frame (another translation unit's copy of the header) is the same pack.
    std::vector<std::uint8_t> copy(mesh->pack->frame, mesh->pack->frame + mesh->pack->frameSize);
    const Pack other{copy.data(), copy.size(), mesh->pack->textSize};
    CHECK(fa::shader_text::get(other, mesh->entries[0].offset) == first);
    CHECK(fa::shader_text::decoded_count() == decoded);
    // An offset past the end is an empty string, never a read past the buffer.
    CHECK(std::string(fa::shader_text::get(*mesh->pack, mesh->pack->textSize)).empty());
}

TEST_CASE("shader text: threads asking for the same new text get one decode and one pointer") {
    std::string text = "#version 300 es\nvoid main() {}\n";
    for (int i = 0; i < 200; ++i) text += "// a line of a made-up shader, number " + std::to_string(i) + "\n";
    fa::CompressOptions options;
    options.codec = fa::Codec::Zstd;
    auto frame = fa::compress(
        std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(text.c_str()), text.size() + 1), options);
    REQUIRE(bool(frame));
    const Pack pack{frame->data(), frame->size(), text.size() + 1};
    const std::size_t before = fa::shader_text::decoded_count();
    std::vector<const char*> seen(4, nullptr);
    std::vector<std::thread> threads;
    for (std::size_t i = 0; i < seen.size(); ++i)
        threads.emplace_back([&, i] { seen[i] = fa::shader_text::get(pack, 0); });
    for (std::thread& t : threads) t.join();
    for (const char* s : seen) CHECK(s == seen[0]);
    CHECK(text == seen[0]);
    CHECK(fa::shader_text::decoded_count() == before + 1);
}

TEST_CASE("shader text: the cache key is the frame's content, not its address or a copy of it") {
    auto make = [](char letter) {
        std::string text = "#version 300 es\nvoid main() {}\n";
        for (int i = 0; i < 40; ++i)
            text += std::string("// line ") + letter + " of a made-up shader " + std::to_string(i) + "\n";
        fa::CompressOptions options;
        options.codec = fa::Codec::Zstd;
        auto frame = fa::compress(
            std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(text.c_str()), text.size() + 1),
            options);
        REQUIRE(bool(frame));
        return std::make_pair(text, std::move(*frame));
    };
    auto [textA, frameA] = make('A');
    auto [textB, frameB] = make('B');  // the same sizes, one letter per line different
    CHECK(textA.size() == textB.size());
    const char* a = nullptr;
    {
        std::vector<std::uint8_t> temporary = frameA;  // a frame that goes away: no key may point into it
        a = fa::shader_text::get({temporary.data(), temporary.size(), textA.size() + 1}, 0);
    }
    REQUIRE(a != nullptr);
    CHECK(textA == a);
    const char* b = fa::shader_text::get({frameB.data(), frameB.size(), textB.size() + 1}, 0);
    CHECK(textB == b);
    CHECK(a != b);
    const std::size_t decoded = fa::shader_text::decoded_count();
    CHECK(fa::shader_text::get({frameA.data(), frameA.size(), textA.size() + 1}, 0) ==
          a);  // the same bytes at another address
    CHECK(fa::shader_text::get({frameB.data(), frameB.size(), textB.size() + 1}, 0) == b);
    CHECK(fa::shader_text::decoded_count() == decoded);
}

TEST_CASE("shader text: two packs that share the first hash (one cache bucket) are told apart by the second") {
    auto make = [](char letter) {
        std::string text = "#version 300 es\nvoid main() {}\n";
        for (int i = 0; i < 40; ++i)
            text += std::string("// collision ") + letter + " of a made-up shader " + std::to_string(i) + "\n";
        fa::CompressOptions options;
        options.codec = fa::Codec::Zstd;
        auto frame = fa::compress(
            std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(text.c_str()), text.size() + 1),
            options);
        REQUIRE(bool(frame));
        return std::make_pair(text, std::move(*frame));
    };
    auto [textA, frameA] = make('A');
    auto [textB, frameB] = make('B');
    // The two hashes of the frames: different checks, so a shared key is the only thing the cache has to get past.
    std::uint64_t keyA = 0, checkA = 0, keyB = 0, checkB = 0;
    fa::shader_text::detail::hash_frame(frameA.data(), frameA.size(), keyA, checkA);
    fa::shader_text::detail::hash_frame(frameB.data(), frameB.size(), keyB, checkB);
    CHECK(checkA != checkB);
    struct SameKey {
        SameKey() { fa::shader_text::detail::set_same_key_for_test(true); }
        ~SameKey() { fa::shader_text::detail::set_same_key_for_test(false); }
    } sameKey;
    const std::size_t before = fa::shader_text::decoded_count();
    const char* a = fa::shader_text::get({frameA.data(), frameA.size(), textA.size() + 1}, 0);
    const char* b = fa::shader_text::get({frameB.data(), frameB.size(), textB.size() + 1}, 0);
    REQUIRE(a != nullptr);
    REQUIRE(b != nullptr);
    CHECK(a != b);
    CHECK(textA == a);
    CHECK(textB == b);
    CHECK(fa::shader_text::decoded_count() ==
          before + 2);  // both were decoded: the second did not take the first's text
    // Each one is found again in the shared bucket.
    CHECK(fa::shader_text::get({frameA.data(), frameA.size(), textA.size() + 1}, 0) == a);
    CHECK(fa::shader_text::get({frameB.data(), frameB.size(), textB.size() + 1}, 0) == b);
    CHECK(fa::shader_text::decoded_count() == before + 2);
}

TEST_CASE("shader text: a damaged frame gives an empty string, not a crash") {
    const Texts* blit = find_texts("blit.glsl300es");
    REQUIRE(blit != nullptr);
    std::vector<std::uint8_t> bad(blit->pack->frame, blit->pack->frame + blit->pack->frameSize);
    bad[bad.size() / 2] ^= 0x55;
    bad.back() ^= 0xFF;
    const Pack damaged{bad.data(), bad.size(), blit->pack->textSize};
    const std::string text = fa::shader_text::get(damaged, 0);
    // The decoder either notices (an empty string) or hands back other bytes: it must never hand back the original text.
    CHECK((text.empty() || fa::shader_text::fnv1a64(text.c_str(), blit->entries[0].size) != blit->entries[0].hash));
}

TEST_CASE("shader text: a pack whose textSize is wrong gives an empty string, not a crash") {
    const Texts* blit = find_texts("blit.glsl300es");
    REQUIRE(blit != nullptr);
    const Pack& good = *blit->pack;
    CHECK(std::string(fa::shader_text::get({good.frame, good.frameSize, good.textSize + 100}, 0)).empty());
    CHECK(std::string(fa::shader_text::get({good.frame, good.frameSize, good.textSize / 2}, 0)).empty());
    CHECK(fa::shader_text::decoded({good.frame, good.frameSize, 0}) == nullptr);
    CHECK(fa::shader_text::decoded({good.frame, 3, good.textSize}) == nullptr);  // a frame cut short
}

TEST_CASE("shader text: what every shader_desc hands to the driver is one of the recorded texts") {
    REQUIRE(std::size(kShaderDescs) > 0);
    std::set<std::string> seen;
    for (auto desc_fn : kShaderDescs) {
        for (const Dialect& dialect : dialects()) {
            for (const sg_backend backend : dialect.backends) {
                const sg_shader_desc* desc = desc_fn(backend);
                if (!desc) continue;  // a program of the desktop dialects only (hiz)
                REQUIRE(desc->label != nullptr);
                CAPTURE(desc->label);
                CAPTURE(dialect.name);
                for (const char* source :
                     {desc->vertex_func.source, desc->fragment_func.source, desc->compute_func.source}) {
                    if (!source) continue;
                    CHECK(starts_as(source, dialect));
                    // Its hash is the one of a recorded text of the dialect, and no other text hashes the same.
                    const std::size_t size = std::strlen(source) + 1;
                    const std::uint64_t hash = fa::shader_text::fnv1a64(source, size);
                    bool known = false;
                    for (const Texts* t : kShaderTexts) {
                        if (!is_of(*t, dialect)) continue;
                        for (std::size_t i = 0; i < t->count; ++i)
                            known = known || (t->entries[i].size == size && t->entries[i].hash == hash);
                    }
                    CHECK(known);
                    seen.insert(std::string(dialect.name) + ":" + source);
                }
            }
        }
    }
    CHECK(seen.size() > 120);
}

TEST_CASE("shader text: one Metal description answers for macOS, iOS and the simulator when it says the same for all") {
    std::size_t programs = 0;
    for (auto desc_fn : kShaderDescs) {
        const sg_shader_desc* macos = desc_fn(SG_BACKEND_METAL_MACOS);
        const sg_shader_desc* ios = desc_fn(SG_BACKEND_METAL_IOS);
        const sg_shader_desc* simulator = desc_fn(SG_BACKEND_METAL_SIMULATOR);
        // A program for one Metal platform has it for the others: an iPhone never finds a hole the Mac did not show.
        CHECK((macos == nullptr) == (ios == nullptr));
        CHECK((macos == nullptr) == (simulator == nullptr));
        programs += macos != nullptr && macos == ios && macos == simulator;
    }
    CHECK(programs > 50);
}

TEST_CASE("shader text: the readers of the highp tests find their text") {
    const std::string mesh = glsl_source_from_header("mesh.glsl.h", "mesh_fs_source_glsl300es[");
    CHECK(mesh.find("fa_ltc_quad") != std::string::npos);
    CHECK(glsl_source_from_header("mesh.glsl.h", "no_such_source_glsl300es").empty());
    CHECK(find_entry("mesh_fs_source_glsl300es") != nullptr);
}
