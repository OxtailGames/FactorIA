// mask_js_source: which line terminators end a `//` comment and which end a string. JavaScript's line terminators are \n, \r,
// U+2028 and U+2029; all four end a `//` comment, but only \n and \r end a '...' or "..." string (ES2019 lets U+2028 and
// U+2029 stand inside a string, and QuickJS follows). A template never ends at a line.

#include <doctest.h>

#include <string>

#include "fa/core/js_capability_scan.h"

using namespace fa;

namespace {
const std::string kLs = "\xE2\x80\xA8";
const std::string kPs = "\xE2\x80\xA9";
}  // namespace

TEST_CASE("mask_js_source: every line terminator ends a // comment") {
    for (const std::string& brk : {std::string("\n"), std::string("\r"), kLs, kPs}) {
        const MaskedJs m = mask_js_source("// c" + brk + "code()");
        CHECK(m.code.find("code()") != std::string::npos);
        CHECK(m.code.find('c') == m.code.find("code()"));  // the comment's own text is blanked
    }
}

TEST_CASE("mask_js_source: a string ends at \\n and \\r, not at U+2028 or U+2029") {
    for (const std::string& brk : {kLs, kPs}) {
        // the quote stays open across the separator: the "//" after it is string text, and the call after it is code
        const MaskedJs m = mask_js_source("var s = 'a" + brk + "// x'; f();");
        CHECK(m.bare.find("// x") == std::string::npos);
        CHECK(m.bare.find("f()") != std::string::npos);
        const MaskedJs d = mask_js_source("var s = \"a" + brk + "/*\"; g(); var z = '*/';");
        CHECK(d.bare.find("g()") != std::string::npos);
        CHECK(d.code.find("g()") != std::string::npos);
    }
    for (const std::string& brk : {std::string("\n"), std::string("\r")}) {
        // an unterminated string ends at the line: the call on the next line is code again
        const MaskedJs m = mask_js_source("var s = 'a" + brk + "f();");
        CHECK(m.bare.find("f()") != std::string::npos);
    }
}

TEST_CASE("mask_js_source: no line terminator ends a template") {
    for (const std::string& brk : {std::string("\n"), std::string("\r"), kLs, kPs}) {
        const MaskedJs m = mask_js_source("var s = `a" + brk + "hidden()`; f();");
        CHECK(m.bare.find("hidden()") == std::string::npos);
        CHECK(m.bare.find("f()") != std::string::npos);
    }
}
