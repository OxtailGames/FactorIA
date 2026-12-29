#include "fa/tooling/file_document.h"

#include <algorithm>
#include <format>
#include <unordered_map>

#include "fa/core/hash.h"

namespace fa {

namespace {

// How deep `value` goes, counting no further than `most` + 1.
int depth_of(const Json& value, int most) {
    if (!value.is_structured()) return 0;
    if (most <= 0) return 1;
    int deepest = 0;
    for (const Json& item : value) {
        deepest = std::max(deepest, depth_of(item, most - 1));
        if (deepest >= most) break;
    }
    return deepest + 1;
}

bool pointer_tokens(std::string_view path, std::vector<std::string>& out) {
    if (path.empty()) return true;
    if (path.front() != '/') return false;
    std::string token;
    for (std::size_t i = 1; i <= path.size(); ++i) {
        if (i == path.size() || path[i] == '/') {
            out.push_back(std::move(token));
            token.clear();
        } else if (path[i] == '~' && i + 1 < path.size() && (path[i + 1] == '0' || path[i + 1] == '1')) {
            token += path[++i] == '0' ? '~' : '/';
        } else {
            token += path[i];
        }
    }
    return true;
}

// The place in a list of `size` that `token` names; false: none.
bool list_index(const std::string& token, std::size_t size, std::size_t& out) {
    if (token.empty() || token.size() > 9 || (token.size() > 1 && token.front() == '0')) return false;
    std::size_t at = 0;
    for (const char c : token) {
        if (c < '0' || c > '9') return false;
        at = at * 10 + std::size_t(c - '0');
    }
    if (at >= size) return false;
    out = at;
    return true;
}

Json op_of(const char* op, const std::string& path) { return Json{{"op", op}, {"path", path}}; }

// What `value` holds in memory, near enough.
std::size_t held_bytes(const Json& value) {
    std::size_t bytes = sizeof(Json);
    if (value.is_string()) return bytes + sizeof(std::string) + value.get_ref<const std::string&>().size();
    if (value.is_object()) {
        bytes += sizeof(Json::object_t);
        for (auto it = value.begin(); it != value.end(); ++it)
            bytes += sizeof(std::string) + it.key().size() + held_bytes(it.value());
    } else if (value.is_array()) {
        bytes += sizeof(Json::array_t);
        for (const Json& item : value) bytes += held_bytes(item);
    }
    return bytes;
}

std::size_t held_bytes(const DocumentOps& ops) {
    std::size_t bytes = 0;
    for (const std::shared_ptr<const Json>& op : ops) bytes += held_bytes(*op);
    return bytes;
}

const Json* value_at(const Json& doc, std::string_view pointer) {
    std::vector<std::string> tokens;
    if (!pointer_tokens(pointer, tokens)) return nullptr;
    const Json* at = &doc;
    for (const std::string& token : tokens) {
        std::size_t i = 0;
        if (at->is_object()) {
            const auto found = at->find(token);
            if (found == at->end()) return nullptr;
            at = &*found;
        } else if (at->is_array() && list_index(token, at->size(), i)) {
            at = &(*at)[i];
        } else {
            return nullptr;
        }
    }
    return at;
}

// A whole number JavaScript does not hold exactly.
bool beyond_script(const Json& number) {
    constexpr double kExact = 9007199254740992.0;  // 2^53
    return number.is_number_integer() && (number.get<double>() >= kExact || number.get<double>() <= -kExact);
}

// Two different whole numbers in `value` that are one and the same to a script. `seen`: the ones so far.
bool alike_to_script(const Json& value, std::unordered_map<double, const Json*>& seen) {
    if (value.is_structured()) {
        for (const Json& item : value)
            if (alike_to_script(item, seen)) return true;
        return false;
    }
    if (!beyond_script(value)) return false;
    const auto [at, added] = seen.emplace(value.get<double>(), &value);
    return !added && *at->second != value;
}

// `value` came from a script that was given `old`: where the two are the same number to the script, the document's kind
// of number stays. False: a list changed where two numbers are the same to the script, so which one stays is not known.
bool keep_numbers(Json& value, const Json& old, bool inList = false) {
    if (value.is_number() && old.is_number()) {
        if (beyond_script(old) && old.get<double>() == value.get<double>())
            value = old;
        else if (old.is_number_float() && value.is_number_integer())
            value = value.get<double>();
    } else if (value.is_object() && old.is_object()) {
        std::unordered_map<std::string_view, const Json*> was;
        for (auto it = old.begin(); it != old.end(); ++it) was.emplace(it.key(), &it.value());
        for (auto it = value.begin(); it != value.end(); ++it)
            if (const auto found = was.find(it.key());
                found != was.end() && !keep_numbers(it.value(), *found->second, inList))
                return false;
    } else if (value.is_array() && old.is_array()) {
        for (std::size_t i = 0; i < std::min(value.size(), old.size()); ++i)
            if (!keep_numbers(value[i], old[i], true)) return false;
        std::unordered_map<double, const Json*> seen;
        if (!inList && value != old && alike_to_script(old, seen))
            return false;  // the outer list looks at its inner ones
    }
    return true;
}

}  // namespace

std::string apply_document_op(Json& doc, const Json& op, Json& undo) {
    if (!op.is_object()) return "an operation is { op, path, value }";
    const auto kindAt = op.find("op"), pathAt = op.find("path");
    if (kindAt == op.end() || !kindAt->is_string() || pathAt == op.end() || !pathAt->is_string())
        return "an operation has \"op\" (add, replace, remove) and \"path\" (a JSON pointer, \"/waves/0/count\")";
    const std::string& kind = kindAt->get_ref<const std::string&>();
    const std::string& path = pathAt->get_ref<const std::string&>();
    const bool add = kind == "add", remove = kind == "remove";
    if (!add && !remove && kind != "replace") return "\"op\" is add, replace or remove, not \"" + kind + "\"";
    const auto value = op.find("value");
    if (!remove && value == op.end()) return path + ": " + kind + " needs a \"value\"";
    std::vector<std::string> tokens;
    if (!pointer_tokens(path, tokens))
        return "\"" + path + "\" is not a JSON pointer: it starts with \"/\" (\"/waves/0/count\")";
    if (!remove && int(tokens.size()) + depth_of(*value, kMaxDocumentDepth) > kMaxDocumentDepth)
        return std::format("{}: the document would be more than {} levels deep", path, kMaxDocumentDepth);

    if (tokens.empty()) {
        if (remove) return "the whole document cannot be removed: replace it";
        undo = op_of("replace", path);
        undo["value"] = std::move(doc);
        doc = *value;
        return {};
    }
    Json* parent = &doc;
    for (std::size_t i = 0; i + 1 < tokens.size(); ++i) {
        std::size_t at = 0;
        if (parent->is_object() && parent->contains(tokens[i]))
            parent = &(*parent)[tokens[i]];
        else if (parent->is_array() && list_index(tokens[i], parent->size(), at))
            parent = &(*parent)[at];
        else
            return "there is nothing at \"" + path + "\": \"" + tokens[i] + "\" is not there";
    }
    const std::string& last = tokens.back();
    if (parent->is_object()) {
        const auto found = parent->find(last);
        if (found == parent->end()) {
            if (!add) return "there is nothing at \"" + path + "\": use add to put it";
            const auto where = op.find("at");
            auto& object = parent->get_ref<Json::object_t&>();
            if (where != op.end() && where->is_number_unsigned() && where->get<std::uint64_t>() < object.size()) {
                // Back where it was: the keys keep their order.
                const std::size_t at = std::size_t(where->get<std::uint64_t>());
                Json::object_t ordered;
                ordered.reserve(object.size() + 1);
                for (auto& [key, held] : object) {
                    if (ordered.size() == at) ordered.emplace_back(last, *value);
                    ordered.emplace_back(key, std::move(held));
                }
                object = std::move(ordered);
            } else {
                object.emplace_back(last, *value);
            }
            undo = op_of("remove", path);
            return {};
        }
        if (remove) {
            auto& object = parent->get_ref<Json::object_t&>();
            std::size_t at = 0;
            auto there = object.begin();
            while (there != object.end() && there->first != last) ++there, ++at;
            undo = op_of("add", path);
            undo["value"] = std::move(there->second);
            undo["at"] = std::uint64_t(at);
            object.erase(last);
            return {};
        }
        undo = op_of("replace", path);
        undo["value"] = std::move(*found);
        *found = *value;
        return {};
    }
    if (parent->is_array()) {
        auto& list = parent->get_ref<Json::array_t&>();
        std::size_t at = 0;
        if (add) {
            if (last == "-")
                at = list.size();
            else if (!list_index(last, list.size() + 1, at))
                return std::format("\"{}\": the list has {} items: an index from 0 to {}, or \"-\" for the end", path,
                                   list.size(), list.size());
            list.insert(list.begin() + std::ptrdiff_t(at), *value);
            undo = op_of("remove", path.substr(0, path.rfind('/') + 1) + std::to_string(at));
            return {};
        }
        if (!list_index(last, list.size(), at))
            return std::format("there is nothing at \"{}\": the list has {} items", path, list.size());
        if (remove) {
            undo = op_of("add", path);
            undo["value"] = std::move(list[at]);
            list.erase(list.begin() + std::ptrdiff_t(at));
            return {};
        }
        undo = op_of("replace", path);
        undo["value"] = std::move(list[at]);
        list[at] = *value;
        return {};
    }
    return "there is nothing at \"" + path + "\": what holds it is not an object nor a list";
}

Json apply_document_ops(const Json& base, const DocumentOps& ops) {
    Json out = base;
    Json undo;
    for (const std::shared_ptr<const Json>& op : ops) (void)apply_document_op(out, *op, undo);
    return out;
}

ReadDocument read_document(std::string bytes, bool text) {
    ReadDocument out;
    out.hash = sha256_hex(bytes);
    if (bytes.size() > kMaxDocumentBytes) {
        out.problem = std::format("it is larger than {} MB: split it into several files", kMaxDocumentBytes >> 20);
        return out;
    }
    DocumentFormat& f = out.format;
    if (bytes.starts_with("\xEF\xBB\xBF")) {
        f.bom = true;
        bytes.erase(0, 3);
    }
    const std::size_t firstBreak = bytes.find('\n');
    f.crlf = firstBreak != std::string::npos && firstBreak > 0 && bytes[firstBreak - 1] == '\r';
    if (f.crlf) {
        std::size_t to = 0;
        for (std::size_t i = 0; i < bytes.size(); ++i)
            if (bytes[i] != '\r' || i + 1 >= bytes.size() || bytes[i + 1] != '\n') bytes[to++] = bytes[i];
        bytes.resize(to);
    }
    f.newline = !bytes.empty() && bytes.back() == '\n';
    if (text) {
        // A text that is not UTF-8 cannot be given to the script nor written back as it was.
        try {
            (void)Json(bytes).dump();
        } catch (const Json::exception&) {
            out.problem = "it is not UTF-8 text: save it as UTF-8 and open it again";
            return out;
        }
        out.doc = bytes;
        out.base = std::make_shared<const Json>(std::move(bytes));
        return out;
    }
    Json parsed;
    try {
        parsed = Json::parse(bytes);
    } catch (const Json::parse_error& e) {
        const std::size_t end = std::min<std::size_t>(e.byte, bytes.size());
        const auto line = 1 + std::count(bytes.begin(), bytes.begin() + std::ptrdiff_t(end), '\n');
        out.problem =
            std::format("it is not valid JSON (line {}): fix it with a text editor, then it opens here", line);
        return out;
    }
    if (depth_of(parsed, kMaxDocumentDepth) > kMaxDocumentDepth) {
        out.problem = std::format("it is more than {} levels deep", kMaxDocumentDepth);
        return out;
    }
    // The writer whose text is the file's own; with none, one like it.
    std::size_t second = bytes.find('\n');
    if (second == std::string::npos || second + 1 >= bytes.size()) {
        f.indent = -1;
    } else {
        std::size_t i = second + 1;
        f.tabs = bytes[i] == '\t';
        while (i < bytes.size() && bytes[i] == (f.tabs ? '\t' : ' ') && i - second - 1 < 8) ++i;
        const std::size_t width = i - second - 1;
        f.indent = width > 0 ? int(width) : 2;
    }
    if (f.indent == 2 && !f.tabs) {
        const std::string plain = write_document(parsed, f, false);
        f.inlineArrays = true;
        const std::string compact = write_document(parsed, f, false);
        // Put back as the file is read above: without BOM and with "\n".
        const auto same = [&f, &bytes](std::string made) {
            if (f.bom) made.erase(0, 3);
            if (f.crlf) std::erase(made, '\r');
            return made == bytes;
        };
        if (same(plain)) {
            f.inlineArrays = false;
        } else if (!same(compact)) {
            // Neither exactly (a comment of a hand): the one that keeps lists on a line when the file does.
            bool inlined = false;
            for (std::size_t at = bytes.find('['); at != std::string::npos && !inlined; at = bytes.find('[', at + 1))
                inlined =
                    at + 1 < bytes.size() && (bytes[at + 1] == '-' || (bytes[at + 1] >= '0' && bytes[at + 1] <= '9'));
            f.inlineArrays = inlined;
        }
    }
    out.doc = parsed;
    out.base = std::make_shared<const Json>(std::move(parsed));
    return out;
}

std::string write_document(const Json& doc, const DocumentFormat& format, bool text) {
    std::string out;
    if (text) {
        out = doc.is_string() ? doc.get<std::string>() : doc.dump(2);
    } else {
        if (format.indent < 0)
            out = doc.dump(-1, ' ', false, Json::error_handler_t::replace);
        else if (format.inlineArrays)
            out = dump_json(doc, JsonFormat{});
        else
            out = doc.dump(format.indent, format.tabs ? '\t' : ' ', false, Json::error_handler_t::replace);
        while (!out.empty() && out.back() == '\n') out.pop_back();
        if (format.newline) out += '\n';
    }
    if (format.crlf) {
        std::string dos;
        dos.reserve(out.size() + out.size() / 16);
        for (const char c : out) {
            if (c == '\n') dos += '\r';
            dos += c;
        }
        out = std::move(dos);
    }
    if (format.bom) out.insert(0, "\xEF\xBB\xBF");
    return out;
}

void FileDocument::reset(ReadDocument read) {
    doc_ = std::move(read.doc);
    base_ = std::move(read.base);
    if (!base_) base_ = std::make_shared<const Json>(doc_);
    format_ = read.format;
    since_.clear();
    undo_.clear();
    redo_.clear();
    undoBytes_ = 0;
    bottom_ = saved_ = ++ids_;
    ++seq_;
    ++generation_;
}

std::string FileDocument::edit(const Json& ops, std::uint64_t step, const std::string& gesture, DocumentOps* applied,
                               bool fromScript) {
    if (!ops.is_array()) return "the operations are a list: [{ op, path, value }]";
    if (ops.empty()) return {};
    if (ops.size() > kMaxDocumentOps)
        return std::format("more than {} operations at once: replace what they change in one", kMaxDocumentOps);
    DocumentOps forward, backward;
    for (const Json& asked : ops) {
        Json op = asked, undo;
        std::string why;
        if (fromScript && op.is_object() && op.contains("value") && op.contains("path") && op["path"].is_string() &&
            op.value("op", Json()) == "replace")
            if (const Json* old = value_at(doc_, op["path"].get_ref<const std::string&>());
                old && !keep_numbers(op["value"], *old))
                why =
                    op["path"].get_ref<const std::string&>() +
                    ": the list has whole numbers over 2^53 that JavaScript cannot tell apart, so it cannot say which "
                    "ones stay: change or remove one element by its own path, or write those numbers as text";
        if (why.empty()) why = apply_document_op(doc_, op, undo);
        if (!why.empty()) {
            apply(backward, true, nullptr);
            since_.resize(since_.size() - backward.size());  // neither the change nor its way back happened
            return why;
        }
        forward.push_back(std::make_shared<const Json>(std::move(op)));
        backward.push_back(std::make_shared<const Json>(std::move(undo)));
    }
    since_.insert(since_.end(), forward.begin(), forward.end());
    if (applied) applied->insert(applied->end(), forward.begin(), forward.end());
    ++seq_;
    Step* top = undo_.empty() || !redo_.empty() ? nullptr : &undo_.back();
    const bool same = top && !top->sealed && top->id != saved_ &&
                      ((step != 0 && step == top->step) || (!gesture.empty() && gesture == top->gesture));
    drop_redo();
    if (!same) {
        const std::size_t bytes = held_bytes(forward) + held_bytes(backward);
        undoBytes_ += bytes;
        undo_.push_back({std::move(forward), std::move(backward), gesture, step, ++ids_, false, bytes});
        trim();
        return {};
    }
    // A drag writes one place many times: the step keeps what was there first and what is there last.
    const auto replaces = [](const Json& op) { return op.find("op")->get_ref<const std::string&>() == "replace"; };
    if (forward.size() == 1 && !top->forward.empty() && replaces(*forward.front()) && replaces(*top->forward.back()) &&
        *forward.front()->find("path") == *top->forward.back()->find("path")) {
        const std::size_t was = held_bytes(*top->forward.back()), is = held_bytes(*forward.front());
        top->bytes = top->bytes - was + is;
        undoBytes_ = undoBytes_ - was + is;
        top->forward.back() = std::move(forward.front());
    } else {
        const std::size_t more = held_bytes(forward) + held_bytes(backward);
        top->bytes += more;
        undoBytes_ += more;
        top->forward.insert(top->forward.end(), forward.begin(), forward.end());
        top->backward.insert(top->backward.end(), backward.begin(), backward.end());
    }
    top->id = ++ids_;
    trim();
    return {};
}

void FileDocument::drop_redo() {
    for (const Step& step : redo_) undoBytes_ -= step.bytes;
    redo_.clear();
}

void FileDocument::trim() {
    std::size_t first = 0;
    while (undo_.size() - first > 1 &&
           (undo_.size() - first > kMaxDocumentSteps || undoBytes_ > kMaxDocumentUndoBytes)) {
        bottom_ = undo_[first].id;
        undoBytes_ -= undo_[first].bytes;
        ++first;
    }
    undo_.erase(undo_.begin(), undo_.begin() + std::ptrdiff_t(first));
}

void FileDocument::apply(const DocumentOps& ops, bool reverse, DocumentOps* applied) {
    Json undo;
    for (std::size_t i = 0; i < ops.size(); ++i) {
        const std::shared_ptr<const Json>& op = ops[reverse ? ops.size() - 1 - i : i];
        (void)apply_document_op(doc_, *op, undo);
        since_.push_back(op);
        if (applied) applied->push_back(op);
    }
}

void FileDocument::seal() {
    if (!undo_.empty()) undo_.back().sealed = true;
}

bool FileDocument::undo(DocumentOps* applied) {
    if (undo_.empty()) return false;
    Step step = std::move(undo_.back());
    undo_.pop_back();
    apply(step.backward, true, applied);
    step.sealed = true;
    redo_.push_back(std::move(step));
    ++seq_;
    return true;
}

bool FileDocument::redo(DocumentOps* applied) {
    if (redo_.empty()) return false;
    Step step = std::move(redo_.back());
    redo_.pop_back();
    apply(step.forward, false, applied);
    undo_.push_back(std::move(step));
    ++seq_;
    return true;
}

void FileDocument::rebase(std::shared_ptr<const Json> base, std::size_t ops) {
    if (!base || ops > since_.size()) return;
    base_ = std::move(base);
    since_.erase(since_.begin(), since_.begin() + std::ptrdiff_t(ops));
    ++generation_;
}

}  // namespace fa

namespace fa {

const char* document_prelude() {
    // apply() mirrors apply_document_op(); what it does not touch is shared, so ctx.doc of a large file costs what
    // changed. ctx.replace sends only what differs.
    return R"js(
(function (ctx, call) {
  "use strict";
  const isObj = (v) => v !== null && typeof v === "object";
  const own = (o, k) => Object.prototype.hasOwnProperty.call(o, k) && o[k] !== undefined && typeof o[k] !== "function";
  const freeze = (v) => {
    if (isObj(v) && !Object.isFrozen(v)) {
      for (const k of Object.keys(v)) freeze(v[k]);
      Object.freeze(v);
    }
    return v;
  };
  const escape = (k) => String(k).replace(/~/g, "~0").replace(/\//g, "~1");
  const tokens = (p) => (p === "" ? [] : p.slice(1).split("/").map((t) => t.replace(/~1/g, "/").replace(/~0/g, "~")));
  const at = (node, path) => {
    for (const t of tokens(String(path))) {
      if (!isObj(node) || !own(node, t)) return undefined;
      node = node[t];
    }
    return node;
  };
  const put = (node, t, i, op) => {
    if (i === t.length) return freeze(op.value);
    const key = t[i], last = i === t.length - 1;
    if (Array.isArray(node)) {
      const copy = node.slice();
      const n = key === "-" ? copy.length : Number(key);
      if (!last) copy[n] = put(copy[n], t, i + 1, op);
      else if (op.op === "add") copy.splice(n, 0, freeze(op.value));
      else if (op.op === "remove") copy.splice(n, 1);
      else copy[n] = freeze(op.value);
      return Object.freeze(copy);
    }
    const entries = Object.entries(node);
    const n = entries.findIndex((e) => e[0] === key);
    if (!last) entries[n] = [key, put(node[key], t, i + 1, op)];
    else if (op.op === "remove") entries.splice(n, 1);
    else if (n >= 0) entries[n] = [key, freeze(op.value)];
    else entries.splice(op.at === undefined ? entries.length : op.at, 0, [key, freeze(op.value)]);
    return Object.freeze(Object.fromEntries(entries));
  };
  let doc = null;
  const apply = (ops) => {
    for (const op of ops) doc = put(doc, tokens(op.path), 0, op);
  };
  const diff = (a, b, path, out) => {
    if (a === b) return;
    if (Array.isArray(a) && Array.isArray(b)) {
      let start = 0, end = 0;
      while (start < a.length && start < b.length && a[start] === b[start]) start++;
      while (end < a.length - start && end < b.length - start && a[a.length - 1 - end] === b[b.length - 1 - end]) end++;
      const olds = a.length - start - end, news = b.length - start - end;
      if (olds === news) {
        for (let i = start; i < start + olds; i++) diff(a[i], b[i], path + "/" + i, out);
        return;
      }
      for (let i = olds - 1; i >= 0; i--) out.push({ op: "remove", path: path + "/" + (start + i) });
      for (let i = 0; i < news; i++) out.push({ op: "add", path: path + "/" + (start + i), value: b[start + i] });
      return;
    }
    if (isObj(a) && isObj(b) && !Array.isArray(a) && !Array.isArray(b)) {
      const olds = Object.keys(a), news = Object.keys(b).filter((k) => own(b, k));
      const kept = olds.filter((k) => own(b, k));
      // As long as the keys keep their order and the new ones are at the end.
      if (kept.every((k, i) => news[i] === k)) {
        for (const k of olds) if (!own(b, k)) out.push({ op: "remove", path: path + "/" + escape(k) });
        for (const k of kept) diff(a[k], b[k], path + "/" + escape(k), out);
        for (const k of news.slice(kept.length)) out.push({ op: "add", path: path + "/" + escape(k), value: b[k] });
        return;
      }
    }
    out.push({ op: "replace", path, value: b });
  };
  // JSON.stringify writes NaN as null and rounds a large whole number without a word: neither goes into a file. A large
  // number the document already had there goes back as it was.
  const check = (v, old, path) => {
    if (typeof v === "number") {
      if (!Number.isFinite(v)) throw new Error(path + ": " + v + " is not a JSON number: write a finite number, or text");
      if (Number.isInteger(v) && !Number.isSafeInteger(v) && v !== old)
        throw new Error(path + ": " + v + " is a whole number over 2^53, which JavaScript does not hold exactly: " +
          "write a large id as text");
    } else if (isObj(v)) {
      for (const k of Object.keys(v)) check(v[k], isObj(old) && own(old, k) ? old[k] : undefined, path + "/" + escape(k));
    }
  };
  const send = (ops, options) => {
    if (!ops.length) return;
    for (const op of ops) check(op.value, op.op === "replace" ? at(doc, op.path) : undefined, op.path);
    const text = JSON.stringify(ops);
    const done = call("editor.edit", { ops: JSON.parse(text), gesture: String((options && options.gesture) || "") });
    if (done && done.dropped) return;  // somebody else changed it: the document there is arrives next
    apply(JSON.parse(text));
  };
  Object.defineProperty(ctx, "doc", { get: () => doc, enumerable: true });
  ctx.edit = (first, second, third) => {
    if (typeof first !== "string") return send(Array.isArray(first) ? first : [first], second);
    if (second === undefined) return send([{ op: "remove", path: first }], third);
    const there = at(doc, first) !== undefined;
    return send([{ op: there ? "replace" : "add", path: first, value: second }], third);
  };
  ctx.replace = (value, options) => {
    const ops = [];
    diff(doc, value, "", ops);
    send(ops, options);
  };
  return {
    load: (value, ops) => {
      doc = freeze(value);
      apply(ops);
    },
    apply,
  };
})
)js";
}

}  // namespace fa
