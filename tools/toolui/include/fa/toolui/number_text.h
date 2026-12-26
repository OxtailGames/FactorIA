// The numbers of the number, slider and vector fields: how one is written and how a typed one is read, with arithmetic
// ("12*3"). Neither depends on the locale: the decimal mark is a point.
#pragma once

#include <cstddef>
#include <optional>
#include <string>
#include <string_view>

namespace fa::toolui {

// The longest text read as a number.
inline constexpr std::size_t kMaxNumberText = 256;

// `value` with at most `decimals` (0 to 9) after the point, no trailing zeros and never an exponent: "12.5", "3",
// "0.00005". "" when it is not finite.
std::string format_number(double value, int decimals);

// The value of "1.5", "-2e3", "12*3" or "(1+2)/4": the four operations, signs and parentheses. None for anything else,
// for a result that is not finite (1/0) and for a text longer than kMaxNumberText.
std::optional<double> evaluate_number(std::string_view text);

}  // namespace fa::toolui
