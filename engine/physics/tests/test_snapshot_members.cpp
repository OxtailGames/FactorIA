// The snapshot (fa/physics/snapshot.h) has to carry every piece of state the physics keeps between two steps. A new
// member is easy to forget, and a forgotten one shows only as a replay that drifts in some scene nobody tested. So this
// reads the sources: it knows the data members of every struct that holds state, and it fails when one appears or goes.
// Names, not sizeof: a new member that fits in padding keeps the size, and sizes differ between standard libraries.
#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <cstddef>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <set>
#include <sstream>
#include <string>
#include <vector>

#if !defined(__ANDROID__) && !defined(__EMSCRIPTEN__)  // (the sources are not on the device)

namespace {

// The file without comments, string literals and preprocessor lines.
std::string code_of(const std::string& name) {
    // (tests run from the repository root)
    std::ifstream in(std::filesystem::path("engine/physics") / name, std::ios::binary);
    REQUIRE_MESSAGE(in.good(), "cannot read engine/physics/" << name << " from the working directory");
    const std::string s{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    std::string out;
    bool lineStart = true;
    for (std::size_t i = 0; i < s.size(); ++i) {
        const char c = s[i];
        const char next = i + 1 < s.size() ? s[i + 1] : '\0';
        if (c == '/' && next == '/') {
            while (i < s.size() && s[i] != '\n') ++i;
            out += '\n';
            lineStart = true;
        } else if (c == '/' && next == '*') {
            const std::size_t end = s.find("*/", i + 2);
            i = end == std::string::npos ? s.size() : end + 1;
        } else if (c == '#' && lineStart) {
            // to the end of the line, or of its continuation lines (CRLF checkouts included)
            for (; i < s.size(); ++i)
                if (s[i] == '\n' && s[s[i - 1] == '\r' ? i - 2 : i - 1] != '\\') break;
            out += '\n';
        } else if (c == '"' || (c == '\'' && (i == 0 || !std::isalnum(static_cast<unsigned char>(s[i - 1]))))) {
            for (++i; i < s.size() && s[i] != c; ++i)
                if (s[i] == '\\') ++i;
            out += "0";
        } else {
            out += c;
            if (c == '\n')
                lineStart = true;
            else if (!std::isspace(static_cast<unsigned char>(c)))
                lineStart = false;
        }
    }
    return out;
}

// The index of the brace that closes the one at `open`.
std::size_t closing(const std::string& s, std::size_t open) {
    int depth = 0;
    for (std::size_t i = open; i < s.size(); ++i) {
        if (s[i] == '{') ++depth;
        if (s[i] == '}' && --depth == 0) return i;
    }
    return s.size();
}

bool word_char(char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_'; }

std::vector<std::string> words(const std::string& s) {
    std::vector<std::string> out;
    std::string word;
    for (const char c : s + " ") {
        if (word_char(c)) {
            word += c;
        } else if (!word.empty()) {
            out.push_back(word);
            word.clear();
        }
    }
    return out;
}

// What is between the braces of `struct name {...}` or `class name {...}` in `code`.
std::string body_of(const std::string& code, const std::string& name) {
    for (std::size_t at = code.find(name); at != std::string::npos; at = code.find(name, at + 1)) {
        if (at + name.size() < code.size() && word_char(code[at + name.size()])) continue;
        const std::vector<std::string> before = words(code.substr(at < 8 ? 0 : at - 8, at < 8 ? at : 8));
        if (before.empty() || (before.back() != "struct" && before.back() != "class")) continue;
        const std::size_t open = code.find_first_of("{;", at);
        if (open == std::string::npos || code[open] == ';') continue;  // a forward declaration
        return code.substr(open + 1, closing(code, open) - open - 1);
    }
    FAIL("no definition of " << name);
    return {};
}

// Whether `statement` declares a function: a '(' outside template arguments and before any initializer.
bool is_function(const std::string& statement) {
    int angle = 0;
    for (const char c : statement) {
        if (c == '<') ++angle;
        if (c == '>') --angle;
        if (angle > 0) continue;
        if (c == '(') return true;
        if (c == '=') return false;
    }
    return false;
}

// The data members declared directly in a struct body.
std::set<std::string> members_of(const std::string& body) {
    std::set<std::string> names;
    std::string statement;
    auto flush = [&] {
        for (const char* label : {"public:", "private:", "protected:"})
            for (std::size_t at = statement.find(label); at != std::string::npos; at = statement.find(label))
                statement.erase(at, std::string(label).size());
        const std::vector<std::string> w = words(statement);
        const bool skip = w.empty() || w[0] == "using" || w[0] == "friend" || w[0] == "static" || w[0] == "template" ||
                          w[0] == "typedef" ||
                          ((w[0] == "struct" || w[0] == "class" || w[0] == "enum") && w.size() < 3) ||
                          is_function(statement);
        if (!skip) {
            // one declarator per comma outside brackets; its name is the last word before '=', '[' or a brace
            std::string declarator;
            int depth = 0;
            bool initializer = false;
            for (const char c : statement + ",") {
                if (c == '<' && !initializer) ++depth;
                if (c == '>' && !initializer) --depth;
                if (c == '(' || c == '[' || c == '{') ++depth;
                if (c == ')' || c == ']' || c == '}') --depth;
                if (c == ',' && depth == 0) {
                    const std::size_t end = declarator.find_first_of("=[{");
                    const std::vector<std::string> d = words(declarator.substr(0, end));
                    if (!d.empty()) names.insert(d.back());
                    declarator.clear();
                    initializer = false;
                    continue;
                }
                if (c == '=') initializer = true;
                declarator += c;
            }
        }
        statement.clear();
    };
    for (std::size_t i = 0; i < body.size(); ++i) {
        const char c = body[i];
        if (c == ';') {
            flush();
        } else if (c == '{') {
            const std::size_t end = closing(body, i);
            std::string head = statement;
            for (const char* label : {"public:", "private:", "protected:"})
                if (const std::size_t at = head.find(label); at != std::string::npos) head.erase(0, at);
            const std::vector<std::string> w = words(head);
            const bool type = std::any_of(w.begin(), w.end(), [](const std::string& x) {
                return x == "struct" || x == "class" || x == "enum" || x == "union";
            });
            if (type && head.find('=') == std::string::npos && !is_function(head)) {
                statement = "struct";  // `struct X {...} member;` declares what follows the block
            } else if (is_function(head)) {
                statement.clear();  // a function body
            } else {
                statement += "{}";  // a braced initializer
            }
            i = end;
        } else {
            statement += c;
        }
    }
    return names;
}

std::string joined(const std::set<std::string>& names) {
    std::string out;
    for (const std::string& n : names) out += (out.empty() ? "" : " ") + n;
    return out;
}

void check_members(const std::string& what, const std::string& body, const std::string& expected) {
    std::set<std::string> known;
    std::istringstream list(expected);
    for (std::string n; list >> n;) known.insert(n);
    const std::set<std::string> found = members_of(body);
    std::set<std::string> added, removed;
    std::set_difference(found.begin(), found.end(), known.begin(), known.end(), std::inserter(added, added.end()));
    std::set_difference(known.begin(), known.end(), found.begin(), found.end(), std::inserter(removed, removed.end()));
    INFO(what << ": new members [" << joined(added) << "], gone [" << joined(removed) << "].");
    INFO("A member that carries state from one step to the next must be in the physics snapshot: see that capture and "
         "restore copy it (src/physics2d_snapshot.cpp, src/physics3d_snapshot.cpp; a member of a struct that is copied "
         "whole already is) and add it to hash_state there; then update the list in this test. A pointer into another "
         "container needs rebuilding on restore.");
    CHECK(added.empty());
    CHECK(removed.empty());
}

// Every member of `klass` that is not in `without` is named in both functions of `source`.
void check_copied(const std::string& klass, const std::string& body, const std::string& source,
                  const std::string& captureSignature, const std::string& restoreSignature,
                  const std::set<std::string>& without) {
    auto function = [&](const std::string& signature) {
        const std::size_t at = source.find(signature);
        REQUIRE_MESSAGE(at != std::string::npos, "no " << signature);
        const std::size_t open = source.find('{', at + signature.size());
        const std::vector<std::string> w = words(source.substr(open, closing(source, open) - open));
        return std::set<std::string>(w.begin(), w.end());
    };
    const std::set<std::string> captured = function(captureSignature), restored = function(restoreSignature);
    for (const std::string& member : members_of(body)) {
        if (without.count(member)) continue;
        INFO(klass << "::" << member
                   << " is not copied by the snapshot: add it to the Image, capture and restore (or "
                      "name it here as working storage or configuration)");
        CHECK(captured.count(member) == 1);
        CHECK(restored.count(member) == 1);
    }
}

}  // namespace

TEST_CASE("snapshot members: every piece of physics state is known to the snapshot") {
    const std::string internal = code_of("src/physics_internal.h");
    const std::string two = body_of(internal, "Physics2D"), three = body_of(internal, "Physics3D");

    check_members("Physics", body_of(code_of("src/physics.cpp"), "Physics::Impl"), "p2d p3d settings");
    check_members(
        "Physics2D", two,
        "bodies_ deadNow_ deadPrev_ ground_ inited_ jointWarned_ joints_ keys_ lastGravity_ lastWorld_ order_ "
        "seamSig_ seamsInUse_ settings_ shapes_ soft_ stepCounter_ tasks_ tileNoBody_ tileShapeNoted_ tiles_ "
        "world_");
    check_members("Physics2D::Body", body_of(two, "Body"),
                  "body carrier carryVel contAngle e enabled hasRigid hash id lastAngVel lastB2Angle lastB2Pos lastPos "
                  "lastRotZ lastVel seen shapes type");
    check_members("Physics2D::ShapeInfo", body_of(two, "ShapeInfo"), "entity oneWay seams trigger");
    check_members("Physics2D::TileBody", body_of(two, "TileBody"),
                  "active body boxAt boxes boxesBuilt capNoted cols e freeBoxes fullScans hash id ortho pos rotZ rows "
                  "seen shaped shapedCells shapedCount sliverNoted solid stamp th tw");
    check_members("Physics2D::JointRec", body_of(two, "JointRec"),
                  "joint referenceAngle restLength seen shape tuning type");
    check_members("Physics3D", three,
                  "awakeStale_ bodies_ bpDirty_ bp_ bruteQueries_ chainsMarked_ frozenDirty_ frozenLayout_ frozen_ "
                  "impacts_ index_ jointOrder_ joints_ lastDt_ lastGravity_ lastWorld_ layoutGen_ navOrder_ navs_ "
                  "nextSeq_ rows_ sc_ settings_ shapesLimitsGen_ shapes_ skipped_ stepCounter_ syncCounter_ "
                  "touchingNext_ touching_ voxelRevision_ voxelShapes_ voxelTerrainWarned_ warm_ wheelByEntity_ "
                  "wheelInput_ wheelNear_ wheelSeen_ wheelStates_ wheeledBodies_ wheelsHanded_ wheels_");
    check_members("Physics3D::Body", body_of(three, "Body"),
                  "angDamping angVel applyWeight asleep ax boxStale carriedByPlatforms carry center chainDrag charMass "
                  "character comW damping data doll dollPart e enabled force friction gravityScale group gscale half "
                  "hasCom hasRigid hasShape held heldCenter heldQuat heldRawSpin heldRawVel heldStamp heldStep hf id "
                  "inertiaScale invI invMass iterations jointDrag jointed kind lastAngVel lastCenter lastEuler lastPos "
                  "lastVel layer lcenter limp localCom localOffset localScale mask mass meshName moved navObstacle "
                  "navWalkable noCollide offset orient originDirty parentAx pendingCarry pendingTurn posed problem "
                  "proxy pushStrength radius restitution rollMu rollWithMotion rot rotDirty rotDyn rotated seen "
                  "segHalf seq skin sleepGroup sleepTime slopeLimit startChecked stepOffset support torque trigger "
                  "type vel wheels");
    check_members("Physics3D::PairState", body_of(three, "PairState"), "a b ia ib layout trigger");
    check_members("Physics3D::Rows", body_of(three, "Rows"),
                  "anyAsleep anyUnchecked awake bigAsleep characters isAwake maxAsleepReach moved movedStatic "
                  "platforms stale");
    check_members("Physics3D::WarmEntry", body_of(three, "WarmEntry"), "count key pt");
    check_members("Physics3D::WarmPt", body_of(three, "WarmPt"), "id jn jt pos");
    check_members("Physics3D::JointState", body_of(three, "JointState"),
                  "aImp active anchorA anchorB angle aw axisA axisB axisRow breakForce breakTorque broken built "
                  "carriedL carriedP comA comB conn corrL corrP dampImp damping dof dofImp driveError driveImp "
                  "driveKinv driveOn driveSoft e fixBias frame fresh hasB held hertz ia ib kAxis kLin kinv "
                  "lengthError lengthScale live lock lockAxis lowImp lower maxTorque measured motorHertz motorImp "
                  "motorRatio motorSpeed n pBias pImp position problem rA rB ratio record refA refAxis refB relCol "
                  "rest restError restLength restTime rodImp row s seen seenBody seenRecord seqA seqB settling "
                  "sigAnchor sigAuto sigAxis sigConnAnchor sigSwingAxis slide slideScale soft speedDriven spring "
                  "springImp stallTime stepped sumL sumP swing1 swing2 swingB swingGap swingImp swingJ swingK swingOn "
                  "t1 t2 target translation twistAxis twistCos twistK twistLowImp twistLower twistOn twistU "
                  "twistUpImp twistUpper type upImp upper useLimits useMotor wantedLength wokeTarget");
    check_members(
        "Physics3D::Wheel3D", body_of(three, "Wheel3D"),
        "antiLock cast chassis chassisEntity damping entity f ground groundCenter groundRot groupBrake groupFree "
        "groupInertia groupOmega groupReaction hit in input key kf kn ks lambdaF lambdaL lambdaN lambdaS live "
        "lock muLat muLong n next omega omegaFree out partner planeNormal planePoint ra rb s siblings "
        "slopeLat slopeLong spin spring sumForce sumLat sumLoad sumLong traction usable vgf vgs warmGround x");
    check_members("Physics3D::NavState", body_of(three, "NavState"),
                  "attempted baked cfg e error grid id linkSig links linksResolved obstacleSig position sig stale "
                  "stats");

    const std::string wheels = code_of("include/fa/physics/wheels.h");
    check_members(
        "WheelConstraint", body_of(wheels, "WheelConstraint"),
        "anchor angularSpeed antiLockSlip antiRollPartner antiRollStiffness brakeTorque cast chassis driveTorque "
        "forward grip inertia lockPartner lockSpeed lockSum lockTorque nominalLoad radius restLength "
        "spinPartner suspension tractionSlip tyre up wheel");
    check_members(
        "WheelState", body_of(wheels, "WheelState"),
        "angularSpeed antiLock chassis compression force ground grounded lateral load longitudinal normal point "
        "slipAngle slipRatio traction wheel");
    check_members("VoxelShape", body_of(internal, "VoxelShape"),
                  "bvhBuilds chunks data epoch problem rebuilds seen volumeId whole");
    check_members("ShapeData", body_of(code_of("src/shape3d.h"), "ShapeData"),
                  "geometry hull hullMoments nodes order parts revision");
    check_members("HeightfieldShape", body_of(code_of("src/heightfield3d.h"), "HeightfieldShape"),
                  "attempted bcols bflag blist bmax bmin brows built cols dx dz h holes maxH minH offset problem "
                  "revision rows scale stamp tried valid x0 z0");
    // (a NavGrid member that changes after the build also has to give the grid a new version_: nav_grid.cpp)
    check_members("NavGrid", body_of(code_of("src/nav_grid.h"), "NavGrid"),
                  "cellFirst_ cellMark_ dirty_ dynFree_ dynHead_ dynLive_ dyn_ edistNow_ edistStamp_ edist_ linkFirst_ "
                  "links_ links_edges_ obstacles_ p_ reachAsym_ reachDirty_ reachShortcut_ reachWanted_ reach_ "
                  "regions_ scratch_ spans_ version_ walk_ walkable_");
    const std::string soft = body_of(code_of("src/soft2d.h"), "Soft2D");
    check_members("Soft2D", soft, "clamped_ order_ recs_ stamp_ touches_ warned_");
    check_members("Soft2D::Rec", body_of(soft, "Rec"),
                  "contacts e force ground oneWayHeld resting seen signatureDirty sleepSignature touchedBodies");

    const std::string source2d = code_of("src/physics2d_snapshot.cpp"),
                      source3d = code_of("src/physics3d_snapshot.cpp");
    check_copied("Physics2D", two, source2d, "void Physics2D::capture(", "Result<void> Physics2D::restore(",
                 {"settings_", "inited_", "tasks_", "keys_"});
    check_copied("Physics3D", three, source3d, "void Physics3D::capture(", "void Physics3D::restore(",
                 {"settings_", "bruteQueries_", "sc_", "touchingNext_", "impacts_", "wheelNear_"});
    check_copied("NavState", body_of(three, "NavState"), source3d, "void assign_nav(", "void assign_nav(", {});
}

#endif
