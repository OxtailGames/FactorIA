// The editing model of a single-line text field (fa/core/text_edit.h): pure functions over text, caret and anchor.
#include <doctest.h>

#include <string>

#include "fa/core/text_edit.h"
#include "fa/core/utf8.h"

using namespace fa;

namespace {
namespace te = fa::text_edit;

te::State st(const char* text, int caret, int anchor = -1) {
    return te::State{text, caret, anchor < 0 ? caret : anchor};
}

constexpr const char* kEAcute = "\xC3\xA9";  // U+00E9
constexpr const char* kEComb = "e\xCC\x81";  // e + U+0301: two code points, one character
constexpr const char* kFamily = "\xF0\x9F\x91\xA8\xE2\x80\x8D\xF0\x9F\x91\xA9";  // man ZWJ woman
constexpr const char* kFlagEs = "\xF0\x9F\x87\xAA\xF0\x9F\x87\xB8";              // two regional indicators
}  // namespace

TEST_CASE("text_edit insert: at the caret, over a selection, UTF-8, maxLength in code points, newlines dropped") {
    te::Options o;
    te::State s = st("held", 2);
    CHECK(te::insert(s, "XY", o));
    CHECK(s.text == "heXYld");
    CHECK(s.caret == 4);
    CHECK(s.anchor == 4);
    s = st("hello", 3, 1);  // the selection "el" l...: anchor 1, caret 3 selects "el"
    CHECK(te::insert(s, kEAcute, o));
    CHECK(s.text == std::string("h") + kEAcute + "lo");
    CHECK(s.caret == 2);
    s = st("abcd", 4, 0);  // backwards selection of everything
    CHECK(te::insert(s, "z", o));
    CHECK(s.text == "z");
    // maxLength counts code points and the selection makes room
    o.maxLength = 4;
    s = st("abcd", 4);
    CHECK_FALSE(te::insert(s, "e", o));
    CHECK(s.text == "abcd");
    s = st("abcd", 1, 3);
    CHECK(te::insert(s, "XYZW", o));
    CHECK(s.text == "aXYd");  // 2 removed, 2 fit
    s = st("ab", 2);
    CHECK(te::insert(s, "cdef", o));
    CHECK(s.text == "abcd");
    // single line: newlines, tabs and control characters are dropped, nothing left = no change (and a selection stays)
    o.maxLength = 0;
    s = st("a", 1, 0);
    CHECK_FALSE(te::insert(s, "\r\n\t\x01", o));
    CHECK(s.text == "a");
    CHECK(s.anchor == 0);
    s = st("", 0);
    CHECK(te::insert(s, "x\ny\r\nz\tw", o));
    CHECK(s.text == "xyzw");
    CHECK(te::sanitize("a\nb", false) == "a\nb");
    CHECK(te::sanitize("a\r\nb\tc", false) == "a\n\nbc");
}

TEST_CASE("text_edit backspace and delete: a character, a selection, a word, a whole cluster") {
    te::State s = st("hello world", 11);
    CHECK(te::backspace(s, false));
    CHECK(s.text == "hello worl");
    CHECK(te::backspace(s, true));  // the word before the caret
    CHECK(s.text == "hello ");
    CHECK(s.caret == 6);
    CHECK(te::backspace(s, true));  // the space and the word before it
    CHECK(s.text == "");
    CHECK_FALSE(te::backspace(s, false));
    s = st("hello world", 0);
    CHECK_FALSE(te::backspace(s, false));
    CHECK(te::del(s, false));
    CHECK(s.text == "ello world");
    CHECK(te::del(s, true));  // to the end of the word
    CHECK(s.text == " world");
    CHECK(te::del(s, true));  // the space and the next word
    CHECK(s.text == "");
    CHECK_FALSE(te::del(s, false));
    // a selection goes whole, either direction, whatever the key
    s = st("abcdef", 4, 1);
    CHECK(te::backspace(s, true));
    CHECK(s.text == "aef");
    CHECK(s.caret == 1);
    s = st("abcdef", 1, 4);
    CHECK(te::del(s, false));
    CHECK(s.text == "aef");
    CHECK(s.caret == 1);
    // punctuation is a word of its own
    s = st("a, b", 4);
    CHECK(te::backspace(s, true));
    CHECK(s.text == "a, ");
    // clusters
    s = st((std::string("a") + kEComb + "b").c_str(), 4);
    CHECK(te::backspace(s, false));  // b
    CHECK(te::backspace(s, false));  // e + the accent
    CHECK(s.text == "a");
    s = st((std::string("a") + kEComb + "b").c_str(), 1);
    CHECK(te::del(s, false));
    CHECK(s.text == "ab");
    s = st((std::string("x") + kFamily + kFlagEs).c_str(), 6);
    CHECK(te::backspace(s, false));  // the flag is two indicators
    CHECK(s.text == std::string("x") + kFamily);
    CHECK(te::backspace(s, false));  // man ZWJ woman: one
    CHECK(s.text == "x");
}

TEST_CASE("text_edit movement: arrows, words, Home / End, extending, collapsing, select all and word") {
    te::State s = st("one two  three", 14);
    te::move_left(s, true, false);
    CHECK(s.caret == 9);
    te::move_left(s, true, false);
    CHECK(s.caret == 4);
    te::move_left(s, true, false);
    CHECK(s.caret == 0);
    te::move_left(s, false, false);
    CHECK(s.caret == 0);
    te::move_right(s, true, false);
    CHECK(s.caret == 3);
    te::move_right(s, true, false);
    CHECK(s.caret == 7);
    te::move_right(s, false, true);  // Shift+Right: the anchor stays
    CHECK(s.caret == 8);
    CHECK(s.anchor == 7);
    CHECK(te::selected_text(s) == " ");
    te::move_left(s, false, false);  // with a selection and no Shift: to the left end of it
    CHECK(s.caret == 7);
    CHECK(s.anchor == 7);
    te::move_home(s, true);
    CHECK(s.caret == 0);
    CHECK(s.anchor == 7);
    CHECK(te::selected_text(s) == "one two");
    te::move_right(s, false, false);  // to the right end of the selection
    CHECK(s.caret == 7);
    CHECK(s.anchor == 7);
    te::move_end(s, false);
    CHECK(s.caret == 14);
    CHECK(s.anchor == 14);
    te::select_all(s);
    CHECK(s.anchor == 0);
    CHECK(s.caret == 14);
    te::select_word_at(s, 5);
    CHECK(te::selected_text(s) == "two");
    te::select_word_at(s, 7);  // on the spaces: the spaces
    CHECK(te::selected_text(s) == "  ");
    te::select_word_at(s, 14);  // at the end: the last word
    CHECK(te::selected_text(s) == "three");
    te::set_caret(s, 2, false);
    CHECK(s.caret == 2);
    CHECK(s.anchor == 2);
    te::set_caret(s, 6, true);
    CHECK(s.anchor == 2);
    CHECK(te::selected_text(s) == "e tw");
}

TEST_CASE("text_edit: UTF-8 multi-byte text, clusters never split, indices are clamped and snapped") {
    const std::string text = std::string("h") + kEAcute + kEComb + "z";  // h, é, e + accent, z: 5 code points
    te::State s = st(text.c_str(), 5);
    CHECK(te::length(s) == 5);
    te::move_left(s, false, false);  // before z
    CHECK(s.caret == 4);
    te::move_left(s, false, false);  // before "e + accent": two code points at once
    CHECK(s.caret == 2);
    te::move_left(s, false, false);
    CHECK(s.caret == 1);
    te::move_right(s, false, false);
    te::move_right(s, false, false);
    CHECK(s.caret == 4);
    CHECK(te::snap_to_boundary(text, 3) == 2);  // inside the cluster
    CHECK(te::snap_to_boundary(text, 99) == 5);
    CHECK(te::snap_to_boundary(text, -4) == 0);
    s = st(text.c_str(), 3, 99);
    te::normalize(s);
    CHECK(s.caret == 2);
    CHECK(s.anchor == 5);
    CHECK(te::selected_text(s) == std::string(kEComb) + "z");
    // an ill-formed byte is one U+FFFD and does not break the model
    const char kBadBytes[] = "a\xFF"
                             "b";  // two literals: "a\xFFb" would read the b as part of the escape
    te::State bad = st(kBadBytes, 3);
    CHECK(te::length(bad) == 3);
    CHECK(te::backspace(bad, false));
    CHECK(te::length(bad) == 2);
    // an emoji with a skin tone and a variation selector are one character
    te::State e = st("\xF0\x9F\x91\x8D\xF0\x9F\x8F\xBD\xE2\x9D\xA4\xEF\xB8\x8F", 4);  // thumbs up + tone, heart + VS16
    te::move_left(e, false, false);
    CHECK(e.caret == 2);
    te::move_left(e, false, false);
    CHECK(e.caret == 0);
}

TEST_CASE("text_edit cut and copy of the selection") {
    te::State s = st("abcdef", 4, 2);
    CHECK(te::selected_text(s) == "cd");
    CHECK(te::cut(s) == "cd");
    CHECK(s.text == "abef");
    CHECK(s.caret == 2);
    CHECK(te::cut(s).empty());  // nothing selected: nothing cut
    CHECK(s.text == "abef");
    CHECK(te::selected_text(s).empty());
}

