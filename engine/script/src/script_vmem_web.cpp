// wasm has no address-space reservation: the arena is one plain block, taken whole (linear memory never shrinks).
#include "script_vmem.h"

#include <cstdlib>

namespace fa::vmem {

std::size_t page_size() { return 65536; }
void* reserve(std::size_t bytes) { return std::aligned_alloc(16, bytes & ~static_cast<std::size_t>(15)); }
bool commit(void*, std::size_t, std::size_t) { return true; }
void release(void* base, std::size_t) { std::free(base); }

}  // namespace fa::vmem
