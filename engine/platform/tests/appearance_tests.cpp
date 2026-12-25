// The parts of fa/platform/appearance.h that need no system.
#include <doctest.h>

#include "fa/platform/appearance.h"

using namespace fa;

TEST_CASE("appearance: GNOME's color-scheme") {
    CHECK(parse_color_scheme("'prefer-dark'\n") == std::optional<bool>(true));
    CHECK(parse_color_scheme("'prefer-light'\n") == std::optional<bool>(false));
    CHECK(parse_color_scheme("'default'\n") == std::optional<bool>(false));
    CHECK_FALSE(parse_color_scheme("").has_value());
}

TEST_CASE("appearance: Xft.dpi out of the X resources") {
    CHECK(parse_xft_dpi("Xft.antialias:\t1\nXft.dpi:\t144\nXft.hinting:\t1\n") == std::optional<float>(144.0f));
    CHECK(parse_xft_dpi("Xft.dpi: 96") == std::optional<float>(96.0f));
    CHECK(parse_xft_dpi("Xft.dpi:\t120.5\n") == std::optional<float>(120.5f));
    CHECK_FALSE(parse_xft_dpi("").has_value());
    CHECK_FALSE(parse_xft_dpi("Xft.antialias:\t1\n").has_value());
    CHECK_FALSE(parse_xft_dpi("Xft.dpi:\tbig\n").has_value());
    CHECK_FALSE(parse_xft_dpi("Xft.dpi:\t0\n").has_value());
    CHECK_FALSE(parse_xft_dpi("Xft.dpi:\t100000\n").has_value());
}
