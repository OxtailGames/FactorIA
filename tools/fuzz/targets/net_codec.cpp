// The values of a replicated world (fa/scene/net_codec.h): a layout of fields followed by their values, as another machine
// sends them. Properties: a layout that is read names only fields this build has and is read the same after being written
// again; a value that is read can be applied to a component.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/net_codec.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    using namespace fa;
    static const bool ready = [] {
        fa::fuzz::quiet();
        ensure_builtin_components();
        return true;
    }();
    (void)ready;
    net::BitReader in({data, size});
    std::vector<NetField> fields;
    if (!net::decode_layout(in, fields)) return 0;

    net::BitWriter again;
    net::encode_layout(again, fields);
    net::BitReader reread(again.data());
    std::vector<NetField> second;
    if (!net::decode_layout(reread, second) || second.size() > fields.size())
        fa::fuzz::fail("a layout cannot be read again");

    for (int round = 0; round < 16 && in.ok() && !fields.empty(); ++round) {
        for (const NetField& field : fields) {
            net::NetValue value;
            if (!net::decode_value(in, field, value)) return 0;
            if (field.script()) continue;
            DefaultObject object(*field.type);
            net::apply_field(
                field, object.get(), value, [](const net::NetRef&, Entity&) { return false; }, DVec3{});
        }
    }
    return 0;
}
