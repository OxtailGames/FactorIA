#pragma once

namespace fa::snap {

// Reaches the private members of the class it is specialised for, so that the World snapshot (world_snapshot.h) can copy
// and hash them. A class opts in with `template <class> friend struct snap::Access;`.
template <class T>
struct Access;

}  // namespace fa::snap
