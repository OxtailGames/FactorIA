// Grapheme-to-phoneme rules (Spanish, English, generic Latin), the phoneme to viseme table and syllables: see visemes_g2p.h.
#include "visemes_g2p.h"

#include <algorithm>
#include <array>
#include <string>
#include <unordered_map>

namespace fa::audio_detail {

namespace {

constexpr float kNone = 0.0f;

// Order = enum Ph. A consonant the tongue makes inside the mouth gets a low weight: the mouth stays mostly in the vowel around it.
const std::array<PhInfo, kPhCount> kTable = {{
    {"aa", Viseme::aa, 1.0f, Viseme::sil, kNone, false}, {"ae", Viseme::aa, 0.85f, Viseme::sil, kNone, false},
    {"ah", Viseme::aa, 0.6f, Viseme::sil, kNone, false}, {"ao", Viseme::O, 1.0f, Viseme::sil, kNone, false},
    {"eh", Viseme::E, 0.9f, Viseme::sil, kNone, false},  {"er", Viseme::RR, 0.8f, Viseme::sil, kNone, false},
    {"ih", Viseme::I, 0.8f, Viseme::sil, kNone, false},  {"iy", Viseme::I, 1.0f, Viseme::sil, kNone, false},
    {"uh", Viseme::U, 0.75f, Viseme::sil, kNone, false}, {"uw", Viseme::U, 1.0f, Viseme::sil, kNone, false},
    {"ay", Viseme::aa, 1.0f, Viseme::I, 0.8f, false},    {"aw", Viseme::aa, 1.0f, Viseme::U, 0.8f, false},
    {"oy", Viseme::O, 1.0f, Viseme::I, 0.8f, false},     {"ow", Viseme::O, 1.0f, Viseme::U, 0.7f, false},
    {"ey", Viseme::E, 1.0f, Viseme::I, 0.7f, false},     {"p", Viseme::PP, 1.0f, Viseme::sil, kNone, false},
    {"b", Viseme::PP, 1.0f, Viseme::sil, kNone, false},  {"t", Viseme::DD, 0.6f, Viseme::sil, kNone, false},
    {"d", Viseme::DD, 0.6f, Viseme::sil, kNone, false},  {"k", Viseme::kk, 0.6f, Viseme::sil, kNone, false},
    {"g", Viseme::kk, 0.6f, Viseme::sil, kNone, false},  {"f", Viseme::FF, 1.0f, Viseme::sil, kNone, false},
    {"v", Viseme::FF, 1.0f, Viseme::sil, kNone, false},  {"th", Viseme::TH, 0.9f, Viseme::sil, kNone, false},
    {"dh", Viseme::TH, 0.8f, Viseme::sil, kNone, false}, {"s", Viseme::SS, 0.8f, Viseme::sil, kNone, false},
    {"z", Viseme::SS, 0.8f, Viseme::sil, kNone, false},  {"sh", Viseme::CH, 0.9f, Viseme::sil, kNone, false},
    {"zh", Viseme::CH, 0.9f, Viseme::sil, kNone, false}, {"hh", Viseme::sil, kNone, Viseme::sil, kNone, true},
    {"ch", Viseme::CH, 1.0f, Viseme::sil, kNone, false}, {"jh", Viseme::CH, 1.0f, Viseme::sil, kNone, false},
    {"m", Viseme::PP, 1.0f, Viseme::sil, kNone, false},  {"n", Viseme::nn, 0.6f, Viseme::sil, kNone, false},
    {"ng", Viseme::kk, 0.5f, Viseme::sil, kNone, false}, {"l", Viseme::nn, 0.6f, Viseme::sil, kNone, false},
    {"r", Viseme::RR, 0.7f, Viseme::sil, kNone, false},  {"rr", Viseme::RR, 0.9f, Viseme::sil, kNone, false},
    {"w", Viseme::U, 0.8f, Viseme::sil, kNone, false},   {"y", Viseme::I, 0.6f, Viseme::sil, kNone, false},
    {"x", Viseme::kk, 0.5f, Viseme::sil, kNone, false},  {"ny", Viseme::nn, 0.6f, Viseme::sil, kNone, false},
}};

bool ph_from_name(std::string_view name, Ph& out) {
    for (int i = 0; i < kPhCount; ++i)
        if (name == kTable[std::size_t(i)].name) {
            out = Ph(i);
            return true;
        }
    return false;
}

// ----------------------------------------------------------------------------------------------------- normalised letters --
// A word is turned into plain lowercase ASCII before the rules read it: accents drop (a), except the two that change the sound in
// Spanish: 'I' = í and 'U' = ú (they break a diphthong), '~' = ñ and '"' = ü.

bool is_vowel_ch(char c) { return c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u'; }
bool is_cons_ch(char c) { return c >= 'a' && c <= 'z' && !is_vowel_ch(c); }
bool is_es_vowel(char c) { return is_vowel_ch(c) || c == 'I' || c == 'U'; }

// One UTF-8 code point from `s` at `i` (advances i). Bad bytes read as U+FFFD, one byte at a time.
std::uint32_t next_cp(std::string_view s, std::size_t& i) {
    const auto b0 = static_cast<unsigned char>(s[i]);
    int len = b0 < 0x80 ? 1 : (b0 >> 5) == 6 ? 2 : (b0 >> 4) == 14 ? 3 : (b0 >> 3) == 30 ? 4 : 0;
    if (len == 0 || i + std::size_t(len) > s.size()) {
        ++i;
        return 0xFFFD;
    }
    std::uint32_t cp = len == 1 ? b0 : b0 & (0xFFu >> (len + 1));
    for (int k = 1; k < len; ++k) {
        const auto b = static_cast<unsigned char>(s[i + std::size_t(k)]);
        if ((b & 0xC0) != 0x80) {
            ++i;
            return 0xFFFD;
        }
        cp = (cp << 6) | (b & 0x3Fu);
    }
    i += std::size_t(len);
    return cp;
}

// The plain letter of a code point: 0 when it is no Latin letter this module reads.
char letter_of(std::uint32_t cp) {
    if (cp >= 'A' && cp <= 'Z') return char(cp - 'A' + 'a');
    if (cp >= 'a' && cp <= 'z') return char(cp);
    if (cp >= 0xC0 && cp <= 0xDE && cp != 0xD7) cp += 0x20;  // upper case Latin-1 -> lower case
    switch (cp) {
        case 0xE0:
        case 0xE1:
        case 0xE2:
        case 0xE3:
        case 0xE4:
        case 0xE5:
        case 0xE6: return 'a';
        case 0xE7: return 'c';
        case 0xE8:
        case 0xE9:
        case 0xEA:
        case 0xEB: return 'e';
        case 0xEC:
        case 0xEE:
        case 0xEF: return 'i';
        case 0xED: return 'I';
        case 0xF1: return '~';
        case 0xF2:
        case 0xF3:
        case 0xF4:
        case 0xF5:
        case 0xF6:
        case 0xF8: return 'o';
        case 0xF9:
        case 0xFB: return 'u';
        case 0xFA: return 'U';
        case 0xFC: return '"';
        case 0xFD:
        case 0xFF: return 'y';
        case 0xDF: return 's';
        default: return 0;
    }
}

// ------------------------------------------------------------------------------------------------------------- Spanish --

std::vector<Ph> es_word(const std::string& w) {
    std::vector<Ph> out;
    const std::size_t n = w.size();
    auto at = [&](std::size_t i) -> char { return i < n ? w[i] : '\0'; };
    for (std::size_t i = 0; i < n; ++i) {
        const char c = w[i];
        const char nx = at(i + 1);
        const char pv = i > 0 ? w[i - 1] : '\0';
        switch (c) {
            case 'a': out.push_back(Ph::aa); break;
            case 'e': out.push_back(Ph::eh); break;
            case 'o': out.push_back(Ph::ao); break;
            case 'I': out.push_back(Ph::iy); break;
            case 'U': out.push_back(Ph::uw); break;
            case 'i':
            case 'u': {
                const bool strongBefore = pv == 'a' || pv == 'e' || pv == 'o';
                if (is_es_vowel(nx) &&
                    !(c == 'u' && (pv == 'q' || (pv == 'g' && (nx == 'e' || nx == 'i' || nx == 'I'))))) {
                    out.push_back(c == 'i' ? Ph::y : Ph::w);  // glide before a vowel: bien, agua
                } else if (c == 'u' && (pv == 'q' || pv == 'g') && (nx == 'e' || nx == 'i' || nx == 'I')) {
                    // silent u of que, qui, gue, gui
                } else if (strongBefore) {
                    out.push_back(c == 'i' ? Ph::y : Ph::w);  // closing glide: hay, causa
                } else {
                    out.push_back(c == 'i' ? Ph::iy : Ph::uw);
                }
                break;
            }
            case 'y':
                if (is_es_vowel(nx))
                    out.push_back(Ph::y);
                else if (is_es_vowel(pv) && nx == '\0')
                    out.push_back(Ph::y);  // hoy, muy
                else
                    out.push_back(Ph::iy);
                break;
            case 'b':
            case 'v': out.push_back(Ph::b); break;
            case 'c':
                if (nx == 'h') {
                    out.push_back(Ph::ch);
                    ++i;
                } else if (nx == 'e' || nx == 'i' || nx == 'I') {
                    out.push_back(Ph::s);
                } else {
                    out.push_back(Ph::k);
                }
                break;
            case 'd': out.push_back(Ph::d); break;
            case 'f': out.push_back(Ph::f); break;
            case 'g':
                if (nx == 'e' || nx == 'i' || nx == 'I')
                    out.push_back(Ph::x);
                else
                    out.push_back(Ph::g);
                break;
            case '"': out.push_back(Ph::w); break;  // ü (güe)
            case 'h': break;                        // silent
            case 'j': out.push_back(Ph::x); break;
            case 'k': out.push_back(Ph::k); break;
            case 'l':
                if (nx == 'l') {
                    out.push_back(Ph::y);
                    ++i;
                } else {
                    out.push_back(Ph::l);
                }
                break;
            case 'm': out.push_back(Ph::m); break;
            case 'n': out.push_back(Ph::n); break;
            case '~': out.push_back(Ph::ny); break;
            case 'p': out.push_back(Ph::p); break;
            case 'q': out.push_back(Ph::k); break;
            case 'r':
                if (i == 0 || pv == 'n' || pv == 'l' || pv == 's' || nx == 'r') {
                    out.push_back(Ph::rr);
                    if (nx == 'r') ++i;
                } else {
                    out.push_back(Ph::r);
                }
                break;
            case 's':
            case 'z': out.push_back(Ph::s); break;
            case 't': out.push_back(Ph::t); break;
            case 'w': out.push_back(Ph::w); break;
            case 'x':
                if (i == 0)
                    out.push_back(Ph::s);
                else {
                    out.push_back(Ph::k);
                    out.push_back(Ph::s);
                }
                break;
            default: break;
        }
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------------- English --

// The most common words, whose spelling the rules would get wrong. "word=ph ph ph|...".
constexpr std::string_view kEnExceptions =
    "the=dh ah|of=ah v|and=ae n d|to=t uw|a=ah|in=ih n|is=ih z|you=y uw|that=dh ae t|it=ih t|he=hh iy|was=w ah z|for=f "
    "ao r|on=aa n|"
    "are=aa r|as=ae z|with=w ih dh|his=hh ih z|they=dh ey|i=ay|at=ae t|be=b iy|this=dh ih s|have=hh ae v|from=f r ah "
    "m|or=ao r|"
    "one=w ah n|had=hh ae d|by=b ay|word=w er d|but=b ah t|not=n aa t|what=w ah t|all=ao l|were=w er|we=w iy|when=w eh "
    "n|"
    "your=y ao r|can=k ae n|said=s eh d|there=dh eh r|use=y uw z|an=ae n|each=iy ch|which=w ih ch|she=sh iy|do=d "
    "uw|how=hh aw|"
    "their=dh eh r|if=ih f|will=w ih l|up=ah p|other=ah dh er|about=ah b aw t|out=aw t|many=m eh n iy|then=dh eh "
    "n|them=dh eh m|"
    "these=dh iy z|so=s ow|some=s ah m|her=hh er|would=w uh d|make=m ey k|like=l ay k|him=hh ih m|into=ih n t "
    "uw|time=t ay m|"
    "has=hh ae z|look=l uh k|two=t uw|more=m ao r|write=r ay t|go=g ow|see=s iy|number=n ah m b er|no=n ow|way=w ey|"
    "could=k uh d|people=p iy p ah l|my=m ay|than=dh ae n|first=f er s t|water=w ao t er|been=b ih n|call=k ao "
    "l|who=hh uw|"
    "oil=oy l|its=ih t s|now=n aw|find=f ay n d|long=l ao ng|down=d aw n|day=d ey|did=d ih d|get=g eh t|come=k ah m|"
    "made=m ey d|may=m ey|part=p aa r t|over=ow v er|new=n uw|sound=s aw n d|take=t ey k|only=ow n l iy|little=l ih t "
    "ah l|"
    "work=w er k|know=n ow|place=p l ey s|year=y ih r|live=l ih v|me=m iy|back=b ae k|give=g ih v|most=m ow s t|very=v "
    "eh r iy|"
    "after=ae f t er|thing=th ih ng|our=aw er|just=jh ah s t|name=n ey m|good=g uh d|man=m ae n|think=th ih ng k|say=s "
    "ey|"
    "great=g r ey t|where=w eh r|help=hh eh l p|through=th r uw|much=m ah ch|before=b ih f ao r|line=l ay n|right=r ay "
    "t|"
    "too=t uw|mean=m iy n|old=ow l d|any=eh n iy|same=s ey m|tell=t eh l|boy=b oy|follow=f aa l ow|came=k ey m|want=w "
    "aa n t|"
    "show=sh ow|also=ao l s ow|around=ah r aw n d|form=f ao r m|three=th r iy|small=s m ao l|set=s eh t|put=p uh "
    "t|end=eh n d|"
    "does=d ah z|another=ah n ah dh er|well=w eh l|large=l aa r jh|must=m ah s t|big=b ih g|even=iy v ah n|such=s ah "
    "ch|"
    "because=b ih k ao z|turn=t er n|here=hh ih r|why=w ay|ask=ae s k|went=w eh n t|men=m eh n|read=r iy d|need=n iy d|"
    "land=l ae n d|different=d ih f er ah n t|home=hh ow m|us=ah s|move=m uw v|try=t r ay|kind=k ay n d|hand=hh ae n d|"
    "again=ah g eh n|change=ch ey n jh|off=ao f|play=p l ey|air=eh r|away=ah w ey|house=hh aw s|point=p oy n "
    "t|mother=m ah dh er|"
    "answer=ae n s er|found=f aw n d|still=s t ih l|learn=l er n|should=sh uh d|world=w er l d|high=hh ay|every=eh v r "
    "iy|"
    "near=n ih r|food=f uw d|between=b ih t w iy n|own=ow n|below=b ih l ow|country=k ah n t r iy|last=l ae s "
    "t|school=s k uw l|"
    "father=f aa dh er|keep=k iy p|tree=t r iy|never=n eh v er|start=s t aa r t|city=s ih t iy|earth=er "
    "th|eye=ay|light=l ay t|"
    "thought=th ao t|head=hh eh d|under=ah n d er|story=s t ao r iy|saw=s ao|left=l eh f t|dont=d ow n t|few=f y "
    "uw|while=w ay l|"
    "along=ah l ao ng|might=m ay t|close=k l ow s|something=s ah m th ih ng|next=n eh k s t|hard=hh aa r d|open=ow p "
    "ah n|"
    "begin=b ih g ih n|life=l ay f|always=ao l w ey z|those=dh ow z|both=b ow th|together=t ah g eh dh er|got=g aa t|"
    "run=r ah n|important=ih m p ao r t ah n t|until=ah n t ih l|children=ch ih l d r ah n|side=s ay d|night=n ay "
    "t|walk=w ao k|"
    "white=w ay t|took=t uh k|four=f ao r|once=w ah n s|book=b uh k|hear=hh ih r|stop=s t aa p|without=w ih dh aw t|"
    "second=s eh k ah n d|later=l ey t er|idea=ay d iy ah|enough=ih n ah f|eat=iy t|face=f ey s|watch=w aa ch|far=f aa "
    "r|"
    "almost=ao l m ow s t|let=l eh t|above=ah b ah v|girl=g er l|young=y ah ng|talk=t ao k|soon=s uw n|song=s ao ng|"
    "being=b iy ih ng|leave=l iy v|family=f ae m ah l iy|body=b aa d iy|music=m y uw z ih k|color=k ah l er|hello=hh "
    "ah l ow|"
    "hi=hh ay|yes=y eh s|okay=ow k ey|thank=th ae ng k|thanks=th ae ng k s|please=p l iy z|sorry=s aa r iy|bye=b ay|"
    "goodbye=g uh d b ay|welcome=w eh l k ah m|friend=f r eh n d|love=l ah v|danger=d ey n jh er|gold=g ow l d|king=k "
    "ih ng|"
    "door=d ao r|key=k iy|sword=s ao r d|though=dh ow|through=th r uw|whole=hh ow l|woman=w uh m ah n|women=w ih m ah "
    "n|"
    "listen=l ih s ah n|quick=k w ih k|great=g r ey t|break=b r ey k|heart=hh aa r t|ready=r eh d iy|early=er l iy|"
    "against=ah g eh n s t|already=ao l r eh d iy|really=r iy l iy|maybe=m ey b iy|today=t ah d ey|tomorrow=t ah m aa "
    "r ow|"
    "beautiful=b y uw t ah f ah l|going=g ow ih ng|gonna=g ah n ah|wanna=w aa n ah";

const std::unordered_map<std::string, std::vector<Ph>>& en_exceptions() {
    static const std::unordered_map<std::string, std::vector<Ph>> table = [] {
        std::unordered_map<std::string, std::vector<Ph>> t;
        std::size_t pos = 0;
        while (pos < kEnExceptions.size()) {
            std::size_t end = kEnExceptions.find('|', pos);
            if (end == std::string_view::npos) end = kEnExceptions.size();
            const std::string_view entry = kEnExceptions.substr(pos, end - pos);
            pos = end + 1;
            const std::size_t eq = entry.find('=');
            if (eq == std::string_view::npos) continue;
            std::vector<Ph> phs;
            std::size_t p = eq + 1;
            while (p <= entry.size()) {
                std::size_t sp = entry.find(' ', p);
                if (sp == std::string_view::npos) sp = entry.size();
                Ph ph;
                if (sp > p && ph_from_name(entry.substr(p, sp - p), ph)) phs.push_back(ph);
                p = sp + 1;
            }
            t.emplace(std::string(entry.substr(0, eq)), std::move(phs));  // the first entry of a word wins
        }
        return t;
    }();
    return table;
}

std::vector<Ph> en_word(std::string w) {
    for (char& c : w) {  // English has no use for the Spanish markers
        if (c == 'I')
            c = 'i';
        else if (c == 'U')
            c = 'u';
        else if (c == '~')
            c = 'n';
        else if (c == '"')
            c = 'u';
    }
    if (const auto it = en_exceptions().find(w); it != en_exceptions().end()) return it->second;

    std::vector<Ph> tail;
    auto ends = [&](std::string_view s) {
        return w.size() > s.size() + 1 && w.compare(w.size() - s.size(), s.size(), s) == 0;
    };
    bool stemOpen = false;  // the stem ends right before a suffix that starts a syllable (nation: na-tion)
    if (ends("tion") || ends("sion")) {
        w.resize(w.size() - 4);
        tail = {Ph::sh, Ph::ah, Ph::n};
        stemOpen = true;
    } else if (ends("ing")) {
        w.resize(w.size() - 3);
        tail = {Ph::ih, Ph::ng};
    } else if (ends("ed") && is_cons_ch(w[w.size() - 3])) {
        const char c = w[w.size() - 3];
        w.resize(w.size() - 2);
        tail = (c == 't' || c == 'd') ? std::vector<Ph>{Ph::ih, Ph::d} : std::vector<Ph>{Ph::d};
    } else if (ends("es") &&
               (w[w.size() - 3] == 's' || w[w.size() - 3] == 'x' || w[w.size() - 3] == 'z' || w[w.size() - 3] == 'h')) {
        w.resize(w.size() - 2);
        tail = {Ph::ih, Ph::z};
    } else if (ends("le") && is_cons_ch(w[w.size() - 3]) && w[w.size() - 3] != 'l' && w.size() > 3) {
        w.resize(w.size() - 3 + 1);  // keep the consonant: ta-ble
        tail = {Ph::ah, Ph::l};
    } else if (w.size() > 3 && w.back() == 's' && w[w.size() - 2] != 's' && w[w.size() - 2] != 'u' &&
               w[w.size() - 2] != 'i') {
        w.pop_back();
        tail = {Ph::z};
    }

    const std::size_t n = w.size();
    const bool silentE = n >= 3 && w.back() == 'e' && !is_vowel_ch(w[n - 2]) &&
                         std::any_of(w.begin(), w.end() - 1, [](char c) { return is_vowel_ch(c); });
    const std::size_t end = silentE ? n - 1 : n;  // letters read (the silent final e is not)
    int groups = 0;                               // vowel groups of the stem: 1 = a one-syllable word
    for (std::size_t i = 0; i < end; ++i)
        if (is_vowel_ch(w[i]) && (i == 0 || !is_vowel_ch(w[i - 1]))) ++groups;
    if (!tail.empty() && ph_is_vowel(tail.front())) ++groups;

    auto at = [&](std::size_t i) -> char { return i < end ? w[i] : '\0'; };
    auto magic = [&](std::size_t i) { return silentE && i + 2 == n - 1 && is_cons_ch(w[i + 1]); };
    std::vector<Ph> out;
    auto push = [&](Ph p) { out.push_back(p); };
    for (std::size_t i = 0; i < end; ++i) {
        const char c = w[i], a = at(i + 1), b = at(i + 2), pv = i > 0 ? w[i - 1] : '\0';
        const bool last = i + 1 == end;
        switch (c) {
            case 'a':
                if (a == 'i' || a == 'y') {
                    push(Ph::ey);
                    ++i;
                } else if (a == 'u' || a == 'w') {
                    push(Ph::ao);
                    ++i;
                } else if (a == 'l' && b == 'k') {
                    push(Ph::ao);
                    ++i;
                } else if (a == 'l' && b == 'l')
                    push(Ph::ao);
                else if (a == 'r') {
                    push(Ph::aa);
                    push(Ph::r);
                    ++i;
                } else if (magic(i) || (stemOpen && last))
                    push(Ph::ey);
                else
                    push(Ph::ae);
                break;
            case 'e':
                if (a == 'e' || a == 'a') {
                    push(Ph::iy);
                    ++i;
                } else if (a == 'y' || a == 'i') {
                    push(Ph::ey);
                    ++i;
                } else if (a == 'w') {
                    push(Ph::uw);
                    ++i;
                } else if (a == 'r') {
                    push(Ph::er);
                    ++i;
                } else if (magic(i))
                    push(Ph::iy);
                else if (stemOpen && last)
                    push(Ph::iy);
                else
                    push(Ph::eh);
                break;
            case 'i':
                if (a == 'g' && b == 'h') {
                    push(Ph::ay);
                    i += 2;
                } else if (a == 'e') {
                    push(Ph::iy);
                    ++i;
                } else if (a == 'r') {
                    push(Ph::er);
                    ++i;
                } else if ((a == 'n' || a == 'l') && b == 'd')
                    push(Ph::ay);
                else if (magic(i))
                    push(Ph::ay);
                else
                    push(Ph::ih);
                break;
            case 'o':
                if (a == 'o') {
                    push(b == 'k' ? Ph::uh : Ph::uw);
                    ++i;
                } else if (a == 'u' && b == 'g' && at(i + 3) == 'h') {
                    push(Ph::ao);
                    i += 3;
                } else if (a == 'u') {
                    push(Ph::aw);
                    ++i;
                } else if (a == 'w') {
                    push(i + 2 >= end ? Ph::ow : Ph::aw);
                    ++i;
                } else if (a == 'i' || a == 'y') {
                    push(Ph::oy);
                    ++i;
                } else if (a == 'a') {
                    push(Ph::ow);
                    ++i;
                } else if (a == 'r') {
                    push(Ph::ao);
                    push(Ph::r);
                    ++i;
                } else if (magic(i) || (stemOpen && last))
                    push(Ph::ow);
                else if (a == 'l' && b == 'd')
                    push(Ph::ow);
                else
                    push(Ph::aa);
                break;
            case 'u':
                if (a == 'e' || a == 'i') {
                    push(Ph::uw);
                    ++i;
                } else if (a == 'r') {
                    push(Ph::er);
                    ++i;
                } else if (magic(i) || (stemOpen && last))
                    push(Ph::uw);
                else if (a == 'l' && b == 'l')
                    push(Ph::uh);
                else
                    push(Ph::ah);
                break;
            case 'y':
                if (i == 0 && is_vowel_ch(a))
                    push(Ph::y);
                else if (last && !is_vowel_ch(pv))
                    push(groups <= 1 && tail.empty() ? Ph::ay : Ph::iy);
                else if (is_vowel_ch(pv)) {
                    // the y of ay, ey, oy was read with its vowel
                } else
                    push(Ph::ih);
                break;
            case 'b':
                if (!(last && pv == 'm')) push(Ph::b);
                break;
            case 'c':
                if (a == 'h') {
                    push(Ph::ch);
                    ++i;
                } else if (a == 'k') {
                    push(Ph::k);
                    ++i;
                } else if (a == 'e' || a == 'i' || a == 'y')
                    push(Ph::s);
                else if (a != 'c')
                    push(Ph::k);
                break;
            case 'd':
                if (a == 'g') {
                    push(Ph::jh);
                    ++i;
                } else if (a != 'd')
                    push(Ph::d);
                break;
            case 'f':
                if (a != 'f') push(Ph::f);
                break;
            case 'g':
                if (a == 'h') {
                    if (i == 0) {
                        push(Ph::g);
                        ++i;
                    } else
                        ++i;  // night, though: silent
                } else if (a == 'n' && i == 0) {
                    // gnat: the g is silent
                } else if (a == 'e' || a == 'i' || a == 'y')
                    push(Ph::jh);
                else if (a != 'g')
                    push(Ph::g);
                break;
            case 'h': push(Ph::hh); break;
            case 'j': push(Ph::jh); break;
            case 'k':
                if (a == 'n' && i == 0) break;  // knight: silent k
                if (a != 'k') push(Ph::k);
                break;
            case 'l':
                if (a != 'l') push(Ph::l);
                break;
            case 'm':
                if (a != 'm') push(Ph::m);
                break;
            case 'n':
                if (a == 'g') {
                    push(Ph::ng);
                    ++i;
                } else if (a == 'k')
                    push(Ph::ng);
                else if (a != 'n')
                    push(Ph::n);
                break;
            case 'p':
                if (a == 'h') {
                    push(Ph::f);
                    ++i;
                } else if (a != 'p')
                    push(Ph::p);
                break;
            case 'q':
                push(Ph::k);
                if (a == 'u') {
                    push(Ph::w);
                    ++i;
                }
                break;
            case 'r':
                if (a != 'r') push(Ph::r);
                break;
            case 's':
                if (a == 'h') {
                    push(Ph::sh);
                    ++i;
                } else if (a == 's')
                    break;
                else
                    push(is_vowel_ch(pv) && is_vowel_ch(a) ? Ph::z : Ph::s);
                break;
            case 't':
                if (a == 'h') {
                    push(Ph::th);
                    ++i;
                } else if (a == 'c' && b == 'h') {
                    push(Ph::ch);
                    i += 2;
                } else if (a == 'i' && (b == 'a' || b == 'o' || b == 'u')) {
                    push(Ph::sh);
                } else if (a != 't')
                    push(Ph::t);
                break;
            case 'v': push(Ph::v); break;
            case 'w':
                if (a == 'r' && i == 0) break;  // wrong: silent w
                if (a == 'h') {
                    push(Ph::w);
                    ++i;
                    break;
                }
                if (!(is_vowel_ch(pv) && !is_vowel_ch(a))) push(Ph::w);  // the w of aw, ow, ew was read with its vowel
                break;
            case 'x':
                push(Ph::k);
                push(Ph::s);
                break;
            case 'z':
                if (a != 'z') push(Ph::z);
                break;
            default: break;
        }
    }
    out.insert(out.end(), tail.begin(), tail.end());
    return out;
}

// ----------------------------------------------------------------------------------------------------------- syllables --

bool valid_onset_pair(Ph a, Ph b) {
    const bool stop = a == Ph::p || a == Ph::b || a == Ph::t || a == Ph::d || a == Ph::k || a == Ph::g || a == Ph::f ||
                      a == Ph::v || a == Ph::th;
    return stop && (b == Ph::l || b == Ph::r || b == Ph::w || b == Ph::y);
}

}  // namespace

const PhInfo& ph_info(Ph p) { return kTable[std::size_t(std::min(int(p), kPhCount - 1))]; }

std::string phonemes_text(const std::vector<Ph>& phonemes) {
    std::string out;
    for (const Ph p : phonemes) {
        if (!out.empty()) out += ' ';
        out += ph_info(p).name;
    }
    return out;
}

bool g2p_language_from(std::string_view language, G2pLanguage& out) {
    std::string base;
    for (const char c : language) {
        if (c == '-' || c == '_') break;
        base += char(c >= 'A' && c <= 'Z' ? c - 'A' + 'a' : c);
    }
    if (base == "en") {
        out = G2pLanguage::en;
        return true;
    }
    if (base == "es") {
        out = G2pLanguage::es;
        return true;
    }
    out = G2pLanguage::generic;
    return false;
}

std::vector<Ph> word_phonemes(std::string_view word, G2pLanguage language) {
    std::string w;
    for (std::size_t i = 0; i < word.size();) {
        if (const char c = letter_of(next_cp(word, i)); c) w += c;
    }
    return language == G2pLanguage::en ? en_word(std::move(w)) : es_word(w);
}

std::vector<TextSyllable> syllabify(const std::vector<Ph>& phs) {
    std::vector<TextSyllable> out;
    std::vector<std::size_t> nuclei;
    for (std::size_t i = 0; i < phs.size(); ++i)
        if (ph_is_vowel(phs[i])) nuclei.push_back(i);
    if (nuclei.empty()) return out;
    out.resize(nuclei.size());
    std::size_t begin = 0;  // first phoneme not yet given to a syllable
    for (std::size_t s = 0; s < nuclei.size(); ++s) {
        TextSyllable& syl = out[s];
        syl.nucleus = phs[nuclei[s]];
        // What lies between this nucleus and the next (or the end of the word) is split into this coda and the next onset.
        const std::size_t from = nuclei[s] + 1;
        const std::size_t to = s + 1 < nuclei.size() ? nuclei[s + 1] : phs.size();
        std::size_t split = to;  // consonants [from, split) are this coda, [split, to) the next onset
        if (s + 1 < nuclei.size()) {
            const std::size_t count = to - from;
            if (count == 0)
                split = to;
            else if (count == 1)
                split = from;
            else if (valid_onset_pair(phs[to - 2], phs[to - 1]))
                split = to - 2;
            else
                split = to - 1;
        }
        for (std::size_t i = begin; i < nuclei[s]; ++i) syl.onset.push_back(phs[i]);
        for (std::size_t i = from; i < split; ++i) syl.coda.push_back(phs[i]);
        begin = split;
    }
    return out;
}

TextPlan plan_text(std::string_view text, G2pLanguage language) {
    TextPlan plan;
    std::string word;         // the letters of the word being read, as raw UTF-8
    std::vector<Ph> pending;  // consonants of vowel-less words, waiting for a vowel to lean on
    auto add_pause = [&](int level) {
        if (!plan.syllables.empty())
            plan.syllables.back().pauseAfter = std::max(plan.syllables.back().pauseAfter, level);
    };
    auto flush = [&] {
        if (word.empty()) return;
        std::vector<Ph> phs = word_phonemes(word, language);
        word.clear();
        ++plan.words;
        std::vector<TextSyllable> syls = syllabify(phs);
        if (syls.empty()) {
            pending.insert(pending.end(), phs.begin(), phs.end());
            return;
        }
        if (!pending.empty()) {
            syls.front().onset.insert(syls.front().onset.begin(), pending.begin(), pending.end());
            pending.clear();
        }
        for (TextSyllable& s : syls) plan.syllables.push_back(std::move(s));
    };
    for (std::size_t i = 0; i < text.size();) {
        const std::size_t start = i;
        const std::uint32_t cp = next_cp(text, i);
        if (letter_of(cp)) {
            word.append(text.substr(start, i - start));
        } else if (cp == '\'' || cp == 0x2019) {
            // an apostrophe inside a word is dropped (don't = dont); one on its own is nothing
        } else {
            flush();
            if (cp == ',' || cp == ';' || cp == ':' || cp == 0x2014 || cp == 0x2013 || cp == '(' || cp == ')')
                add_pause(1);
            else if (cp == '.' || cp == '!' || cp == '?' || cp == 0x2026 || cp == '\n')
                add_pause(2);
            else if (cp == ' ' || cp == '\t' || cp == '\r' || cp == '-' || cp == '"' || cp == 0xA1 || cp == 0xBF ||
                     cp == 0x201C || cp == 0x201D || cp == '/')
                ;  // separators
            else
                ++plan.skipped;
        }
    }
    flush();
    if (!pending.empty() && !plan.syllables.empty())
        plan.syllables.back().coda.insert(plan.syllables.back().coda.end(), pending.begin(), pending.end());
    return plan;
}

}  // namespace fa::audio_detail
