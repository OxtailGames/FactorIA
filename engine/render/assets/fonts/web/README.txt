DejaVuSans.ttf here is DejaVuSans.ttf of the folder above cut down to the characters a small web player needs: printable
ASCII, Latin-1 (U+00A0-U+00FF), Latin Extended-A (U+0100-U+017F), the general punctuation of running text (dashes, curly
quotes, bullet, ellipsis, per mille, prime, guillemets), the euro sign, the trade mark sign, arrows, a few math and check
marks, the replacement character U+FFFD and the empty box U+25A1. 434 glyphs, 46,928 bytes instead of 759,720. Greek,
Cyrillic, Vietnamese and every other script are NOT in it: a game that shows them in a web player built with
FA_WEB_SIZE=ON names a font of its own (Text.font, localization.fallbackFonts).

It is embedded in place of the full font only by a web build with FA_WEB_SIZE=ON (preset web-playable, engine/render/
CMakeLists.txt). Every other build embeds the full font. The font keeps its shaping tables (GSUB, GPOS, kerning) and its
name strings, so the DejaVu license (../DejaVu-LICENSE.txt) still applies to it and its name is unchanged.

How it was made (no program is needed at build time; run this again only to change the set of characters):

  factoria call --project <any project folder> assets.subset_font '{
    "source": "<repo>/engine/render/assets/fonts/DejaVuSans.ttf",
    "out": "assets/fonts/DejaVuSans.ttf",
    "keep": "<U+0100-U+017F, U+2010-U+2015 U+2018-U+201B U+201C U+201D U+201E U+2020 U+2021 U+2022 U+2026 U+2030
             U+2032 U+2033 U+2039 U+203A U+20AC U+2122 U+2190-U+2193 U+2212 U+2260 U+2264 U+2265 U+25A1 U+FFFD
             U+2713 U+2714 U+2605 U+2606 U+266A as UTF-8>"}'

then copy the file written under the project's assets/fonts/ here. (factoria 0.46.0, HarfBuzz subsetter, hinting dropped.)
engine/render/tests/font_subset_tests.cpp checks that the characters above are in the file, so a new copy that lost
one fails the render tests.

PressStart2P-Regular.ttf is not cut down: its license (OFL) reserves the font name, a cut-down copy is a modified version
that could not keep it, and the whole file is 118 KB.
