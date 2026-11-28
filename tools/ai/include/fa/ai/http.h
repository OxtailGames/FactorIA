// HTTP client: libcurl when built with FA_HAVE_CURL, otherwise the `curl`
// executable (spawned through the process runner). Proxies from the standard
// environment variables (HTTPS_PROXY, HTTP_PROXY, NO_PROXY) are honoured;
// loopback hosts (Ollama, LM Studio) always bypass the proxy.
#pragma once

#include <functional>
#include <map>
#include <string>
#include <string_view>
#include <vector>

#include "fa/ai/types.h"

namespace fa::ai {

struct HttpRequest {
    std::string method = "POST";
    std::string url;
    std::vector<std::pair<std::string, std::string>> headers;
    std::string body;
    double timeoutSeconds = 600;  // whole transfer
    double connectTimeoutSeconds = 30;
    const CancelFlag* cancel = nullptr;
    // Streaming: called with raw body chunks of a SUCCESSFUL (2xx) response as
    // they arrive; return false to abort. When set, the body is not buffered
    // (HttpResponse::body stays empty for 2xx). Error bodies are always buffered.
    std::function<bool(std::string_view chunk)> onData;
};

struct HttpResponse {
    int status = 0;                              // 0 = transport failure (see `error`)
    std::map<std::string, std::string> headers;  // lowercase names
    std::string body;
    std::string error;  // transport error text ("Could not resolve host...")
    // The address the body came from after the redirects were followed ("" when the backend could not tell: then the
    // request's own url is the best known). A download that must come from certain hosts checks this one too.
    std::string finalUrl;
    bool cancelled = false;
    bool ok() const { return status >= 200 && status < 300; }
    std::string header(std::string_view lowerName) const;
};

// Pluggable transport (tests inject fakes; providers take one).
using HttpTransport = std::function<HttpResponse(const HttpRequest&)>;

// Best available backend (libcurl, else curl executable).
HttpResponse http_request(const HttpRequest& request);
// Always the curl executable (used as fallback and in tests).
HttpResponse http_request_curl_exe(const HttpRequest& request);
// True when built with libcurl.
bool http_has_libcurl();

// The address a redirect's `Location` header points at, seen from `base` (the address that answered): absolute as it
// is, "//host/x" on another host with the scheme of `base`, "/path" on the host of `base`, "?query" and "#fragment" on
// its path, anything else relative to the folder of its path. The curl executable backend follows redirects by itself
// and uses this to tell `HttpResponse::finalUrl`.
std::string resolve_location(const std::string& base, const std::string& location);

// Parses "Retry-After" (seconds or HTTP-date not supported -> 0) in seconds.
double parse_retry_after(std::string_view value);

}  // namespace fa::ai
