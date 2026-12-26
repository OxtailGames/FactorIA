// The Profiler's Network tab (docs/editor/EDITOR_REVIEW.md, "Panels > Profiler"). What it shows is made by
// network_model.h from net.info and net.stats; this file only asks and draws.
#include <algorithm>

#include "editor_internal.h"

namespace fa::editor {

namespace {

constexpr std::size_t kRows = 100;  // of the entity and field tables

void rate_text(double bytesPerSecond) {
    if (bytesPerSecond >= 1024.0)
        ImGui::Text("%.1f KB/s", bytesPerSecond / 1024.0);
    else
        ImGui::Text("%.0f B/s", bytesPerSecond);
}

// The column clicked in the table's header: 0 the name, then bytes per second and bytes since the session started.
void read_sort(int nameColumns, NetSort& sort) {
    ImGuiTableSortSpecs* specs = ImGui::TableGetSortSpecs();
    if (!specs || specs->SpecsCount < 1) return;
    const int column = specs->Specs[0].ColumnIndex;
    sort = column < nameColumns ? NetSort::Name : column == nameColumns ? NetSort::Rate : NetSort::Total;
}

}  // namespace

void Editor::draw_profiler_network(ImGuiTableFlags flags) {
    const std::vector<LinkedDevice> linked = live_host().linked();
    if (netSource_ >= 0 &&
        std::none_of(linked.begin(), linked.end(), [this](const LinkedDevice& d) { return d.id == netSource_; })) {
        netSource_ = -1;  // it went away
        netFeed_.reset();
        netModel_.clear();
    }
    if (!linked.empty()) {
        std::string shown = "This editor's game";
        for (const LinkedDevice& d : linked)
            if (d.id == netSource_) shown = d.name;
        ImGui::SetNextItemWidth(std::min(260.0f, ImGui::GetContentRegionAvail().x));
        if (ImGui::BeginCombo("##netsource", shown.c_str())) {
            int chosen = netSource_;
            if (ImGui::Selectable("This editor's game", netSource_ < 0)) chosen = -1;
            for (const LinkedDevice& d : linked) {
                ImGui::PushID(d.id);
                if (ImGui::Selectable(d.name.c_str(), netSource_ == d.id)) chosen = d.id;
                ImGui::PopID();
            }
            if (chosen != netSource_) {
                netSource_ = chosen;
                netFeed_.reset();
                netModel_.clear();
            }
            ImGui::EndCombo();
        }
        ImGui::SetItemTooltip("Whose session is measured: the game played here, or one linked with project.live");
    }

    netFeed_.tick(
        time_,
        [this](const std::string& command) {
            if (netSource_ >= 0) return live_host().call(netSource_, command, Json::object());
            auto call = std::make_shared<DeviceCall>();
            const CommandResult r = engine_->commands().call(command, Json::object());
            call->started = call->done = true;
            call->ok = r.ok;
            call->result = r.result;
            call->error = r.error;
            return call;
        },
        netModel_);
    // A linked device's numbers come in on their own time: a still editor asks for the frame that takes them.
    if (netSource_ >= 0) wake_in(netFeed_.until_next(time_), "network");
    if (!netFeed_.error().empty()) ImGui::TextColored(kStatusWarn, "%s", netFeed_.error().c_str());

    const std::string role = netModel_.role();
    if (role != "server" && role != "client") {
        ImGui::TextWrapped("No session. A game makes one with net.host or net.join (docs/MULTIPLAYER.md); "
                           "the commands net.info and net.stats answer with the numbers shown here.");
        if (const std::string why = netModel_.disconnected(); !why.empty())
            ImGui::TextWrapped("The last one ended: %s", why.c_str());
        return;
    }

    const NetTotals totals = netModel_.totals();
    ImGui::Text("%s: in %.1f KB/s, out %.1f KB/s", role == "server" ? "Server" : "Client", totals.inPerSecond / 1024.0,
                totals.outPerSecond / 1024.0);
    if (totals.corrections) ImGui::Text("Prediction corrections: %.1f per second", totals.correctionsPerSecond);
    if (totals.rollbacks)
        ImGui::Text("Rollbacks: %.1f per second, stalls: %.1f per second", totals.rollbacksPerSecond,
                    totals.stallsPerSecond);

    const std::vector<NetPeerRow> peers = netModel_.peers();
    if (!peers.empty() &&
        ImGui::BeginTable("##netpeers", 7, flags | ImGuiTableFlags_ScrollX,
                          ImVec2(0, ImGui::GetTextLineHeightWithSpacing() *
                                        (static_cast<float>(std::min<std::size_t>(peers.size(), 8)) + 2.0f)))) {
        ImGui::TableSetupScrollFreeze(1, 1);
        ImGui::TableSetupColumn("peer", ImGuiTableColumnFlags_WidthFixed, 130);
        ImGui::TableSetupColumn("in", ImGuiTableColumnFlags_WidthFixed, 80);
        ImGui::TableSetupColumn("out", ImGuiTableColumnFlags_WidthFixed, 80);
        ImGui::TableSetupColumn("round trip", ImGuiTableColumnFlags_WidthFixed, 80);
        ImGui::TableSetupColumn("loss", ImGuiTableColumnFlags_WidthFixed, 60);
        ImGui::TableSetupColumn("values sent", ImGuiTableColumnFlags_WidthFixed, 90);
        ImGui::TableSetupColumn("path", ImGuiTableColumnFlags_WidthFixed, 80);
        ImGui::TableHeadersRow();
        for (const NetPeerRow& p : peers) {
            ImGui::TableNextRow();
            ImGui::TableSetColumnIndex(0);
            ImGui::TextUnformatted(p.who.c_str());
            ImGui::TableSetColumnIndex(1);
            if (p.connection) rate_text(p.inPerSecond);
            ImGui::TableSetColumnIndex(2);
            if (p.connection) rate_text(p.outPerSecond);
            ImGui::TableSetColumnIndex(3);
            ImGui::Text("%.0f ms", p.rttMs);
            ImGui::TableSetColumnIndex(4);
            if (p.connection) ImGui::Text("%.1f %%", p.lossPercent);
            ImGui::TableSetColumnIndex(5);
            if (role == "server") rate_text(p.statePerSecond);
            ImGui::TableSetColumnIndex(6);
            ImGui::TextUnformatted(p.path.c_str());
        }
        ImGui::EndTable();
    }

    if (ImGui::RadioButton("Entities", !netShowFields_)) netShowFields_ = false;
    ImGui::SetItemTooltip("Bytes of replicated values of each entity. Click one to select it in the Hierarchy");
    if (role == "server") {
        ImGui::SameLine();
        if (ImGui::RadioButton("Fields", netShowFields_)) netShowFields_ = true;
        ImGui::SetItemTooltip("Bytes of each replicated field (the server counts them)");
    }
    const bool fields = netShowFields_ && role == "server";
    const int names = fields ? 2 : 1;
    const ImGuiTableFlags sortable = flags | ImGuiTableFlags_Sortable | ImGuiTableFlags_ScrollY;
    const ImVec2 size(0, std::max(ImGui::GetContentRegionAvail().y, ImGui::GetTextLineHeightWithSpacing() * 6));
    if (!ImGui::BeginTable(fields ? "##netfields" : "##netentities", names + 2, sortable, size)) return;
    ImGui::TableSetupScrollFreeze(0, 1);
    ImGui::TableSetupColumn("entity", ImGuiTableColumnFlags_WidthStretch | ImGuiTableColumnFlags_NoSortDescending);
    if (fields) ImGui::TableSetupColumn("field", ImGuiTableColumnFlags_WidthStretch | ImGuiTableColumnFlags_NoSort);
    const ImGuiTableColumnFlags number = ImGuiTableColumnFlags_WidthFixed | ImGuiTableColumnFlags_NoSortAscending |
                                         ImGuiTableColumnFlags_PreferSortDescending;
    ImGui::TableSetupColumn("per second", number | ImGuiTableColumnFlags_DefaultSort, 90);
    ImGui::TableSetupColumn("bytes", number, 90);
    ImGui::TableHeadersRow();
    read_sort(names, netSort_);

    int row = 0;
    const auto line = [&](const std::string& entity, const std::string* field, double perSecond, std::uint64_t bytes) {
        ImGui::PushID(row++);
        ImGui::TableNextRow();
        ImGui::TableSetColumnIndex(0);
        if (ImGui::Selectable(entity.c_str(), entity == selected_id(), ImGuiSelectableFlags_SpanAllColumns) &&
            engine_->world().find_by_id(entity) != kNullEntity)
            select_id(entity);
        int column = 1;
        if (field) {
            ImGui::TableSetColumnIndex(column++);
            ImGui::TextUnformatted(field->c_str());
        }
        ImGui::TableSetColumnIndex(column++);
        rate_text(perSecond);
        ImGui::TableSetColumnIndex(column);
        ImGui::Text("%llu", static_cast<unsigned long long>(bytes));
        ImGui::PopID();
    };
    if (fields) {
        for (const NetFieldRow& f : netModel_.fields(netSort_, kRows)) line(f.entity, &f.field, f.perSecond, f.bytes);
    } else {
        for (const NetEntityRow& e : netModel_.entities(netSort_, kRows)) line(e.entity, nullptr, e.perSecond, e.bytes);
    }
    ImGui::EndTable();
}

}  // namespace fa::editor
