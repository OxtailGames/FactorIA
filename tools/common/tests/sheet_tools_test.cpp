// The frame tools the sheet commands and the sheet checks share (fa/tooling/sheet_tools.h, M81).
#include <doctest.h>

#include "asset_test_helpers.h"
#include "fa/tooling/sheet_tools.h"

using namespace fa;
using namespace fa::testing;

namespace {

// Three 4x4 frames: a red square, the same square one pixel to the right, and an empty one.
Image red_square(int x) {
    Image img = make_image(4, 4, {0, 0, 0, 0});
    fill_rect(img, x, 1, 2, 2, {255, 0, 0, 255});
    return img;
}

}  // namespace

TEST_CASE("frame_difference: 0 for equal frames, grows with what changed, symmetric") {
    const Image a = red_square(0), b = red_square(1), far = red_square(2), empty = make_image(4, 4, {0, 0, 0, 0});
    CHECK(frame_difference(a, a) == 0);
    const double moved = frame_difference(a, b);
    const double gone = frame_difference(a, empty);
    CHECK(moved > 0);
    CHECK(frame_difference(a, far) >
          moved);  // a shape that moved off its old place differs more than one that moved a pixel
    CHECK(frame_difference(b, a) == doctest::Approx(moved));
    CHECK(moved == doctest::Approx(4.0 / 16.0));  // 4 of 16 pixels change alpha from 0 to 1 or back
    CHECK(gone == doctest::Approx(4.0 / 16.0));   // 4 of 16 pixels lose all their alpha
}

TEST_CASE("frame_difference: pictures of another size or empty ones do not differ") {
    const Image a = red_square(0), other = make_image(5, 4, {0, 0, 0, 0});
    CHECK(frame_difference(a, other) == 0);
    CHECK(frame_difference(Image{}, Image{}) == 0);
}
