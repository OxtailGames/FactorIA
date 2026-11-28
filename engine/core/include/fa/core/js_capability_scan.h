// What a project's JavaScript says it needs, read WITHOUT running it (no parser, no evaluation): the capabilities a project
// tool declares (`capabilities: [...]` of its default export) and those a test file asks for (the `capabilities` option of
// test(...)). One rule for everybody who must decide before code runs: the script system (a project that is not trusted
// does not evaluate a tool that asks for more than {read, state}, and skips such a test) and the trust record
// (fa/tooling/project_trust.h, the dialog's list of what a project can do).
//
// "Narrow" is exactly {read, state}: what every test gets and what a project that nobody trusted may run. Anything else
// (writeProject, writeAnywhere, network, process, spend, publish), a name that cannot be read statically (a variable, a
// spread) and a tool that says nothing and is not readOnly make a file "wide".
#pragma once

#include <string>
#include <string_view>
#include <vector>

namespace fa {

// The source with the places that are not code blanked, same length (newlines are kept), so an offset means the same in all
// three. `code`: comments blanked. `bare`: also the inside of strings and templates (the `${...}` of a template is code
// again). Regex literals are not recognised (telling a `/` from a division needs a parser): a quote inside one can only hide
// calls, never invent them.
struct MaskedJs {
    std::string code;
    std::string bare;
};
MaskedJs mask_js_source(const std::string& source);

// Whether a capability name is part of what a project that nobody trusted may use: "read" and "state".
bool capability_name_is_narrow(std::string_view name);
// The names of `names` that are not narrow, in order (what a test or a tool asks for beyond {read, state}).
std::vector<std::string> wide_capability_names(const std::vector<std::string>& names);

// The static scan itself. `isTool`: the source is a tool module (a missing declaration then follows readOnly: ["read"] when
// it is `readOnly: true`, else ["read","state","writeProject"]); else it is a test file (a missing option means the
// {read, state} of every test). `names` is exactly {"unknown"} when the declaration cannot be read statically.
struct DeclaredCapabilities {
    std::vector<std::string> names;
    std::string source;  // "declared" | "default" | "unknown"
    bool wide = false;
};
DeclaredCapabilities scan_declared_capabilities(const std::string& source, bool isTool);

// The name a tool module registers, read without running it: the first `name: "<text>"` after `export default`, with every
// character that is not a letter, digit or `_` replaced by `_` the way the script system cleans it. "" when there is none.
std::string scan_tool_name(const std::string& source);

}  // namespace fa
