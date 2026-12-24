// Private: a Box2D world kept in memory and put back in place.
#pragma once

#include <cstddef>
#include <cstdint>
#include <vector>

#include "box2d/box2d.h"

namespace fa::detail {

// Everything a Box2D world keeps between two steps: the b2World struct and the contents of the buffers it owns. Only
// good in the process that made it (it holds pointers: callbacks, user data).
struct B2WorldImage {
    b2WorldId id = b2_nullWorldId;
    std::vector<std::uint8_t> bytes;
};

enum class B2Restore {
    Done,
    NoWorld,       // the slot holds no world (or the image is empty)
    OtherSlot,     // the world is in another slot than the one the image was taken from
    OtherWorkers,  // the world has another number of workers
};

// Call both between steps, never from a Box2D callback. capture() reuses the image's memory.
void b2_image_capture(b2WorldId id, B2WorldImage& out);
// What a restore would answer, without doing it.
B2Restore b2_image_check(b2WorldId id, const B2WorldImage& image);
// Writes the image into the world it was taken from (or one made later in the same slot): every b2BodyId, b2ShapeId,
// b2JointId and b2ChainId of the capture is valid again, those made since are not. Anything but Done changes nothing.
// Other worlds are not touched.
B2Restore b2_image_restore(b2WorldId id, const B2WorldImage& image);

}  // namespace fa::detail
