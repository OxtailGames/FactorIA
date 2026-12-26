// Windows: ReadDirectoryChangesW on the root, with its subtree. The one handle is opened sharing delete, and nothing below
// the root is held open, so folders can be renamed and deleted while they are watched.
#include "file_watch_native.h"

#if defined(_WIN32)

#include <windows.h>

#include <cstddef>
#include <cstring>
#include <system_error>

#include "fa/core/fs.h"

namespace fa::watch {

namespace {

class DirectoryChanges final : public Notifier {
public:
    ~DirectoryChanges() override {
        if (dir_ != INVALID_HANDLE_VALUE) {
            if (reading_) {
                CancelIoEx(dir_, &overlapped_);
                DWORD got = 0;
                GetOverlappedResult(dir_, &overlapped_, &got, TRUE);  // the buffer is the kernel's until this returns
            }
            CloseHandle(dir_);
        }
        if (io_) CloseHandle(io_);
        if (stop_) CloseHandle(stop_);
    }

    bool open(const std::filesystem::path& root) {
        root_ = root;
        dir_ = CreateFileW(fs::os_path(root).c_str(), FILE_LIST_DIRECTORY,
                           FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr, OPEN_EXISTING,
                           FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OVERLAPPED, nullptr);
        if (dir_ == INVALID_HANDLE_VALUE) return false;  // (before anything else changes GetLastError)
        io_ = CreateEventW(nullptr, TRUE, FALSE, nullptr);
        stop_ = CreateEventW(nullptr, FALSE, FALSE, nullptr);
        return io_ && stop_ && read();
    }

    bool wait(double seconds, std::vector<Dirty>& out) override {
        const HANDLE handles[2] = {io_, stop_};
        const DWORD ms = seconds < 0.0 ? INFINITE : static_cast<DWORD>((seconds < 3600.0 ? seconds : 3600.0) * 1000.0);
        const DWORD which = WaitForMultipleObjects(2, handles, FALSE, ms);
        if (which == WAIT_TIMEOUT || which == WAIT_OBJECT_0 + 1) return true;
        if (which != WAIT_OBJECT_0) return false;
        DWORD got = 0;
        const BOOL ok = GetOverlappedResult(dir_, &overlapped_, &got, FALSE);
        reading_ = false;
        if (!ok && GetLastError() != ERROR_NOTIFY_ENUM_DIR)
            return false;  // the folder was removed, the drive unplugged
        if (!ok || got == 0)
            out.push_back({"", true});  // more changed than the buffer holds
        else
            parse(got, out);
        return read();
    }

    void interrupt() override { SetEvent(stop_); }

    const char* name() const override { return "windows"; }

private:
    bool read() {
        ResetEvent(io_);
        overlapped_ = OVERLAPPED{};
        overlapped_.hEvent = io_;
        const DWORD filter = FILE_NOTIFY_CHANGE_FILE_NAME | FILE_NOTIFY_CHANGE_DIR_NAME |
                             FILE_NOTIFY_CHANGE_LAST_WRITE | FILE_NOTIFY_CHANGE_SIZE | FILE_NOTIFY_CHANGE_CREATION;
        reading_ =
            ReadDirectoryChangesW(dir_, buffer_, sizeof(buffer_), TRUE, filter, nullptr, &overlapped_, nullptr) != 0;
        return reading_;
    }

    void parse(DWORD got, std::vector<Dirty>& out) {
        const auto* bytes = reinterpret_cast<const unsigned char*>(buffer_);
        std::size_t at = 0;
        constexpr std::size_t header = offsetof(FILE_NOTIFY_INFORMATION, FileName);
        while (at + header <= got) {
            DWORD next = 0, action = 0, length = 0;
            std::memcpy(&next, bytes + at + offsetof(FILE_NOTIFY_INFORMATION, NextEntryOffset), sizeof(DWORD));
            std::memcpy(&action, bytes + at + offsetof(FILE_NOTIFY_INFORMATION, Action), sizeof(DWORD));
            std::memcpy(&length, bytes + at + offsetof(FILE_NOTIFY_INFORMATION, FileNameLength), sizeof(DWORD));
            if (at + header + length > got) break;
            std::wstring wide(length / sizeof(wchar_t), L'\0');
            std::memcpy(wide.data(), bytes + at + header, wide.size() * sizeof(wchar_t));
            Dirty d;
            d.path = fs::path_to_utf8(std::filesystem::path(wide));
            // A folder that appears (created, or renamed into place) is scanned whole; one that only says its content
            // changed is not.
            if (action == FILE_ACTION_ADDED || action == FILE_ACTION_RENAMED_NEW_NAME) d.recursive = true;
            d.renamed = action == FILE_ACTION_RENAMED_OLD_NAME || action == FILE_ACTION_RENAMED_NEW_NAME;
            out.push_back(std::move(d));
            if (next == 0) break;
            at += next;
        }
    }

    std::filesystem::path root_;
    HANDLE dir_ = INVALID_HANDLE_VALUE;
    HANDLE io_ = nullptr;
    HANDLE stop_ = nullptr;
    OVERLAPPED overlapped_{};
    bool reading_ = false;
    DWORD buffer_[16 * 1024];  // 64 KB, the most a network share accepts, aligned as the call asks
};

bool network_drive(const std::filesystem::path& root) {
    std::error_code ec;
    const std::filesystem::path full = std::filesystem::absolute(root, ec);
    if (ec) return true;
    const std::wstring text = full.wstring();
    if (text.rfind(L"\\\\", 0) == 0) return true;  // \\server\share
    const std::wstring drive = full.root_path().wstring();
    return GetDriveTypeW(drive.c_str()) == DRIVE_REMOTE;
}

}  // namespace

std::unique_ptr<Notifier> make_notifier(const std::filesystem::path& root, const std::vector<std::string>&,
                                        const std::atomic<bool>&, std::string& why) {
    if (network_drive(root)) {
        why = "it is on a network drive, where another machine's changes are not told";
        return nullptr;
    }
    auto n = std::make_unique<DirectoryChanges>();
    if (!n->open(root)) {
        why = "Windows refused to watch it (error " + std::to_string(GetLastError()) + ")";
        return nullptr;
    }
    return n;
}

}  // namespace fa::watch

#endif
