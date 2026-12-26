// Memory for the script heap arena (script_arena.h): a range of address space reserved once and committed as it grows. The
// range never moves, so an image of the heap can be copied back to the same addresses. One file per platform family; the web
// has no reservation, so there reserve() takes the memory (the arena asks for small chunks).
#pragma once

#include <cstddef>

namespace fa::vmem {

// Reserves `bytes` of address space (no memory behind them yet). nullptr when the system refuses.
void* reserve(std::size_t bytes);
// Makes [base + from, base + to) readable and writable. False when the system has no memory for it.
bool commit(void* base, std::size_t from, std::size_t to);
void release(void* base, std::size_t bytes);
// The unit sizes and commits are rounded to: the page, and on Windows the 64 KB allocation granularity.
std::size_t granularity();

}  // namespace fa::vmem
