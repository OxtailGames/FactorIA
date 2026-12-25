// The inside of a replication session (fa/runtime/replication.h): what net_session.cpp, net_server.cpp and
// net_client.cpp share. The messages and their limits are described in docs/design/NETWORK_REPLICATION.md.
#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <optional>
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
    Input = 6,      // the last frames of what the client's player does (net_input.h)
    CallsSeen = 8,  // how many reliable calls of the server's it has had
    Grab = 7,       // a thing in an XR hand: may I have it, where it is, I let it be (net_grab.h)
    Welcome = 16,
    Reject = 17,
    World = 18,  // structure, reliable: layouts, spawns, updates, despawns
    State = 19,  // values, unreliable
    Joined = 20,
    ServerCall = 21,
    InputAck = 22,   // which input the server is at, and the state of what the client predicts
    SpawnKeys = 23,  // which of the entities about to be spawned the client has already made (net_predict.h)
    // Of a rollback or lockstep match (net_match.h), both ways.
    Match = 9,
    MatchData = 24,
    Heirs = 25,        // who takes the server's place if it goes, and what they need for it (net_migrate.cpp)
    GrabRefused = 26,  // the answer to a Grab that is no; a yes is the entity's new owner
    // A player's headset and hands (net_rig.h): where its owner has its rig, where each rig's parts are and where the
    // server placed the one of the peer it is sent to.
    Rig = 10,
    RigPose = 27,
    RigPlace = 28,
};
enum class Op : std::uint8_t { Layout = 1, Spawn = 2, Update = 3, Despawn = 4, Detach = 5, Gone = 6 };
enum class SpawnKind : std::uint8_t { Roster = 0, ById = 1, Prefab = 2, Full = 3, Part = 4 };

inline constexpr std::uint32_t kNetMagic = 0x46414E52;  // "FANR"
inline constexpr std::uint32_t kNetProtocol = 3;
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
inline constexpr int kMaxReconnectSeconds = 600;
// Reliable calls of the server's kept for a client until it says it has them, or while it is away.
inline constexpr std::size_t kMaxKeptCalls = 256;
inline constexpr std::size_t kMaxKeptCallBytes = 256u * 1024;

// Reconnection (net_resume.cpp).

// The secret a client shows to take its place back.
using ResumeToken = std::array<std::uint8_t, 16>;

struct PeerResume {             // the server's, per peer
    std::uint32_t seconds = 0;  // how long its place is kept; 0 = not at all
    ResumeToken token{};
    std::optional<ResumeToken> previous;  // until the client shows it has the new one
    bool joinedOnce = false;              // only a client that had the world is waited for
    bool hashed = false;                  // taken over from another server: `token` and `previous` are hashes
    bool returning = false;               // it came back and does not have the world yet
    std::uint32_t joinedGeneration = 0;   // of the scene of its last Joined
};

struct ClientResume {
    std::uint32_t seconds = 0;  // how long the server keeps the place; 0 = not at all
    ResumeToken token{};
    bool joinedOnce = false;
    bool reconnecting = false;
    bool dropped = false;         // the link has ended: it goes once it has been read
    std::uint32_t callsSeen = 0;  // the number of the newest reliable call of the server's
    bool callsSeenDue = false;    // to be told to it
    std::uint64_t leftUs = 0;     // to give up
    std::uint64_t waitUs = 0;     // to try again
    std::uint64_t clockUs = 0;
    std::string why;
};

// Host migration (net_migrate.cpp).

inline constexpr std::uint64_t kHeirWindowUs = 6'000'000;  // direct connections: the time each heir is tried
inline constexpr int kHeirPlaceSeconds = 30;               // a place is kept this long after a migration, at least
// What a server that is followed by another player says as it goes.
inline constexpr const char* kHandoverText = "the host left the session";

using TokenHash = ResumeToken;  // the first bytes of the SHA-256 of a ResumeToken
TokenHash token_hash(const ResumeToken& token);

// A player's place, as the one who takes the server's needs it to let it back in. Not its secret: its hash.
struct Place {
    std::uint32_t peer = 0;
    std::int32_t team = 0;
    TokenHash hash{};
    std::optional<TokenHash> previous;
};
// A thing in a player's hand or still flying from it (net_grab.h): who has it again when that ends.
struct Loan {
    std::uint32_t netId = 0;
    std::int32_t before = 0;
};
struct Estate {
    std::uint32_t nextPeer = 1;
    std::uint32_t nextNetId = 1;  // rounded up: told again only when the server passes it
    ServerOptions options;
    std::vector<Place> places;
    std::vector<Loan> loans;
};
struct HeirList {
    std::uint32_t version = 0;
    Migration mode = Migration::Off;
    std::vector<MigrationHeir> heirs;  // in order
    std::optional<Estate> estate;      // told to the heirs only
};

// Client: the server is gone and the players who may take its place are being tried.
struct Takeover {
    std::uint64_t elapsedUs = 0;
    bool polite = false;  // the server said goodbye: no time is left for it to come back
    int window = 0;       // direct: the turn last acted on; 0 = the old server
    std::uint64_t claimAtUs = 0;
    std::optional<ClaimedWay> claiming;  // a room asked for
};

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

// A reliable call that was sent and that the client has not said it has: a client that comes back is sent it again.
struct SentCall {
    std::uint32_t seq = 0;
    PendingCall call;
};
struct CallLog {
    std::uint32_t seq = 0;      // of the newest reliable call sent
    std::uint32_t seen = 0;     // by the client
    std::deque<SentCall> sent;  // oldest first
    std::uint32_t lost = 0;     // the newest sent that did not fit: gone if the client does not say it has it
    std::string lostName;
    bool full = false;  // while the client is away: a call did not fit, and the later ones go too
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
    bool ready = false;     // it has loaded the scene
    bool joined = false;    // and has the whole world
    bool closing = false;   // refused: dropped after a while
    bool watching = false;  // a spectator of a match: no player, sent the inputs since the start
    std::uint32_t watchDelayMs = 0;
    bool stuck = false;  // a reliable message could not be queued for it: dropped at once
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
    Bucket grabAsks;  // Msg::Grab
    Bucket grabMoves;
    Bucket rigMessages;       // Msg::Rig
    bool warnedGrab = false;  // told why it may take nothing
    int violations = 0;
    std::uint64_t refusedCalls = 0;
    std::uint64_t stateBytes = 0;
    std::uint64_t worldBytes = 0;
    std::uint64_t resentFields = 0;
    PeerResume resume;
    CallLog log;
    // Host migration.
    bool canHost = false;
    bool everything = false;  // told of every entity, whatever its relevance ("full" migration's first heir)
    std::optional<crypto::Ed25519PublicKey> key;
    std::vector<std::uint8_t> heirsSent;  // the last Msg::Heirs, not to send it twice
};

// A client whose connection was lost, while its place is kept.
struct Away {
    Peer peer;
    std::uint64_t leftUs = 0;
};

struct ServerState {
    ServerOptions options;
    ServerOptions hosted;                            // as `options` were first given
    std::map<std::uint32_t, ServerEntity> entities;  // by net id: a tree's root comes before its parts
    std::unordered_map<std::uint64_t, std::uint32_t> byEntity;
    std::vector<std::vector<std::uint8_t>> layouts;  // layout id - 1 -> its encoding
    std::map<std::uint32_t, Peer> peers;
    std::map<std::uint32_t, Away> away;  // by peer id, none of them in `peers`
    std::uint64_t awayClockUs = 0;
    std::uint32_t nextPeer = 1;
    std::uint32_t nextNetId = 1;
    std::uint32_t generation = 1;
    std::uint32_t self = 0;  // the peer number of this machine's player: 0, or what it had before it took over
    // Host migration: who takes this server's place, in order.
    std::vector<MigrationHeir> heirs;
    std::uint32_t heirList = 0;  // its number
    std::uint64_t heirUs = 0;    // when the order was last worked out
    bool heirsDue = false;       // a hand was just lent something: the heirs are told at once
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
    bool spectate = false;                               // comes to watch a match
    std::uint32_t delayMs = 0;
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
    ClientResume resume;
    HeirList heirs;            // host migration, as the server told it
    std::uint32_t host = 0;    // the peer number of the server's player
    bool hostChanged = false;  // to be told once this machine has the new server's world
    bool hasWorld = false;     // the whole of the server's world is here, so that this machine could take its place
    // Estimated memory of the values waiting in the samples of every entity (kMaxHeldBytes, kMaxNewestBytes).
    std::shared_ptr<std::size_t> heldBytes = std::make_shared<std::size_t>(0);
    // Of those, what only the history's mirrors of this state still hold: history memory, not the buffers'.
    std::size_t mirrorBytes = 0;
    std::size_t held_here() const { return *heldBytes - std::min(*heldBytes, mirrorBytes); }
};

struct Link {
    std::string name;  // in the engine's NetHub
    Transport* transport = nullptr;
    // A room on a relay (server): the transport above seen as what it is, the relay's address and the code it gave.
    RelayTransport* relay = nullptr;
    std::string relayServer;
    std::string room;
    std::string failure;  // why nobody can arrive this way any more (server)
};

// net_discovery.cpp: relay rooms and games on the local network.
void ways_update(Replication::State& s);
void ways_info(const Replication::State& s, Json& out);
void link_failed(Replication::State& s, std::size_t link, std::string why);
Json found_games(const std::vector<lan::FoundHost>& hosts);

// net_migrate.cpp
void server_heirs(Replication::State& s);  // works out who takes over and tells the peers what changed
void server_goodbye(Replication::State& s, std::string& reason);  // before a server's links are closed
void client_heirs(Replication::State& s, BitReader& in, bool& ok);
bool host_gone(const Replication::State& s, const Event& event);  // the server is gone and another may follow it
void client_host_lost(Replication::State& s, bool polite);
void client_migrate_update(Replication::State& s, std::uint64_t stepUs);
void client_host_answered(Replication::State& s, std::uint32_t host);
void write_heir_hello(Replication::State& s, BitWriter& out);
void read_heir_hello(Peer& peer, BitReader& in);

// net_client.cpp: the newest of everything the server said, on every entity this machine does not predict.
void client_apply_newest(Replication::State& s);
// net_resume.cpp: the client's connections go; what it knows of the world stays.
void client_drop_link(Replication::State& s);
Json migration_info(Migration mode, const std::vector<MigrationHeir>& heirs, std::uint32_t host);
// net_server.cpp
void release_ownership(Replication::State& s, std::uint32_t peer);

// net_script.cpp: the session's side of the scripts' `net`.
void attach_scripts(Replication::State& s);
bool script_call(Replication::State& s, std::string_view name, Entity e, CallEntry& out);
CallEntry script_sink(Replication::State& s);  // a call from the server nothing here declares yet: the scripts hear it
void flush_scripts(Replication::State& s);

// net.host, net.join and net.discover, for the commands and the scripts: the same options and errors. They throw
// CommandError.
Json host_session(Engine& engine, const Json& args);
Json join_session(Engine& engine, const Json& args);
Json discover_session(Engine& engine, const Json& args);  // returns at once: the scripts get the list later

// Why this engine cannot be in a rollback or lockstep match while a headset session is on; nullopt: none is.
std::optional<Error> headset_forbids_match(const Engine::Impl& game);

struct Replication::State {
    Engine& engine;
    Engine::Impl& game;
    SessionRole role = SessionRole::Off;
    std::vector<Link> links;
    std::function<std::uint64_t()> clock;
    struct Harness {  // Replication::set_harness
        std::vector<std::unique_ptr<Transport>> ways;
        int players = 0;
        Json asked;
    };
    std::unique_ptr<Harness> harness;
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
    std::unique_ptr<class NetMatch> match;               // of a rollback or lockstep session, on both ends
    std::unique_ptr<class NetGrab> grab;                 // who has what in an XR hand (net_grab.h), of both ends
    std::unique_ptr<class NetRig> rig;                   // where the players' heads and hands are (net_rig.h)
    std::unique_ptr<Input> noInput;                      // what an entity of another player reads
    Input& no_input(const Input& local);                 // that, made when first asked for
    bool saidAwait = false;                              // input after an await was warned about
    std::function<void()> afterReplay;                   // a join or a host asked for in a step played again
    bool leaving_replay() const;                         // net.leave was asked for in one: the session still stands

    // Ways in besides an address (net_discovery.cpp).
    TransportFactory again;  // client: connects once more to the same server
    RelayDialer relayDialer;
    lan::System lanSystem;
    std::optional<NetIdentity> identity;
    std::uint16_t listenPort = 0;  // of the server's UDP way in
    std::unique_ptr<lan::Host> lanHost;
    lan::Advert advert;
    std::unique_ptr<lan::Browser> browser;  // a search of the scripts, on its own of any session
    std::uint64_t browseUntil = 0;

    // Host migration.
    std::shared_ptr<const MigrationRoad> road;  // client: how to reach another server, or be one
    std::unique_ptr<Takeover> takeover;         // client: while it looks for the new one
    bool hostDue = false;                       // this machine is the server now: netHost after its first step
    std::uint32_t leftHost = 0;                 // the peer number of the host that left, for netHost
    bool endForAll = false;                     // the server's leave ends the session: nobody follows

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
    // Makes `rig`, and `grab`, which the engine gets unless the game has its own XrOwnership.
    void join_hands();
    bool allow(Bucket& bucket, double perSecond);
};

// net_server.cpp
void server_message(Replication::State& s, std::size_t link, PeerId from, std::span<const std::uint8_t> data);
void server_disconnected(Replication::State& s, std::size_t link, PeerId from, DisconnectReason reason);
void server_left(Replication::State& s, std::uint32_t id);  // gone for good: its entities and NetEvent::Left
void server_tick(Replication::State& s);
// The host's part of a running match, once a frame: connections to close and players that are back.
void server_match_frame(Replication::State& s, int steps);
// Takes the peer off the server's list, after its connection was closed here.
void server_remove(Replication::State& s, std::uint32_t id);
void server_scene_loaded(Replication::State& s);
NetRef server_ref(Replication::State& s, Entity e);
void server_flush_calls(Replication::State& s, Peer& peer, bool final);
Json server_info(Replication::State& s);

// net_resume.cpp
ResumeToken read_token(BitReader& in);
void server_new_secret(Replication::State& s, Peer& peer);
void server_write_secret(const Peer& peer, BitWriter& out);
bool server_hold(Replication::State& s, std::uint32_t id);  // true: the peer's connection was lost and it is waited for
// The hello of the new connection `fresh` shows the secret of peer `id`: that peer, moved to the new connection (and
// `fresh` gone), or null when it is not to be taken.
Peer* server_resume(Replication::State& s, std::uint32_t fresh, std::uint32_t id, const ResumeToken& token,
                    std::uint32_t callsSeen);
void server_resume_update(Replication::State& s);
// Joined, or Reconnected for one that came back, with Joined before it when the scene changed meanwhile.
void server_joined(Peer& peer, std::vector<std::pair<std::uint32_t, NetEvent::Type>>& out);
void server_record_call(Peer& peer, std::uint32_t seq, const PendingCall& call);  // sent, not confirmed
void server_calls_seen(Peer& peer, std::uint32_t seq);
// Keeps a reliable call for a client that cannot be sent it yet (away, or coming back).
void server_keep_call(ServerState& server, Peer& peer, const PendingCall& call);
void server_drop_entity_calls(Peer& peer, bool queued);  // their entities are of a scene that is gone
void client_write_secret(const ClientState& c, BitWriter& out);
NetEvent::Type client_joined(ClientState& c);
bool client_dropped(Replication::State& s, const Event& event);  // true: it will try to connect again
void client_resume_update(Replication::State& s);

// net_client.cpp
void client_connected(Replication::State& s, PeerId peer);
void client_message(Replication::State& s, std::span<const std::uint8_t> data);
void client_flush(Replication::State& s);
void client_apply(Replication::State& s);
void client_scene_loaded(Replication::State& s);
void client_release(Replication::State& s);
// The link is gone: nothing is simulated ahead of a server that does not answer. What was, waits where it is.
void client_stop_predicting(Replication::State& s);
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
