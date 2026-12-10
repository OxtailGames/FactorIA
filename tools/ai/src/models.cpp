// list_models: which models a provider offers (docs/ai-providers/AI_PROVIDERS_CONFIG.md, "Choosing a model").
#include <algorithm>

#include "fa/ai/anthropic.h"
#include "fa/ai/cli_agent.h"
#include "fa/ai/process.h"
#include "provider_util.h"
#include "util.h"

namespace fa::ai {

using namespace util;

namespace {

// GET `hr.url`; the "data" array of the reply. One try: the caller shows the error and the user can ask again.
Result<Json> get_model_list(std::string_view provider, HttpRequest hr, const ProviderRuntime& rt) {
    hr.method = "GET";
    HttpResponse resp = send_with_retry(rt, hr, 0, nullptr);
    if (!resp.ok()) {
        return make_error(describe_http_error(provider, resp),
                          resp.status == 404
                              ? "This server does not list its models at " + hr.url + ": type the model name."
                              : http_error_hint(provider, resp.status));
    }
    Json body = parse(resp.body);
    const Json* data = child(body, "data");
    if (!data || !data->is_array()) {
        return make_error(std::string(provider) + " answered without a \"data\" list of models",
                          "Reply: " + resp.body.substr(0, 200));
    }
    return *data;
}

Result<std::vector<ModelInfo>> list_anthropic(const ProviderConfig& cfg, const ProviderRuntime& rt) {
    auto auth = anthropic::resolve_auth(cfg, rt);
    if (!auth) return auth.error();
    HttpRequest hr;
    hr.url = trim_slashes(cfg.baseUrl.empty() ? "https://api.anthropic.com" : cfg.baseUrl) + "/v1/models?limit=1000";
    hr.headers = anthropic::build_headers(ChatRequest{}, *auth, cfg);
    hr.timeoutSeconds = 30;
    hr.connectTimeoutSeconds = 10;
    auto data = get_model_list("Anthropic", hr, rt);
    if (!data) return data.error();
    std::vector<ModelInfo> models;
    for (const Json& m : *data) {
        if (!str(m, "id").empty()) models.push_back({str(m, "id"), str(m, "display_name"), "", ""});
    }
    return models;
}

Result<std::vector<ModelInfo>> list_openai(const ProviderConfig& cfg, const ProviderRuntime& rt) {
    const std::string keyEnv = default_key_env(cfg);
    auto key = resolve_api_key(cfg, rt.env);
    if (!key.found() && !keyEnv.empty()) {
        return make_error("No API key for provider '" + cfg.name + "'",
                          "Set the " + keyEnv +
                              " environment variable, or \"apiKeyEnv\"/\"apiKey\" for this provider in "
                              "~/.factoria/ai.json.");
    }
    HttpRequest hr;
    hr.url = trim_slashes(cfg.baseUrl) + "/models";
    if (key.found()) hr.headers.emplace_back("Authorization", "Bearer " + key.key);
    for (const auto& kv : cfg.headers) hr.headers.push_back(kv);
    hr.timeoutSeconds = 30;
    hr.connectTimeoutSeconds =
        keyEnv.empty() ? 3 : 10;  // a local server (ollama, lmstudio) that is not running fails fast
    auto data = get_model_list(cfg.name, hr, rt);
    if (!data) return data.error();
    std::vector<ModelInfo> models;
    for (const Json& m : *data) {
        if (!str(m, "id").empty()) models.push_back({str(m, "id"), "", "", ""});
    }
    std::sort(models.begin(), models.end(), [](const ModelInfo& a, const ModelInfo& b) { return a.id < b.id; });
    return models;
}

// Claude Code answers its `initialize` control request with the models it offers (aliases first): no model call, no usage.
Result<std::vector<ModelInfo>> list_claude(const ProviderConfig& cfg) {
    auto po = cli_process_options(cfg);
    if (!po) return po.error();
    for (const char* a : {"-p", "--input-format", "stream-json", "--output-format", "stream-json", "--verbose"}) {
        po->argv.push_back(a);
    }
    po->stdinText = R"({"type":"control_request","request_id":"fa-models","request":{"subtype":"initialize"}})";
    po->timeoutSeconds = 60;
    CancelFlag gotReply{false};  // the CLI would wait for more input: stop it as soon as it has answered
    po->cancel = &gotReply;
    Json reply;
    po->onStdoutLine = [&](std::string_view line) {  // system and hook events come first
        Json j = reply.is_null() ? parse(line) : Json();
        if (str(j, "type") == "control_response") {
            reply = std::move(j);
            gotReply = true;
        }
    };
    auto pr = run_process(*po);
    if (!pr) return make_error(pr.error().message, pr.error().hint.empty() ? cli_install_hint(cfg) : pr.error().hint);
    const std::string update =
        "Update Claude Code (npm i -g @anthropic-ai/claude-code): older versions cannot list models. "
        "Or type the model name.";
    if (reply.is_null()) {
        if (looks_like_auth_failure(pr->stdoutText) || looks_like_auth_failure(pr->stderrText)) {
            return make_error("Provider '" + cfg.name + "' is not logged in or its credentials were rejected",
                              "Run `claude` once in a terminal and log in (or `claude setup-token`), then ask again. " +
                                  cli_install_hint(cfg));
        }
        return make_error("Provider '" + cfg.name + "' did not list its models: " +
                              (pr->timedOut ? std::string("no answer in 60 s")
                                            : "the CLI exited (code " + std::to_string(pr->exitCode) +
                                                  ") without answering. " + pr->stderrText.substr(0, 300)),
                          update);
    }
    const Json* outer = child(reply, "response");
    if (outer && str(*outer, "subtype") == "error") {
        return make_error("Provider '" + cfg.name + "' could not list its models: " + str(*outer, "error"), update);
    }
    const Json* inner = outer ? child(*outer, "response") : nullptr;
    const Json* list = inner ? child(*inner, "models") : nullptr;
    if (!list || !list->is_array()) {
        return make_error("Provider '" + cfg.name + "' answered without a list of models", update);
    }
    std::vector<ModelInfo> models;
    for (const Json& m : *list) {
        const std::string id = str(m, "value"), resolved = str(m, "resolvedModel");
        if (!id.empty())
            models.push_back({id, str(m, "displayName"), str(m, "description"), resolved == id ? "" : resolved});
    }
    return models;
}

}  // namespace

Result<std::vector<ModelInfo>> list_models(const ProviderConfig& cfg, ProviderRuntime rt) {
    switch (cfg.kind) {
        case ProviderKind::ClaudeCode: return list_claude(cfg);
        case ProviderKind::Anthropic: return list_anthropic(cfg, rt);
        case ProviderKind::OpenAICompatible: return list_openai(cfg, rt);
        case ProviderKind::ElevenLabs:
        case ProviderKind::Meshy:
        case ProviderKind::Fake:
        case ProviderKind::AssetCommand:
            return make_error(
                "Provider '" + cfg.name + "' (" + provider_kind_name(cfg.kind) +
                    ") generates assets, it has no chat models",
                "Use it under \"assets\" in ai.json (docs/AI_PROVIDERS.md, Asset providers); its model is "
                "assets.<kind>.model.");
        default:
            return make_error("Provider '" + cfg.name + "' (" + provider_kind_name(cfg.kind) +
                                  ") does not list its models",
                              "Type the model name; the CLI's own documentation lists the ones it accepts.");
    }
}

std::vector<ModelInfo> fallback_models(ProviderKind kind) {
    if (kind != ProviderKind::ClaudeCode) return {};
    return {{"default", "Default", "The CLI's own default model", ""},
            {"opus", "Opus", "The latest Opus", ""},
            {"sonnet", "Sonnet", "The latest Sonnet", ""},
            {"haiku", "Haiku", "The latest Haiku", ""}};
}

namespace {
bool uses_families(ProviderKind kind) { return kind == ProviderKind::Anthropic || kind == ProviderKind::ClaudeCode; }
}  // namespace

std::vector<std::string> model_strength_order(ProviderKind kind) {
    if (uses_families(kind)) return {"haiku", "sonnet", "opus"};
    if (kind == ProviderKind::OpenAICompatible || kind == ProviderKind::Codex)
        return {"gpt-5-nano", "gpt-5-mini", "gpt-5"};
    return {};
}

Result<std::string> stronger_model(ProviderKind kind, std::string_view model) {
    const std::vector<std::string> order = model_strength_order(kind);
    const std::string kindName = provider_kind_name(kind);
    const std::string listed = [&] {
        std::string out;
        for (const auto& m : order) out += (out.empty() ? "" : ", ") + m;
        return out;
    }();
    if (order.empty()) {
        return make_error("The engine knows no order of strength for '" + kindName + "' models, so '" +
                              std::string(model) + "' is not escalated",
                          "Set the stronger model by hand in roles.<role>.model.");
    }
    const std::string id(model);
    std::size_t rank = order.size();
    if (uses_families(kind)) {
        for (std::size_t i = 0; i < order.size(); ++i) {
            if (id.find(order[i]) != std::string::npos) {
                rank = i;
                break;
            }
        }
    } else {
        const auto it = std::find(order.begin(), order.end(), id);
        if (it != order.end()) rank = static_cast<std::size_t>(it - order.begin());
    }
    if (rank == order.size()) {
        return make_error("Model '" + id + "' is not one the engine knows the strength of (" + kindName + ": " +
                              listed + "), so it is not escalated",
                          "Use a known model in roles.<role>.model to get escalation.");
    }
    if (rank + 1 == order.size()) {
        return make_error("Model '" + id + "' is already the strongest known for " + kindName,
                          "There is nothing stronger to escalate to.");
    }
    if (uses_families(kind)) {
        // Only ids the engine can vouch for are rewritten: the bare alias (with an optional [1m] suffix) and the plain
        // claude-<family>-<n>[-<n>] name. A dated id (claude-haiku-4-5-20251001), a proxy or custom name, or a cloud id
        // (anthropic.claude-sonnet-4-5-v1:0) has no known twin in the next family, so it is not guessed.
        std::string base = id;
        std::string suffix;
        if (base.size() > 4 && base.compare(base.size() - 4, 4, "[1m]") == 0) {
            suffix = "[1m]";
            base.resize(base.size() - 4);
        }
        const std::string& family = order[rank];
        bool plain = base == family;
        if (!plain && base.rfind("claude-" + family + "-", 0) == 0) {
            const std::string rest = base.substr(7 + family.size() + 1);  // "4-5", "5-5", "4"
            plain = !rest.empty() && rest.size() <= 5 && rest.front() != '-' && rest.back() != '-' &&
                    std::all_of(rest.begin(), rest.end(), [](char c) { return (c >= '0' && c <= '9') || c == '-'; }) &&
                    rest.find("--") == std::string::npos && std::count(rest.begin(), rest.end(), '-') <= 1;
        }
        if (!plain) {
            return make_error(
                "Model '" + id +
                    "' is not a plain alias or claude-<family>-<version> name, so the engine does not "
                    "know which model is stronger and does not escalate it",
                "Use an alias (haiku, sonnet, opus) or a name like claude-sonnet-5-5, or set the stronger model "
                "by hand in roles.<role>.model.");
        }
        return (base == family ? order[rank + 1] : "claude-" + order[rank + 1] + base.substr(7 + family.size())) +
               suffix;
    }
    return order[rank + 1];
}

}  // namespace fa::ai
