// resolve_location (fa/ai/http.h): where the curl executable backend says a redirect ended.
#include "doctest.h"
#include "fa/ai/http.h"

using fa::ai::resolve_location;

TEST_CASE("resolve_location: absolute, scheme-relative, path and relative Location headers") {
    const std::string base = "https://github.com/OxtailGames/FactorIA/releases/download/v0.40.0/FactorIA.zip?x=1#frag";
    // Absolute, whatever the host.
    CHECK(resolve_location(base, "https://objects.githubusercontent.com/a/b?c=d") ==
          "https://objects.githubusercontent.com/a/b?c=d");
    // Scheme-relative: another HOST, never a path on the old one.
    CHECK(resolve_location(base, "//evil.test/payload") == "https://evil.test/payload");
    CHECK(resolve_location("http://a.test/x", "//b.test/y") == "http://b.test/y");
    // A path on the same host.
    CHECK(resolve_location(base, "/login?return_to=https://github.com/x") ==
          "https://github.com/login?return_to=https://github.com/x");
    CHECK(resolve_location("https://a.test", "/p") == "https://a.test/p");
    // Relative to the folder of the base path (its query and fragment never count).
    CHECK(resolve_location("https://a.test/dir/file?q=a/b", "other.zip") == "https://a.test/dir/other.zip");
    CHECK(resolve_location("https://a.test", "other.zip") == "https://a.test/other.zip");
    CHECK(resolve_location("https://a.test/dir/file?q=1", "?q=2") == "https://a.test/dir/file?q=2");
    // A "://" inside the query of a relative Location is not a scheme.
    CHECK(resolve_location("https://a.test/dir/file", "go?to=https://b.test/") ==
          "https://a.test/dir/go?to=https://b.test/");
    // A scheme without "//" is a scheme, not a relative path: it is returned as it is, so the caller refuses it.
    CHECK(resolve_location(base, "https:evil.com/payload") == "https:evil.com/payload");
    CHECK(resolve_location(base, "HTTPS:evil.com") == "HTTPS:evil.com");
    CHECK(resolve_location(base, "http:/evil.com") == "http:/evil.com");
    CHECK(resolve_location(base, "a+b-c.d:rest") == "a+b-c.d:rest");
    // A colon after a "/", "?" or "#", or in a name that is not a scheme, is still a relative reference.
    CHECK(resolve_location("https://a.test/dir/file", "dir/x:y") == "https://a.test/dir/dir/x:y");
    CHECK(resolve_location("https://a.test/dir/file", "./x:y") == "https://a.test/dir/./x:y");
    CHECK(resolve_location("https://a.test/dir/file", "1x:y") == "https://a.test/dir/1x:y");
    // A base that is not an address: the Location is all there is.
    CHECK(resolve_location("not an address", "/p") == "/p");
}
