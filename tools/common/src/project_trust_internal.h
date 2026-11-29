// Private pieces of project_trust.cpp that the tests reach.
#pragma once

#include <optional>
#include <string>

namespace fa::tooling_detail {

// Whether `folder` (a folder name or relative path met while walking a plugin build) is the folder that holds the plugin's main
// library (`libraryFolder`, nullopt when there is none). Folder names compare as the file system does: `Build` and `build` are
// one folder on Windows and macOS.
bool library_folder_matches(const std::optional<std::string>& libraryFolder, const std::string& folder);

}  // namespace fa::tooling_detail
