// The inside of a replication session (fa/runtime/replication.h): what net_session.cpp, net_server.cpp and
// net_client.cpp share. The messages and their limits are described in docs/design/NETWORK_REPLICATION.md.
#pragma once

#include <algorithm>
#include <cmath>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <unordered_map>

#include "engine_impl.h"
#include "fa/core/log.h"
#include "fa/platform/net/hub.h"
#include "fa/runtime/internal/net_hooks.h"
#include "fa/runtime/replication.h"
#include "net_history.h"
#include "net_hits.h"
#include "net_input.h"
#include "fa/scene/net_codec.h"
#include "fa/scene/serialize.h"

namespace fa::net {

// The first byte of a message. Below 16 a client sends it, from 16 on the server.
enum class Msg : std::uint8_t {
    Hello = 1,
    Ready = 2,
    Ack = 3,
    View = 4,
    Call = 5,
    Input = 6,  // the last frames of what the client's player does (net_input.h)
    Welcome = 16,
    Reject = 17,
    World = 18,  // structure, reliable: layouts, spawns, updates, despawns
    State = 19,  // values, unreliable
    Joined = 20,
    ServerCall = 21,
    InputAck = 22,   // which input the server is at, and the state of what the client predicts
    SpawnKeys = 23,  // which of the entities about to be spawned the client has already made (net_predict.h)
};
enum class Op : std::uint8_t { Layout = 1, Spawn = 2, Update = 3, Despawn = 4, Detach = 5, Gone = 6 };
enum class SpawnKind : std::uint8_t { Roster = 0, ById = 1, Prefab = 2, Full = 3, Part = 4 };

inline constexpr std::uint32_t kNetMagic = 0x46414E52;  // "FANR"
inline constexpr std::uint32_t kNetProtocol = 1;
inline constexpr std::size_t kStatePacketBytes = 1100;         // fits a datagram: a lost fragment loses no more
inline constexpr std::size_t kMaxClientMessage = 128u * 1024;  // anything longer from a client is hostile
inline constexpr std::size_t kWorldMessageBytes = 32u * 1024;  // a structural message is closed beyond this
// Entities of streamed cells the server remembers as destroyed, so that a client that loads their cell drops them too.
inline constexpr std::size_t kMaxGoneCells = 4096;
// Calls a second of one peer, all names together: a call is looked up in the scripts before its own limit is known.
inline constexpr double kMaxCallsPerSecond = 2000;
inline constexpr std::size_t kMaxSpawnJson = 64u * 1024;         // a spawned entity tree as JSON text
inline constexpr std::size_t kMaxHeldBytes = 16u * 1024 * 1024;  // received values: past it, only the newest are kept
inline constexpr std::size_t kMaxNewestBytes = 256u * 1024 * 1024;  // past it the client leaves
inline constexpr std::size_t kMaxLayouts = 4096;
inline constexpr std::size_t kMaxRemotes = 65536;
inline constexpr std::size_t kMaxInflight = 1024;
inline constexpr int kMaxViolations = 8;
inline constexpr std::size_t kMaxAckEntities = 64;  // predicted entities of one peer
inline constexpr std::size_t kMaxPrefabText = 256;
inline constexpr std::uint8_t kWorldChannel = 0;
inline constexpr std::uint8_t kStateChannel = 1;

// Calls.

struct CallEntry {
    CallSpec spec;
    CallHandler handler;
    bool replayed = false;  // a script's: a correction took back what it changed, so it runs again
};
struct Bucket {
    double tokens = 0;
    std::uint64_t tick = 0;
    bool used = false;
};

// Server.

struct EncodedValue {
    std::vector<std::uint8_t> bytes;
    std::size_t bits = 0;
    std::uint32_t version = 0;
    std::uint64_t sentBits = 0;  // to every client together (net.info)
};

struct ServerEntity {
    std::uint32_t netId = 0;
    Entity e = kNullEntity;
    std::uint32_t root = 0;  // the net id of the spawned tree it is a part of; 0 = it stands alone
    std::uint32_t part = 0;  // its place in that tree, root first, depth first
    SpawnKind kind = SpawnKind::Roster;
    std::string sceneId;  // ById
    std::string cell;     // of a streamed cell's entity: the id of the cell's root
    // The Networked settings, read again before each send.
    bool hasNetworked = false;
    bool predict = false;
    Json fieldNames;
    Json precision;
    float rate = 20.0f;
    float priority = 1.0f;
    float distance = 0.0f;
    NetRelevance relevance = NetRelevance::Distance;
    std::int32_t owner = 0;
    std::int32_t team = 0;
    bool interpolate = true;
    bool active = true;
    NetRef parent;
    DVec3 position;
    std::vector<NetField> fields;
    std::uint32_t layout = 0;
    std::vector<EncodedValue> values;
    std::uint64_t encodedTick = ~0ull;
    // The spawn of a tree (prefab and differences, or its JSON), made at most once per tick.
    std::string spawnPrefab;
    std::string spawnJson;
    std::uint64_t spawnTick = ~0ull;
    // A tree too large to spawn is not serialized again while nothing of it was edited (until a retry much later).
    std::uint64_t tooLargeRevision = 0;
    std::uint64_t tooLargeTick = 0;
};

struct PeerEntity {
    bool known = false;     // the client was told something about it
    bool relevant = false;  // the client has it, live
    std::uint32_t layout = 0;
    std::int32_t owner = 0;
    bool active = true;
    bool interpolate = true;
    NetRef parent;
    std::vector<std::uint32_t> sentVersion;  // per field; differing from the entity's = to be sent
    std::vector<std::uint32_t> sentSeq;      // the state packet that carried it last; 0 = it went reliably
    std::uint64_t lastSent = 0;
    std::vector<Entity> tree;  // of a spawn: what its JSON held, in the order parts are numbered
};

struct SentRecord {
    std::uint32_t netId = 0;
    std::uint64_t fields = 0;  // bit per field
};
struct Inflight {
    std::uint32_t seq = 0;
    std::uint64_t tick = 0;
    std::vector<SentRecord> records;
};

// A call of the server's on its way to one client: it waits for the client to have the entity it is about.
struct PendingCall {
    Entity e = kNullEntity;
    std::uint32_t netId = 0;  // of `e`, 0 while it is not tracked
    bool replicated = false;  // `e` has Networked: the client has to be told of it first
    NetRef about;             // what to say when `e` is not replicated
    std::string name;
    std::string args;
    bool reliable = true;
    std::uint64_t tick = 0;
};

// An entity a predicted behaviour made: which step of its client, and the how-manieth of that step (net_predict.h).
struct SpawnKey {
    std::uint64_t seq = 0;
    std::uint32_t ordinal = 0;
    std::uint32_t spawner = 0;  // the net id of the entity whose behaviour made it
    std::string what;           // '+' when it is predicted ('-' when not) and the prefab it came from
    Entity e = kNullEntity;
};

struct Peer {
    std::shared_ptr<PeerInput> input;            // once it has sent any
    std::vector<SpawnKey> spawnKeys;             // made by its predicted behaviours, not told yet
    std::vector<std::uint32_t> predictedSpawns;  // net ids of those told that are predicted
    std::uint64_t spawnSeq = 0;
    std::map<std::string, std::uint32_t> spawnOrdinals;  // of this step, by SpawnKey::what
    std::uint32_t id = 0;
    std::size_t link = 0;
    PeerId remote = 0;
    bool hello = false;
    bool ready = false;    // it has loaded the scene
    bool joined = false;   // and has the whole world
    bool closing = false;  // refused: dropped after a while
    bool stuck = false;    // a reliable message could not be queued for it: dropped at once
    std::uint64_t since = 0;
    std::uint32_t generation = 0;  // of the Welcome it has to answer
    std::int32_t team = 0;
    bool hasView = false;
    DVec3 view;
    std::uint32_t nextSeq = 1;
    std::unordered_map<std::uint32_t, PeerEntity> entities;
    std::set<std::uint32_t> layouts;  // told to it
    std::set<std::uint32_t> gone;     // roster net ids it was told are destroyed
    bool toldGone = false;            // and it has the list of the streamed cells' destroyed entities
    std::deque<Inflight> inflight;
    std::deque<std::pair<std::uint32_t, std::uint64_t>> givenUp;  // sequence and tick of late packets: a late ack still
                                                                  // measures the round trip
    std::deque<PendingCall> calls;
    double rtt = 30;  // ticks
    double rttVar = 8;
    RttFloor rttFloor;
    std::uint64_t inputTick = 0;  // Msg::Input of this tick: a few are enough, each repeats what is not heard
    int inputs = 0;
    std::uint64_t lastStateTick = 0;
    std::map<std::string, Bucket, std::less<>> buckets;
    Bucket allCalls;  // every call it sends, whatever its name
    int violations = 0;
    std::uint64_t refusedCalls = 0;
    std::uint64_t stateBytes = 0;
    std::uint64_t worldBytes = 0;
    std::uint64_t resentFields = 0;
};

struct ServerState {
    ServerOptions options;
    ServerOptions hosted;                            // as `options` were first given
    std::map<std::uint32_t, ServerEntity> entities;  // by net id: a tree's root comes before its parts
    std::unordered_map<std::uint64_t, std::uint32_t> byEntity;
    std::vector<std::vector<std::uint8_t>> layouts;  // layout id - 1 -> its encoding
    std::map<std::uint32_t, Peer> peers;
    std::uint32_t nextPeer = 1;
    std::uint32_t nextNetId = 1;
    std::uint32_t generation = 1;
    PrefabBaseCache prefabs;
    std::size_t predicted = 0;  // entities with Networked.predict, as of the latest send
    bool warnedActions = false;
    HitHistory hits;                        // where the colliders of Networked.rewindHits were (net_hits.h)
    std::vector<PastPose> past;             // scratch of Replication::past_begin
    std::unordered_set<std::string> apart;  // the ids of the entities spawned on their own, as of `apartTick`
    std::uint64_t apartTick = ~0ull;
    std::set<std::string> warned;
    // Streamed cells: their entities keep the net id across an unload, and those gameplay destroyed are remembered.
    std::map<std::string, std::uint32_t> cellIds;
    std::set<std::string> goneCells;
    bool warnedGoneCells = false;
    std::vector<std::pair<std::string, bool>> cellNews;  // changes of goneCells not told yet: (id, destroyed)
};

// Client.

// A value received, shared by the samples that hold it; it is counted while any does.
struct HeldValue {
    mutable std::uint32_t seen = 0;  // the last count of the live ones that met it
    HeldValue(NetValue v, std::size_t size, std::shared_ptr<std::size_t> held)
        : value(std::move(v)), bytes(size), total(std::move(held)) {
        *total += bytes;
    }
    ~HeldValue() { *total -= bytes; }
    HeldValue(const HeldValue&) = delete;
    HeldValue& operator=(const HeldValue&) = delete;

    NetValue value;
    std::size_t bytes;
    std::shared_ptr<std::size_t> total;
};

struct Sample {
    double tick = 0;
    std::vector<std::shared_ptr<const HeldValue>> values;  // null: not heard of
};

struct Remote {
    std::uint32_t netId = 0;
    Entity e = kNullEntity;
    SpawnKind kind = SpawnKind::Roster;
    bool bound = false;  // the entity was looked up (a roster or spawned entity destroyed later stays gone)
    std::string sceneId;
    std::uint32_t root = 0;
    std::uint32_t part = 0;
    std::uint32_t layout = 0;
    std::vector<NetField> fields;
    std::vector<std::uint32_t> seq;  // per field: the newest message applied
    std::deque<Sample> samples;
    std::int32_t owner = 0;
    bool interpolate = true;
    bool active = true;
    bool relevant = true;
    bool predicted = false;          // simulated here: the server's values only correct it
    bool adopted = false;            // made here by a predicted behaviour before the server's arrived
    Entity scriptsOf = kNullEntity;  // the entity `scriptValues` is about
    struct ScriptValue {
        Json sent;  // the server's value
        Json here;  // what the script's field read after it was written
    };
    std::map<std::string, ScriptValue> scriptValues;  // each replicated script field as this client last wrote it
    bool stateDirty = false;                          // active, owner and netId have to be written
    NetRef parent;
    bool parentDirty = false;
    bool orphaned = false;  // moved out from under a parent that left; keeps its place until the parent is told
    NetRef home;            // the parent it was moved out from under, and its place under it
    Transform homeLocal;
    bool hidden = false;       // switched off here for being out of interest
    std::vector<Entity> tree;  // of a spawn: the entities made, in the order parts are numbered
    std::uint64_t bits = 0;    // received (net.info)
};

struct ClientState {
    // Input and prediction (net_predict.h). `input` is shared: what a correction takes back does not include it.
    std::shared_ptr<ClientInput> input;
    double viewAt = 0;                  // the server time the others are drawn at, in ticks; 0 = unknown
    bool owns = false;                  // some entity is this peer's
    bool predicting = false;            // and some entity is predicted here
    bool wanted = false;                // something of this peer's has Networked.predict
    bool unpredictable = false;         // this game cannot be taken back (ClientPrediction::blocked): nothing is
    std::vector<SpawnKey> provisional;  // made here ahead of the server
    std::map<std::uint32_t, SpawnKey> spawnKeys;  // by net id: what the server is about to spawn that may be one
    std::uint64_t spawnSeq = 0;
    std::map<std::string, std::uint32_t> spawnOrdinals;  // of this step, by SpawnKey::what
    bool helloSent = false;
    bool welcomed = false;
    bool awaitingScene = false;
    bool ready = false;
    bool joined = false;
    PeerId server = 0;
    std::uint32_t localPeer = 0;
    std::uint32_t generation = 0;
    std::uint64_t rosterHash = 0;
    std::string scene;
    std::string rejected;  // why the server said no
    std::map<std::uint32_t, std::vector<NetField>> layouts;
    std::map<std::uint32_t, Remote> remotes;
    std::uint64_t localTick = 0;
    bool haveOffset = false;
    double offset = 0;  // server tick - local tick
    double jitter = 0;
    double gap = 2;
    std::uint64_t lastPacketTick = 0;
    std::uint32_t ackLatest = 0;
    std::uint64_t ackMask = 0;
    bool ackDue = false;
    bool hasView = false;
    bool viewDue = false;
    DVec3 view;
    std::uint64_t stateBytes = 0;
    std::uint64_t worldBytes = 0;
    bool looseScene = false;  // the server's world did not come from the file it names
    // Entities of streamed cells the server destroyed, by id: whether the one of this client's cell was switched off.
    std::map<std::string, bool> goneIds;
    std::set<std::string> warnedWrites;  // "script#field" of the replicated fields a script here wrote
    // Estimated memory of the values waiting in the samples of every entity (kMaxHeldBytes, kMaxNewestBytes).
    std::shared_ptr<std::size_t> heldBytes = std::make_shared<std::size_t>(0);
    // Of those, what only the history's mirrors of this state still hold: history memory, not the buffers'.
    std::size_t mirrorBytes = 0;
    std::size_t held_here() const { return *heldBytes - std::min(*heldBytes, mirrorBytes); }
};

struct Link {
    std::string name;  // in the engine's NetHub
    Transport* transport = nullptr;
};

// net_script.cpp: the session's side of the scripts' `net`.
void attach_scripts(Replication::State& s);
bool script_call(Replication::State& s, std::string_view name, Entity e, CallEntry& out);
CallEntry script_sink(Replication::State& s);  // a call from the server nothing here declares yet: the scripts hear it
void flush_scripts(Replication::State& s);

// net.host and net.join, for the commands and the scripts: the same options and errors. They throw CommandError.
Json host_session(Engine& engine, const Json& args);
Json join_session(Engine& engine, const Json& args);

struct Replication::State {
    Engine& engine;
    Engine::Impl& game;
    SessionRole role = SessionRole::Off;
    std::vector<Link> links;
    std::function<std::uint64_t()> clock;
    std::deque<NetListener> listeners;  // a deque: a listener may add one while it runs
    std::map<std::string, CallEntry, std::less<>> calls;
    std::unique_ptr<CallEntry> fallback;
    std::uint64_t tick = 0;  // fixed steps the session has seen
    bool processing = false;
    bool leaving = false;
    std::string leaveReason;
    std::string lastDisconnect;  // why the last session ended on its own (net.info while off)
    // What the scripts hear at the end of this phase (net_script.cpp): events and calls in order, then which fields of
    // which entity the server changed.
    Json scriptEvents = Json::array();
    std::map<std::uint64_t, std::vector<std::string>> scriptChanged;
    std::unique_ptr<ServerState> server;
    std::unique_ptr<ClientState> client;
    std::unique_ptr<class ClientPrediction> prediction;  // of a client session
    std::unique_ptr<Input> noInput;                      // what an entity of another player reads
    Input& no_input(const Input& local);                 // that, made when first asked for
    bool saidAwait = false;                              // input after an await was warned about
    std::function<void()> afterReplay;                   // a join or a host asked for in a step played again
    bool leaving_replay() const;                         // net.leave was asked for in one: the session still stands

    std::uint64_t now() const { return clock ? clock() : clock_us(); }
    int tick_rate() const { return std::max(1, static_cast<int>(std::lround(1.0 / game.fixedDt))); }
    World& world() { return game.world; }

    void emit(const NetEvent& event);
    Result<void> add_link(std::unique_ptr<Transport> transport);
    bool send(const Link& link, PeerId peer, const BitWriter& message, Delivery delivery, std::uint8_t channel);
    // The session ends without being asked to: logged, kept for net.info and told to the listeners.
    void lost(std::string why);
    void teardown();
    // Runs a call somebody made: permission is the caller's to have checked.
    // The handler of `name`: what register_call named, else what a script declares for `e` (written into `scratch`),
    // else the fallback; null when there is none.
    const CallEntry* find_call(std::string_view name, Entity e, CallEntry& scratch);
    void run_call(const CallEntry& entry, const std::string& name, const Json& args, std::uint32_t from, Entity e);
    bool allow(Bucket& bucket, double perSecond);
};

// net_server.cpp
void server_message(Replication::State& s, std::size_t link, PeerId from, std::span<const std::uint8_t> data);
void server_disconnected(Replication::State& s, std::size_t link, PeerId from);
void server_tick(Replication::State& s);
void server_scene_loaded(Replication::State& s);
NetRef server_ref(Replication::State& s, Entity e);
void server_flush_calls(Replication::State& s, Peer& peer, bool final);
Json server_info(Replication::State& s);

// net_client.cpp
void client_connected(Replication::State& s, PeerId peer);
void client_message(Replication::State& s, std::span<const std::uint8_t> data);
void client_flush(Replication::State& s);
void client_apply(Replication::State& s);
void client_scene_loaded(Replication::State& s);
void client_release(Replication::State& s);
Json client_info(Replication::State& s);
// The server's predicted entities of one peer into its InputAck: how many, then each with every value it has.
void write_predicted(Replication::State& s, Peer& peer, BitWriter& out);
Entity find_ref_of(Replication::State& s, const NetRef& ref);  // of a client; null: not here

// Both.
void write_ref(BitWriter& out, const NetRef& ref);
NetRef read_ref(BitReader& in);
void write_call(BitWriter& out, Msg type, const std::string& name, const std::string& args, const NetRef& about);
bool read_call(BitReader& in, std::string& name, std::string& args, NetRef& about);
// `e` and what is under it, depth first: what a spawn's JSON holds, so streamed cells, proxies and `apart` are left out.
void collect_tree(const World& world, Entity e, std::vector<Entity>& out,
                  const std::function<bool(Entity)>& apart = {});
void skip_bits(BitReader& in, std::uint64_t n);

}  // namespace fa::net
