// How a number is written and read (fa/toolui/number_text.h).
#include "fa/toolui/number_text.h"

#include <cmath>
#include <cstdlib>
#include <string>

#include "fa/core/json.h"

namespace fa::toolui {

namespace {

constexpr int kMaxParentheses = 32;

bool digit(char c) { return c >= '0' && c <= '9'; }

// A recursive descent over the text: sum, product, signed value.
struct Reader {
    std::string_view text;
    std::size_t at = 0;
    int depth = 0;

    char peek() {
        while (at < text.size() && (text[at] == ' ' || text[at] == '\t')) ++at;
        return at < text.size() ? text[at] : '\0';
    }

    std::optional<double> sum() {
        std::optional<double> out = product();
        while (out && (peek() == '+' || peek() == '-')) {
            const bool add = text[at++] == '+';
            const std::optional<double> next = product();
            if (!next) return std::nullopt;
            out = add ? *out + *next : *out - *next;
        }
        return out;
    }

    std::optional<double> product() {
        std::optional<double> out = signed_value();
        while (out && (peek() == '*' || peek() == '/')) {
            const bool times = text[at++] == '*';
            const std::optional<double> next = signed_value();
            if (!next) return std::nullopt;
            out = times ? *out * *next : *out / *next;
        }
        return out;
    }

    std::optional<double> signed_value() {
        bool negative = false;
        while (peek() == '+' || peek() == '-') negative = (text[at++] == '-') != negative;
        std::optional<double> out;
        if (peek() == '(') {
            if (++depth > kMaxParentheses) return std::nullopt;
            ++at;
            out = sum();
            --depth;
            if (!out || peek() != ')') return std::nullopt;
            ++at;
        } else {
            out = number();
        }
        if (out && negative) out = -*out;
        return out;
    }

    // Read by the JSON parser, which rounds correctly and knows no locale: the token is rewritten as JSON wants it.
    std::optional<double> number() {
        const auto digits = [&](std::string& into) {
            std::size_t count = 0;
            for (; at < text.size() && digit(text[at]); ++at, ++count) into += text[at];
            return count;
        };
        peek();
        std::string whole, fraction;
        const std::size_t before = digits(whole);
        std::size_t after = 0;
        if (at < text.size() && text[at] == '.') {
            ++at;
            after = digits(fraction);
        }
        if (before + after == 0) return std::nullopt;
        const std::size_t first = whole.find_first_not_of('0');
        std::string token = first == std::string::npos ? std::string("0") : whole.substr(first);
        if (after > 0) token += "." + fraction;
        if (at < text.size() && (text[at] == 'e' || text[at] == 'E')) {
            ++at;
            token += 'e';
            if (at < text.size() && (text[at] == '+' || text[at] == '-')) token += text[at++];
            if (digits(token) == 0) return std::nullopt;
        }
        const Json parsed = Json::parse(token, nullptr, false);
        if (!parsed.is_number()) return std::nullopt;  // too large to hold
        return parsed.get<double>();
    }
};

}  // namespace

std::string format_number(double value, int decimals) {
    if (!std::isfinite(value)) return {};
    const double factor = std::pow(10.0, decimals < 0 ? 0 : decimals > 9 ? 9 : decimals);
    if (std::abs(value) < 1.0e15) value = std::round(value * factor) / factor;
    if (value == 0.0) value = 0.0;  // no "-0"
    std::string out = Json(value).dump();
    if (const std::size_t e = out.find('e'); e != std::string::npos) {
        // The same digits written out: "-5e-05" is "-0.00005".
        const bool negative = out.front() == '-';
        std::string digits;
        long long point = -1;  // where the dot goes, in digits
        for (std::size_t i = negative ? 1 : 0; i < e; ++i) {
            if (out[i] == '.')
                point = static_cast<long long>(digits.size());
            else
                digits += out[i];
        }
        if (point < 0) point = static_cast<long long>(digits.size());
        point += std::strtol(out.c_str() + e + 1, nullptr, 10);
        const long long count = static_cast<long long>(digits.size());
        std::string plain = negative ? "-" : "";
        if (point <= 0)
            plain += "0." + std::string(static_cast<std::size_t>(-point), '0') + digits;
        else if (point >= count)
            plain += digits + std::string(static_cast<std::size_t>(point - count), '0');
        else
            plain += digits.substr(0, static_cast<std::size_t>(point)) + "." +
                     digits.substr(static_cast<std::size_t>(point));
        out = std::move(plain);
    }
    if (out.size() > 2 && out.ends_with(".0")) out.resize(out.size() - 2);
    return out;
}

std::optional<double> evaluate_number(std::string_view text) {
    if (text.size() > kMaxNumberText) return std::nullopt;
    Reader reader{text};
    const std::optional<double> out = reader.sum();
    if (!out || reader.peek() != '\0' || reader.at < text.size() || !std::isfinite(*out)) return std::nullopt;
    return out;
}

}  // namespace fa::toolui
