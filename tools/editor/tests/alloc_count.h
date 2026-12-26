#pragma once
// Counts what the test program asks of the heap on this thread (alloc_count.cpp replaces operator new): what a test of
// "an unchanged frame asks for nothing" reads.
#include <cstddef>

namespace fa::editor::testing {
std::size_t allocations();  // since the program started, of the calling thread
}
