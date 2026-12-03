// Currency kept on the validator (fa/tooling/validator_wallet.h): the catalog's "currency" and the "wallet" section, the journal
// (credit, spend, idempotency, overdraft, restart, a torn line, concurrent spends), the routes and who a balance belongs to (a Steam
// ticket checked through a fake Steam transport, never the body's id).
#include <doctest.h>

#include <atomic>
#include <filesystem>
#include <fstream>
#include <map>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_steam.h"
#include "fa/tooling/validator_wallet.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kPublicHex = "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a";
constexpr const char* kGame = "com.example.wallettest";
constexpr const char* kSteamPlayer = "76561198000000001";
constexpr const char* kSteamOther = "76561198000000002";

crypto::Ed25519PublicKey public_key() {
    auto k = crypto::public_key_from_hex(kPublicHex);
    REQUIRE(k.ok());
    return *k;
}

void write_text(const stdfs::path& p, const std::string& text) {
    std::ofstream out(p, std::ios::binary);
    out << text;
}

ValidatorWalletSettings settings(bool unverified = false, long long max = kWalletMaxAmount) {
    ValidatorWalletSettings s;
    s.enabled = true;
    s.unverifiedPlayers = unverified;
    s.maxBalance = max;
    return s;
}

ValidatorWallet::Credit credit_of(const std::string& player, const std::string& ref, long long gems) {
    ValidatorWallet::Credit c;
    c.player = player;
    c.ref = ref;
    c.amounts["gems"] = gems;
    c.store = "fake";
    c.transactionId = ref;
    c.productId = "gems_100";
    c.atMs = 1'700'000'000'000;
    return c;
}

std::unique_ptr<ValidatorWallet> open_wallet(const stdfs::path& dir, const ValidatorWalletSettings& s,
                                             std::vector<std::string>* warnings = nullptr) {
    auto w = ValidatorWallet::open(fs::path_to_utf8(dir), s, warnings);
    REQUIRE_MESSAGE(w.ok(), (w.ok() ? "" : w.error().to_string()));
    return std::move(*w);
}

// ---- the validator itself ----

struct Rig {
    testing::TempDir tmp;
    std::unique_ptr<ValidatorApp> app;
    int nonces = 0;
    std::int64_t now = 1'700'000'000'000;

    explicit Rig(const std::string& config) {
        write_text(tmp.path / "validator.json", config);
        open();
    }
    void open() {
        app.reset();
        ValidatorOptions o;
        o.dataDir = fs::path_to_utf8(tmp.path / "data");
        o.configPath = fs::path_to_utf8(tmp.path / "validator.json");
        o.gameId = kGame;
        o.env = [](const std::string& n) -> std::string {
            if (n == kPackSigningSeedEnv) return kSeedHex;
            if (n == "STEAM_PUBLISHER_KEY") return "PUBLISHER-KEY";
            return "";
        };
        o.nowMs = [this] { return now; };
        auto r = ValidatorApp::create(o, nullptr);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        app = std::move(*r);
    }
    std::string nonce() { return "wallet-nonce-0000" + std::to_string(1000 + nonces++); }
    Json body(Json fields = Json::object()) {
        Json b = Json::object({{"v", 1}, {"gameId", kGame}, {"nonce", nonce()}});
        for (auto it = fields.begin(); it != fields.end(); ++it) b[it.key()] = it.value();
        return b;
    }
    // Posts and verifies the signed answer; `kind` is the kind the success carries ("error" is checked by the caller).
    ValidatorResult post(const std::string& path, const Json& b, const std::string& kind, int* status = nullptr) {
        const auto r = app->handle("POST", path, b.dump(), "10.0.0.1", 0);
        if (status) *status = r.status;
        return validator_verify_answer(r.body, public_key(), kind, b["nonce"].get<std::string>(), kGame);
    }
    ValidatorResult buy(const std::string& tx, const std::string& player, const std::string& product = "gems_100") {
        Json fields = Json::object({{"store", "fake"},
                                    {"productId", product},
                                    {"transactionId", tx},
                                    {"receipt", "fake-receipt-" + tx},
                                    {"productType", "consumable"}});
        if (!player.empty()) fields["playerId"] = player;
        return post("/v1/purchase", body(fields), "purchase");
    }
    ValidatorResult balance(const Json& who) { return post("/v1/wallet/balance", body(who), "walletBalance"); }
    ValidatorResult spend(const Json& who, const std::string& currency, long long amount, const std::string& key) {
        Json fields = who;
        fields["currency"] = currency;
        fields["amount"] = amount;
        fields["key"] = key;
        return post("/v1/wallet/spend", body(fields), "walletSpend");
    }
};

const char* kFakeConfig =
    R"({"fake":{"enabled":true},"wallet":{"unverifiedPlayers":true},
        "products":{"gems_100":{"type":"consumable","currency":{"gems":100}},
                    "pack":{"type":"consumable","currency":{"gems":50,"coins":1000}},
                    "no_ads":{"type":"nonConsumable"}}})";

Json game_player(const std::string& id) { return Json::object({{"playerId", id}}); }

}  // namespace

TEST_CASE("wallet config: a catalog currency and the wallet section name the pointer and what to write") {
    struct Case {
        std::string products, wallet, expect;
    };
    const std::vector<Case> cases = {
        {R"({"a":{"type":"consumable","currency":{"gems":0}}})", "", "/products/a/currency/gems"},
        {R"({"a":{"type":"consumable","currency":{"gems":1.5}}})", "", "/products/a/currency/gems"},
        {R"({"a":{"type":"consumable","currency":{"bad name":5}}})", "", "/products/a/currency"},
        {R"({"a":{"type":"consumable","currency":{}}})", "", "/products/a/currency"},
        {R"({"a":{"type":"consumable","currency":5}})", "", "/products/a/currency: must be an object"},
        {R"({"a":{"type":"nonConsumable","currency":{"gems":5}}})", "", "/products/a/currency"},
        {R"({"a":{"type":"consumable","currency":{"gems":5000000000}}})", "", "/products/a/currency/gems"},
        {"", R"({"unverifiedPlayer":true})", "unverifiedPlayers"},
        {"", R"({"unverifiedPlayers":"yes"})", "/wallet/unverifiedPlayers"},
        {"", R"({"maxBalance":0})", "/wallet/maxBalance"},
        {"", R"(5)", "/wallet"},
    };
    for (const Case& c : cases) {
        std::string text = R"({"fake":{"enabled":true})";  // the closing brace is added below
        if (!c.products.empty()) text += ",\"products\":" + c.products;
        if (!c.wallet.empty()) text += ",\"wallet\":" + c.wallet;
        text += "}";
        ValidatorCheckers checkers;
        register_fake_checker(checkers);
        ValidatorServerSettings out;
        const auto r = parse_validator_config(text, "validator.json", checkers, &out);
        INFO(text);
        REQUIRE_FALSE(r.ok());
        const std::string all = r.error().message + " | " + r.error().hint;
        CHECK(all.find(c.expect) != std::string::npos);
    }
    ValidatorCheckers checkers;
    register_fake_checker(checkers);
    ValidatorServerSettings good;
    const auto ok = parse_validator_config(kFakeConfig, "validator.json", checkers, &good);
    REQUIRE_MESSAGE(ok.ok(), (ok.ok() ? "" : ok.error().message));
    CHECK(good.wallet.enabled);
    CHECK(good.wallet.unverifiedPlayers);
    REQUIRE(good.catalog.find("pack") != nullptr);
    CHECK(good.catalog.find("pack")->currency.at("coins") == 1000);
    CHECK(good.catalog.find("no_ads")->currency.empty());
}

TEST_CASE("wallet: credit once per ref, spend once per key, never below zero") {
    testing::TempDir tmp;
    auto w = open_wallet(tmp.path, settings());
    auto c = w->credit(credit_of("steam:1", "purchase:fake:t1", 100));
    REQUIRE(c.ok());
    CHECK_FALSE(c->duplicate);
    CHECK(c->balances.at("gems") == 100);
    auto again = w->credit(credit_of("steam:1", "purchase:fake:t1", 100));
    REQUIRE(again.ok());
    CHECK(again->duplicate);
    CHECK(again->balances.at("gems") == 100);
    CHECK(w->entries() == 1);

    auto s = w->spend("steam:1", "gems", 30, "k1", "sword", 5);
    REQUIRE(s.ok());
    CHECK(s->outcome == ValidatorWallet::SpendOutcome::Spent);
    CHECK(s->balanceAfter == 70);
    auto dup = w->spend("steam:1", "gems", 30, "k1", "sword", 6);
    REQUIRE(dup.ok());
    CHECK(dup->outcome == ValidatorWallet::SpendOutcome::Duplicate);
    CHECK(dup->balanceAfter == 70);
    CHECK(w->balances("steam:1")->at("gems") == 70);
    auto conflict = w->spend("steam:1", "gems", 31, "k1", "", 7);
    REQUIRE(conflict.ok());
    CHECK(conflict->outcome == ValidatorWallet::SpendOutcome::KeyConflict);
    CHECK(conflict->spentAmount == 30);
    auto over = w->spend("steam:1", "gems", 71, "k2", "", 8);
    REQUIRE(over.ok());
    CHECK(over->outcome == ValidatorWallet::SpendOutcome::Insufficient);
    CHECK(w->balances("steam:1")->at("gems") == 70);
    // Another player has nothing, and the same key is theirs alone.
    auto other = w->spend("steam:2", "gems", 1, "k1", "", 9);
    REQUIRE(other.ok());
    CHECK(other->outcome == ValidatorWallet::SpendOutcome::Insufficient);
    CHECK(w->balances("steam:2")->empty());
}

TEST_CASE("wallet: maxBalance refuses a credit that would pass it and writes nothing") {
    testing::TempDir tmp;
    auto w = open_wallet(tmp.path, settings(false, 150));
    REQUIRE(w->credit(credit_of("steam:1", "purchase:fake:a", 100)).ok());
    auto full = w->credit(credit_of("steam:1", "purchase:fake:b", 100));
    REQUIRE(full.ok());
    CHECK(full->full);
    CHECK(full->fullCurrency == "gems");
    CHECK(w->balances("steam:1")->at("gems") == 100);
    CHECK(w->entries() == 1);
}

TEST_CASE("wallet: the journal survives a restart, a torn last line is skipped and the next append starts a new line") {
    testing::TempDir tmp;
    {
        auto w = open_wallet(tmp.path, settings());
        REQUIRE(w->credit(credit_of("steam:1", "purchase:fake:a", 100)).ok());
        REQUIRE(w->spend("steam:1", "gems", 40, "k1", "", 1).ok());
    }
    {
        auto w = open_wallet(tmp.path, settings());
        CHECK(w->entries() == 2);
        CHECK(w->balances("steam:1")->at("gems") == 60);
        // A repeated purchase and a repeated spend stay idempotent after the restart.
        CHECK(w->credit(credit_of("steam:1", "purchase:fake:a", 100))->duplicate);
        CHECK(w->spend("steam:1", "gems", 40, "k1", "", 2)->outcome == ValidatorWallet::SpendOutcome::Duplicate);
        CHECK(w->balances("steam:1")->at("gems") == 60);
    }
    const stdfs::path journal = tmp.path / "wallet.jsonl";
    {
        std::ofstream out(journal, std::ios::binary | std::ios::app);
        out << R"({"op":"spend","player":"steam:1","key":"torn","curr)";  // a crash in the middle of a line
    }
    std::vector<std::string> warnings;
    auto w = open_wallet(tmp.path, settings(), &warnings);
    CHECK_FALSE(warnings.empty());
    CHECK(w->balances("steam:1")->at("gems") == 60);
    REQUIRE(w->spend("steam:1", "gems", 10, "k3", "", 3).ok());
    auto reopened = open_wallet(tmp.path, settings());
    CHECK(reopened->balances("steam:1")->at("gems") == 50);
}

#ifndef _WIN32
TEST_CASE("wallet: wallet.jsonl is readable by its owner only, also one that already existed with wider rights") {
    testing::TempDir tmp;
    const stdfs::path journal = tmp.path / "wallet.jsonl";
    const auto others = stdfs::perms::group_all | stdfs::perms::others_all;
    {
        auto w = open_wallet(tmp.path, settings());  // created by the validator
        CHECK((stdfs::status(journal).permissions() & others) == stdfs::perms::none);
    }
    stdfs::permissions(journal, stdfs::perms::group_read | stdfs::perms::others_read, stdfs::perm_options::add);
    REQUIRE((stdfs::status(journal).permissions() & others) != stdfs::perms::none);
    std::vector<std::string> warnings;
    auto w = open_wallet(tmp.path, settings(), &warnings);  // an old file: closed to the others at open, and said
    CHECK((stdfs::status(journal).permissions() & others) == stdfs::perms::none);
    REQUIRE(warnings.size() == 1);
    CHECK(warnings[0].find("owner-only") != std::string::npos);
}
#endif

TEST_CASE("wallet: concurrent spends of one balance never overdraw and one key spends once") {
    testing::TempDir tmp;
    auto w = open_wallet(tmp.path, settings());
    REQUIRE(w->credit(credit_of("steam:1", "purchase:fake:a", 100)).ok());
    std::atomic<int> spent{0}, refused{0};
    std::vector<std::thread> threads;
    for (int t = 0; t < 8; ++t)
        threads.emplace_back([&, t] {
            for (int i = 0; i < 5; ++i) {
                auto r = w->spend("steam:1", "gems", 10, "t" + std::to_string(t) + "-" + std::to_string(i), "", 1);
                if (r.ok() && r->outcome == ValidatorWallet::SpendOutcome::Spent) ++spent;
                if (r.ok() && r->outcome == ValidatorWallet::SpendOutcome::Insufficient) ++refused;
            }
        });
    for (auto& t : threads) t.join();
    CHECK(spent == 10);
    CHECK(refused == 30);
    CHECK(w->balances("steam:1")->empty());

    // The same key from many threads takes the amount once.
    REQUIRE(w->credit(credit_of("steam:1", "purchase:fake:b", 100)).ok());
    std::atomic<int> firsts{0};
    threads.clear();
    for (int t = 0; t < 8; ++t)
        threads.emplace_back([&] {
            auto r = w->spend("steam:1", "gems", 30, "same", "", 1);
            if (r.ok() && r->outcome == ValidatorWallet::SpendOutcome::Spent) ++firsts;
        });
    for (auto& t : threads) t.join();
    CHECK(firsts == 1);
    CHECK(w->balances("steam:1")->at("gems") == 70);
}

TEST_CASE("wallet: two wallets on one folder (two processes) see each other's lines") {
    testing::TempDir tmp;
    auto a = open_wallet(tmp.path, settings());
    auto b = open_wallet(tmp.path, settings());
    REQUIRE(a->credit(credit_of("steam:1", "purchase:fake:a", 100)).ok());
    CHECK(b->balances("steam:1")->at("gems") == 100);
    REQUIRE(b->spend("steam:1", "gems", 100, "k", "", 1).ok());
    auto r = a->spend("steam:1", "gems", 1, "k2", "", 2);
    REQUIRE(r.ok());
    CHECK(r->outcome == ValidatorWallet::SpendOutcome::Insufficient);
}

TEST_CASE("wallet routes: a purchase credits the player once, the balance and the spend are signed") {
    Rig rig(kFakeConfig);
    const auto bought = rig.buy("t1", "alice");
    REQUIRE_MESSAGE(bought.ok, bought.message);
    CHECK(bought.payload["wallet"]["credited"] == true);
    CHECK(bought.payload["wallet"]["balances"]["gems"] == 100);
    CHECK(bought.payload["wallet"]["duplicate"] == false);

    // The same receipt again (the game asks until it finished the purchase): the answer is the same and nothing is credited twice.
    const auto again = rig.buy("t1", "alice");
    REQUIRE_MESSAGE(again.ok, again.message);
    CHECK(again.payload["wallet"]["balances"]["gems"] == 100);

    const auto multi = rig.buy("t2", "alice", "pack");
    REQUIRE_MESSAGE(multi.ok, multi.message);
    CHECK(multi.payload["wallet"]["balances"]["gems"] == 150);
    CHECK(multi.payload["wallet"]["balances"]["coins"] == 1000);

    const auto plain = rig.buy("t3", "alice", "no_ads");  // a product without currency: no wallet object
    // (it is not a consumable, so the purchase kind of the request must match the catalog: only the wallet matters here)
    REQUIRE_MESSAGE(plain.ok, plain.message);
    CHECK_FALSE(plain.payload.contains("wallet"));

    const auto bal = rig.balance(game_player("alice"));
    REQUIRE_MESSAGE(bal.ok, bal.message);
    CHECK(bal.payload["balances"]["gems"] == 150);
    CHECK(bal.payload["verified"] == false);
    CHECK(bal.payload["player"] == "game:alice");
    CHECK(rig.balance(game_player("bob")).payload["balances"].empty());

    const auto s = rig.spend(game_player("alice"), "gems", 40, "shop-1");
    REQUIRE_MESSAGE(s.ok, s.message);
    CHECK(s.payload["balance"] == 110);
    CHECK(s.payload["duplicate"] == false);
    const auto sd = rig.spend(game_player("alice"), "gems", 40, "shop-1");
    REQUIRE_MESSAGE(sd.ok, sd.message);
    CHECK(sd.payload["balance"] == 110);
    CHECK(sd.payload["duplicate"] == true);

    int status = 0;
    auto over =
        rig.post("/v1/wallet/spend",
                 rig.body(Json::object({{"playerId", "alice"}, {"currency", "gems"}, {"amount", 1000}, {"key", "k"}})),
                 "error", &status);
    CHECK(over.code == "insufficient_funds");
    CHECK(status == 409);
    CHECK_FALSE(over.retryable);
    over = rig.post(
        "/v1/wallet/spend",
        rig.body(Json::object({{"playerId", "alice"}, {"currency", "gems"}, {"amount", 41}, {"key", "shop-1"}})),
        "error", &status);
    CHECK(over.code == "idempotency_conflict");
    over = rig.post("/v1/wallet/spend",
                    rig.body(Json::object({{"playerId", "alice"}, {"currency", "gems"}, {"amount", -3}, {"key", "k"}})),
                    "error", &status);
    CHECK(over.code == "bad_request");
    CHECK(status == 400);
    CHECK(over.message.find("/amount") != std::string::npos);
    over = rig.post(
        "/v1/wallet/spend",
        rig.body(Json::object({{"playerId", "alice"}, {"currency", "gems"}, {"amount", 1}, {"key", "bad key!"}})),
        "error", &status);
    CHECK(over.code == "bad_request");
    CHECK(over.message.find("/key") != std::string::npos);
}

TEST_CASE("wallet routes: a currency spent down to nothing is not listed, by the spend or by the balance") {
    Rig rig(kFakeConfig);
    REQUIRE(rig.buy("t1", "alice").ok);
    const auto all = rig.spend(game_player("alice"), "gems", 100, "all");
    REQUIRE_MESSAGE(all.ok, all.message);
    CHECK(all.payload["balance"] == 0);
    REQUIRE(all.payload.contains("balances"));
    CHECK_FALSE(all.payload["balances"].contains("gems"));
    const auto bal = rig.balance(game_player("alice"));
    REQUIRE_MESSAGE(bal.ok, bal.message);
    CHECK_FALSE(bal.payload["balances"].contains("gems"));
}

TEST_CASE("wallet: asking about players the journal does not know writes and keeps nothing") {
    testing::TempDir tmp;
    auto w = open_wallet(tmp.path, settings());
    for (int i = 0; i < 50; ++i) {
        const std::string who = "steam:" + std::to_string(1000 + i);
        CHECK(w->balances(who)->empty());
        auto s = w->spend(who, "gems", 1, "k", "", i);
        REQUIRE(s.ok());
        CHECK(s->outcome == ValidatorWallet::SpendOutcome::Insufficient);
    }
    CHECK(w->entries() == 0);
}

TEST_CASE("wallet routes: the balance survives a restart of the validator") {
    Rig rig(kFakeConfig);
    REQUIRE(rig.buy("t1", "alice").ok);
    REQUIRE(rig.spend(game_player("alice"), "gems", 25, "k1").ok);
    rig.open();
    const auto bal = rig.balance(game_player("alice"));
    REQUIRE_MESSAGE(bal.ok, bal.message);
    CHECK(bal.payload["balances"]["gems"] == 75);
    CHECK(rig.buy("t1", "alice").payload["wallet"]["balances"]["gems"] == 75);  // the purchase is not credited again
    CHECK(rig.spend(game_player("alice"), "gems", 25, "k1").payload["duplicate"] == true);
}

TEST_CASE("wallet routes: a store that cannot prove the player and a product with currency do not start") {
    // W1: the player would pay and get nothing, so the configuration is refused at startup, with the way out.
    testing::TempDir tmp;
    write_text(tmp.path / "validator.json",
               R"({"fake":{"enabled":true},"products":{"gems_100":{"type":"consumable","currency":{"gems":100}},
                                                         "no_ads":{"type":"nonConsumable"}}})");
    ValidatorOptions o;
    o.dataDir = fs::path_to_utf8(tmp.path / "data");
    o.configPath = fs::path_to_utf8(tmp.path / "validator.json");
    o.gameId = kGame;
    o.env = [](const std::string& n) -> std::string { return n == kPackSigningSeedEnv ? kSeedHex : ""; };
    auto r = ValidatorApp::create(o, nullptr);
    REQUIRE_FALSE(r.ok());
    const std::string text = r.error().to_string();
    CHECK(text.find("gems_100") != std::string::npos);
    CHECK(text.find("no_ads") == std::string::npos);
    CHECK(text.find("fake") != std::string::npos);
    CHECK(text.find("unverifiedPlayers") != std::string::npos);
    CHECK(text.find("currency") != std::string::npos);

    // The same products without that store start, and so does the store with unverifiedPlayers set.
    write_text(tmp.path / "validator.json",
               R"({"fake":{"enabled":true},"wallet":{"unverifiedPlayers":true},
                   "products":{"gems_100":{"type":"consumable","currency":{"gems":100}}}})");
    CHECK(ValidatorApp::create(o, nullptr).ok());
}

namespace {
// A checker of a store that is on and says nothing about who the player is (Google, Apple), or of Steam (which does).
class NamedChecker final : public StoreChecker {
public:
    NamedChecker(std::string name, bool on) : name_(std::move(name)), on_(on) {}
    std::string store() const override { return name_; }
    Result<void> configure(const Json&, const std::string&) override { return {}; }
    bool enabled() const override { return on_; }
    std::string describe() const override { return name_; }
    CheckOutcome check(const CheckContext&) const override { return CheckOutcome::refused("test", "test", "test"); }

private:
    std::string name_;
    bool on_;
};
}  // namespace

TEST_CASE("wallet setup check: Steam alone starts, Google (with or without Steam) does not unless unverifiedPlayers") {
    ValidatorServerSettings settings;
    settings.catalog.present = true;
    ValidatorProduct gems;
    gems.currency["gems"] = 100;
    settings.catalog.products["gems_100"] = gems;
    ValidatorProduct noAds;
    noAds.type = PurchaseKind::NonConsumable;
    settings.catalog.products["no_ads"] = noAds;

    ValidatorCheckers steamOnly;
    steamOnly.install(std::make_unique<NamedChecker>("steam", true));
    CHECK(check_wallet_credit_setup(settings, steamOnly).ok());

    ValidatorCheckers both;
    both.install(std::make_unique<NamedChecker>("steam", true));
    both.install(std::make_unique<NamedChecker>("google", true));
    auto refused = check_wallet_credit_setup(settings, both);
    REQUIRE_FALSE(refused.ok());
    const std::string text = refused.error().to_string();
    CHECK(text.find("gems_100") != std::string::npos);
    CHECK(text.find("no_ads") == std::string::npos);
    CHECK(text.find("google") != std::string::npos);
    CHECK(text.find("unverifiedPlayers") != std::string::npos);

    // A store that is off proves nothing is sold through it; so does a catalog without a crediting consumable.
    ValidatorCheckers googleOff;
    googleOff.install(std::make_unique<NamedChecker>("steam", true));
    googleOff.install(std::make_unique<NamedChecker>("google", false));
    CHECK(check_wallet_credit_setup(settings, googleOff).ok());
    ValidatorServerSettings plain;
    plain.catalog.present = true;
    plain.catalog.products["no_ads"] = noAds;
    CHECK(check_wallet_credit_setup(plain, both).ok());

    settings.wallet.unverifiedPlayers = true;
    CHECK(check_wallet_credit_setup(settings, both).ok());
}

TEST_CASE("wallet routes: a purchase that must credit but has no player is refused before the grant is written") {
    Rig rig(kFakeConfig);  // unverifiedPlayers true: the game's playerId names the wallet
    int status = 0;
    Json fields = Json::object({{"store", "fake"},
                                {"productId", "gems_100"},
                                {"transactionId", "t1"},
                                {"receipt", "fake-receipt-t1"},
                                {"productType", "consumable"}});
    auto refused = rig.post("/v1/purchase", rig.body(fields), "error", &status);
    CHECK(refused.code == "player_not_verified");
    CHECK(status == 403);
    CHECK(refused.retryable);
    CHECK(refused.hint.find("playerId") != std::string::npos);
    // Nothing was granted: the same receipt with a player is a first purchase, credited.
    const auto bought = rig.buy("t1", "alice");
    REQUIRE_MESSAGE(bought.ok, bought.message);
    CHECK(bought.payload["wallet"]["credited"] == true);
    CHECK(bought.payload["wallet"]["duplicate"] == false);
    CHECK(bought.payload["wallet"]["balances"]["gems"] == 100);
    CHECK(rig.balance(game_player("alice")).payload["balances"]["gems"] == 100);
    // A product without currency needs no player.
    fields["productId"] = "no_ads";
    fields["productType"] = "nonConsumable";
    fields["transactionId"] = "t2";
    fields["receipt"] = "fake-receipt-t2";
    const auto plain = rig.post("/v1/purchase", rig.body(fields), "purchase");
    CHECK_MESSAGE(plain.ok, plain.message);
}

TEST_CASE("wallet routes: wallet_full after the grant is retryable and says how to make room") {
    Rig rig(R"({"fake":{"enabled":true},"wallet":{"unverifiedPlayers":true,"maxBalance":150},
                "products":{"gems_100":{"type":"consumable","currency":{"gems":100}}}})");
    REQUIRE(rig.buy("t1", "alice").ok);
    int status = 0;
    Json fields = Json::object({{"store", "fake"},
                                {"productId", "gems_100"},
                                {"transactionId", "t2"},
                                {"receipt", "fake-receipt-t2"},
                                {"productType", "consumable"},
                                {"playerId", "alice"}});
    const auto full = rig.post("/v1/purchase", rig.body(fields), "error", &status);
    CHECK(full.code == "wallet_full");
    CHECK(status == 409);
    CHECK(full.retryable);
    CHECK(full.hint.find("spend") != std::string::npos);
    // The player spends, the game asks again with the same receipt: credited, once.
    REQUIRE(rig.spend(game_player("alice"), "gems", 60, "room").ok);
    const auto again = rig.buy("t2", "alice");
    REQUIRE_MESSAGE(again.ok, again.message);
    CHECK(again.payload["wallet"]["credited"] == true);
    CHECK(again.payload["wallet"]["balances"]["gems"] == 140);
}

TEST_CASE("wallet routes: a validator without wallet settings refuses and says how to add it") {
    Rig rig(R"({"fake":{"enabled":true}})");
    int status = 0;
    const auto r = rig.post("/v1/wallet/balance", rig.body(game_player("alice")), "error", &status);
    CHECK(r.code == "wallet_not_configured");
    CHECK(status == 403);
    CHECK(r.hint.find("currency") != std::string::npos);
}

namespace {

// A fake Steam: AuthenticateUserTicket answers the SteamID64 of the ticket it knows.
struct SteamWorld {
    std::map<std::string, std::string> tickets;  // ticket -> steamid
    std::atomic<int> asked{0};
    SteamWorld() {
        tickets["aa11"] = kSteamPlayer;
        tickets["bb22"] = kSteamOther;
        SteamHooks hooks;
        hooks.baseUrl = "http://steam.invalid";
        hooks.transport = [this](const HttpRequest& r) {
            ++asked;
            HttpResponse out;
            out.ok = true;
            out.status = 200;
            const auto at = r.url.find("ticket=");
            std::string ticket;
            if (at != std::string::npos) {
                ticket = r.url.substr(at + 7);
                ticket = ticket.substr(0, ticket.find('&'));
            }
            const auto t = tickets.find(ticket);
            if (r.url.find("AuthenticateUserTicket") == std::string::npos || t == tickets.end()) {
                out.body = R"({"response":{"error":{"errorcode":3,"errordesc":"Invalid ticket"}}})";
                return out;
            }
            out.body =
                Json::object({{"response", Json::object({{"params", Json::object({{"result", "OK"},
                                                                                  {"steamid", t->second},
                                                                                  {"ownersteamid", t->second},
                                                                                  {"vacbanned", false},
                                                                                  {"publisherbanned", false}})}})}})
                    .dump();
            return out;
        };
        set_steam_hooks(std::move(hooks));
    }
    ~SteamWorld() { set_steam_hooks({}); }
    SteamWorld(const SteamWorld&) = delete;
    SteamWorld& operator=(const SteamWorld&) = delete;
};

const char* kSteamConfig =
    R"({"steam":{"appId":"480","publisherKeyEnv":"STEAM_PUBLISHER_KEY"},"wallet":{},
        "products":{"gems_100":{"type":"consumable","currency":{"gems":100},"steam":{"itemId":"1001","amount":99,"description":"100 gems"}}}})";

}  // namespace

TEST_CASE("wallet identity: a Steam ticket names the player, the body's playerId never does") {
    SteamWorld world;
    Rig rig(kSteamConfig);
    // Seed player A's balance through a second wallet on the same folder (a Steam purchase credit writes the same line).
    REQUIRE(rig.app);
    {
        auto seed = open_wallet(rig.tmp.path / "data", settings());
        REQUIRE(seed->credit(credit_of(std::string("steam:") + kSteamPlayer, "purchase:steam:seed", 100)).ok());
        const auto a = rig.balance(Json::object({{"ticket", "aa11"}}));
        REQUIRE_MESSAGE(a.ok, a.message);
        CHECK(a.payload["player"] == std::string("steam:") + kSteamPlayer);
        CHECK(a.payload["verified"] == true);
        CHECK(a.payload["balances"]["gems"] == 100);
    }
    // A body that claims another id with A's ticket gets A's balance: the id of the body is ignored.
    const auto claim = rig.balance(Json::object({{"ticket", "aa11"}, {"playerId", kSteamOther}}));
    REQUIRE_MESSAGE(claim.ok, claim.message);
    CHECK(claim.payload["player"] == std::string("steam:") + kSteamPlayer);
    CHECK(claim.payload["balances"]["gems"] == 100);
    // The other player's ticket is another balance: empty, and it cannot spend A's gems, whatever id the body claims.
    const auto b = rig.balance(Json::object({{"ticket", "bb22"}, {"playerId", kSteamPlayer}}));
    REQUIRE(b.ok);
    CHECK(b.payload["player"] == std::string("steam:") + kSteamOther);
    CHECK(b.payload["balances"].empty());
    CHECK(rig.spend(Json::object({{"ticket", "bb22"}, {"playerId", kSteamPlayer}}), "gems", 1, "steal").code ==
          "insufficient_funds");
    // Steam refuses the ticket: nothing is read or spent.
    int status = 0;
    auto bad = rig.post("/v1/wallet/balance", rig.body(Json::object({{"ticket", "dead"}})), "error", &status);
    CHECK(bad.code == "invalid_ticket");
    bad = rig.post("/v1/wallet/spend",
                   rig.body(Json::object({{"ticket", "dead"}, {"currency", "gems"}, {"amount", 1}, {"key", "k"}})),
                   "error", &status);
    CHECK(bad.code == "invalid_ticket");
    // No ticket and no unverifiedPlayers: refused, even with a playerId that looks like a Steam id.
    bad = rig.post("/v1/wallet/balance", rig.body(game_player(kSteamPlayer)), "error", &status);
    CHECK(bad.code == "player_not_verified");
    CHECK(status == 403);
    // A spend with A's ticket takes from A only, and A still has what B could not take.
    const auto spent = rig.spend(Json::object({{"ticket", "aa11"}}), "gems", 30, "k");
    REQUIRE_MESSAGE(spent.ok, spent.message);
    CHECK(spent.payload["balance"] == 70);
    CHECK(rig.balance(Json::object({{"ticket", "bb22"}})).payload["balances"].empty());
}

TEST_CASE("wallet identity: a purchase credit goes to the SteamID64 the order proved") {
    // The checker's own flow (InitTxn, QueryTxn, FinalizeTxn) is tested in validator_steam_test.cpp; here the credit of a grant
    // that carries the Steam player and the credit of one that does not.
    CHECK(wallet_player_for_purchase(settings(), "steam", kSteamPlayer) == std::string("steam:") + kSteamPlayer);
    CHECK(wallet_player_for_purchase(settings(), "steam", "alice").empty());
    CHECK(wallet_player_for_purchase(settings(), "steam", "").empty());
    CHECK(wallet_player_for_purchase(settings(), "fake", "alice").empty());
    CHECK(wallet_player_for_purchase(settings(true), "fake", "alice") == "game:alice");
    CHECK(wallet_player_for_purchase(settings(true), "fake", "").empty());
}
