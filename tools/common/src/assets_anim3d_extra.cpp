// More anim3d.* commands, in their own file so packages that add them do not edit assets_anim3d.cpp (helpers: assets_anim3d_internal.h).
#include "assets_anim3d_internal.h"

namespace fa::assets_detail {

void register_anim3d_extra_commands(CommandRegistry&, const std::string&) {}

}  // namespace fa::assets_detail
