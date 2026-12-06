// The host allowlist of a web export (export.web.allowedHosts of factoria.json, docs/exporting/EXPORTING_WEB.md): a pure
// function, so the player (which links the engine, not the tools) and the tests share one rule.
#pragma once

#include <span>
#include <string>
#include <string_view>

namespace fa {

// True when `host` (what the browser calls location.host: a name, or an address, with the port when it is not the scheme's
// default, e.g. "games.example.com", "localhost:8080", "[::1]:3000") is allowed by `allowed`.
//
// Each entry is an exact host ("example.com") or "*.example.com", which matches any subdomain at any depth ("a.example.com",
// "a.b.example.com") but not "example.com" itself. Rules:
//  - Case-insensitive (ASCII letters only; an internationalized name is compared as given, so write it the way the browser
//    reports it, in its punycode "xn--" form).
//  - A trailing dot ("example.com.") is ignored on the host and on the entry.
//  - An entry without a port allows that host on any port. An entry with a port ("games.example.com:8080") allows only
//    that port; location.host leaves out a scheme's default port (80, 443), so write such an entry without it.
//  - IPv6 addresses are written in brackets, as browsers report them ("[::1]").
//  - An empty `allowed` allows every host (no list, no restriction); an empty `host` is allowed by nothing else.
bool web_host_allowed(std::string_view host, std::span<const std::string> allowed);

}  // namespace fa
