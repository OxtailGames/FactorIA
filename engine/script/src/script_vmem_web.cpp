// wasm has no address-space reservation: reserve() takes the memory (linear memory never shrinks, so the arena of the web is
// a chain of chunks, script_arena.h). The whole file is the web's; elsewhere the suffix keeps it out of the build.
#include "script_vmem.h"

#include <cstdlib>

namespace fa::vmem {

std::size_t granularity() { return 65536; }
void* reserve(std::size_t bytes) { return std::aligned_alloc(16, bytes & ~static_cast<std::size_t>(15)); }
bool commit(void*, std::size_t, std::size_t) { return true; }
void release(void* base, std::size_t) { std::free(base); }

}  // namespace fa::vmem
