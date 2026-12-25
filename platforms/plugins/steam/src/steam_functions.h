// The Steamworks "flat" C API functions this plugin calls, declared here by the plugin itself: no Valve header or library
// is part of this repository. steam_loader.cpp looks each one up by name in the Steamworks redistributable at run time
// (steam_api64.dll, libsteam_api.dylib, libsteam_api.so), so the plugin builds anywhere with no SDK. The signatures follow
// steam_api_flat.h of the Steamworks SDK 1.58 to 1.64; `void*` stands for the ISteam* interface pointers, `u64` for
// SteamAPICall_t, SteamLeaderboard_t and CSteamID, `u32` for AppId_t, and the enums are plain ints.
//
// Used as an X-macro: X(name, return type, (parameters)). The test mock (tests/mock_steam_api.cpp) defines every function of
// the lists below, and the compiler checks that its signatures match.
#pragma once

#include <cstdint>

namespace steam_plugin {

using u32 = std::uint32_t;
using u64 = std::uint64_t;
using i32 = std::int32_t;
using i64 = std::int64_t;

struct CallbackMsg;  // steam_types.h

// Functions every supported SDK exports. Missing one = this is not a Steamworks library the plugin can use.
#define STEAM_REQUIRED_FUNCTIONS(X)                                                                                    \
    X(SteamAPI_Shutdown, void, ())                                                                                     \
    X(SteamAPI_GetHSteamPipe, i32, ())                                                                                 \
    X(SteamAPI_ManualDispatch_Init, void, ())                                                                          \
    X(SteamAPI_ManualDispatch_RunFrame, void, (i32))                                                                   \
    X(SteamAPI_ManualDispatch_GetNextCallback, bool, (i32, CallbackMsg*))                                              \
    X(SteamAPI_ManualDispatch_FreeLastCallback, void, (i32))                                                           \
    X(SteamAPI_ManualDispatch_GetAPICallResult, bool, (i32, u64, void*, int, int, bool*))                              \
    /* ISteamUser */                                                                                                   \
    X(SteamAPI_ISteamUser_BLoggedOn, bool, (void*))                                                                    \
    X(SteamAPI_ISteamUser_GetSteamID, u64, (void*))                                                                    \
    /* ISteamFriends */                                                                                                \
    X(SteamAPI_ISteamFriends_GetPersonaName, const char*, (void*))                                                     \
    X(SteamAPI_ISteamFriends_GetFriendPersonaName, const char*, (void*, u64))                                          \
    X(SteamAPI_ISteamFriends_ActivateGameOverlay, void, (void*, const char*))                                          \
    X(SteamAPI_ISteamFriends_ActivateGameOverlayToWebPage, void, (void*, const char*, int))                            \
    X(SteamAPI_ISteamFriends_ActivateGameOverlayToStore, void, (void*, u32, int))                                      \
    X(SteamAPI_ISteamFriends_SetRichPresence, bool, (void*, const char*, const char*))                                 \
    X(SteamAPI_ISteamFriends_ClearRichPresence, void, (void*))                                                         \
    /* ISteamUtils */                                                                                                  \
    X(SteamAPI_ISteamUtils_GetAppID, u32, (void*))                                                                     \
    X(SteamAPI_ISteamUtils_IsOverlayEnabled, bool, (void*))                                                            \
    /* ISteamApps */                                                                                                   \
    X(SteamAPI_ISteamApps_BIsDlcInstalled, bool, (void*, u32))                                                         \
    X(SteamAPI_ISteamApps_GetDLCCount, int, (void*))                                                                   \
    X(SteamAPI_ISteamApps_BGetDLCDataByIndex, bool, (void*, int, u32*, bool*, char*, int))                             \
    X(SteamAPI_ISteamApps_BIsSubscribedApp, bool, (void*, u32))                                                        \
    /* ISteamUserStats */                                                                                              \
    X(SteamAPI_ISteamUserStats_GetStatInt32, bool, (void*, const char*, i32*))                                         \
    X(SteamAPI_ISteamUserStats_GetStatFloat, bool, (void*, const char*, float*))                                       \
    X(SteamAPI_ISteamUserStats_SetStatInt32, bool, (void*, const char*, i32))                                          \
    X(SteamAPI_ISteamUserStats_SetStatFloat, bool, (void*, const char*, float))                                        \
    X(SteamAPI_ISteamUserStats_GetAchievement, bool, (void*, const char*, bool*))                                      \
    X(SteamAPI_ISteamUserStats_SetAchievement, bool, (void*, const char*))                                             \
    X(SteamAPI_ISteamUserStats_StoreStats, bool, (void*))                                                              \
    X(SteamAPI_ISteamUserStats_IndicateAchievementProgress, bool, (void*, const char*, u32, u32))                      \
    X(SteamAPI_ISteamUserStats_ResetAllStats, bool, (void*, bool))                                                     \
    X(SteamAPI_ISteamUserStats_FindOrCreateLeaderboard, u64, (void*, const char*, int, int))                           \
    X(SteamAPI_ISteamUserStats_DownloadLeaderboardEntries, u64, (void*, u64, int, int, int))                           \
    X(SteamAPI_ISteamUserStats_GetDownloadedLeaderboardEntry, bool, (void*, u64, int, void*, i32*, int))               \
    X(SteamAPI_ISteamUserStats_UploadLeaderboardScore, u64, (void*, u64, int, i32, const i32*, int))                   \
    /* ISteamRemoteStorage */                                                                                          \
    X(SteamAPI_ISteamRemoteStorage_FileWrite, bool, (void*, const char*, const void*, i32))                            \
    X(SteamAPI_ISteamRemoteStorage_FileRead, i32, (void*, const char*, void*, i32))                                    \
    X(SteamAPI_ISteamRemoteStorage_GetFileSize, i32, (void*, const char*))                                             \
    X(SteamAPI_ISteamRemoteStorage_GetFileTimestamp, i64, (void*, const char*))                                        \
    X(SteamAPI_ISteamRemoteStorage_FileExists, bool, (void*, const char*))                                             \
    X(SteamAPI_ISteamRemoteStorage_FileDelete, bool, (void*, const char*))                                             \
    X(SteamAPI_ISteamRemoteStorage_GetFileCount, i32, (void*))                                                         \
    X(SteamAPI_ISteamRemoteStorage_GetFileNameAndSize, const char*, (void*, int, i32*))                                \
    X(SteamAPI_ISteamRemoteStorage_IsCloudEnabledForAccount, bool, (void*))                                            \
    X(SteamAPI_ISteamRemoteStorage_IsCloudEnabledForApp, bool, (void*))

// Functions only some SDKs export; the plugin works without them (a null pointer in the table).
//   SteamAPI_InitFlat                 SDK 1.58 and newer. Older libraries export SteamAPI_Init instead.
//   SteamAPI_Init                     the old bool init, used when InitFlat is missing.
//   SteamAPI_IsSteamRunning           only used to word the error when Steam did not start.
//   ISteamUserStats_RequestCurrentStats  SDK 1.60 and older need it before stats work; newer ones sync stats at init.
//   ISteamUtils text input            Steam's own keyboard on a Steam Deck or in Big Picture (SDK 1.53 and newer has the floating one).
//   ISteamRemotePlay                  Remote Play Together guests (SDK 1.49 and newer); all six functions or the service is off.
//   ISteamMatchmaking, the invite dialog, GetLaunchCommandLine  Steam's lobbies for net.lobby.* (lobby.cpp); all of them
//                                     or the "lobbies" service is off.
//   ISteamUser::GetAuthTicketForWebApi  the session ticket a game server verifies (SDK 1.57 and newer): without it the
//                                     "integrity" service is not offered and microtransactions cannot be checked.
//   SteamAPI_RestartAppIfNecessary    starts the game through Steam when it was not started by it (export.steam.appId); without
//                                     it the plugin cannot restart a game, and requireSteam alone still quits when Init fails.
//   ISteamApps::BIsSubscribedFromFamilySharing, BIsSubscribedFromFreeWeekend  how the player owns the game (the "kind" of
//                                     ownership.get): without them the kind is "purchased".
//   ISteamUser::CancelAuthTicket      ends a session ticket the plugin issued (expired, never answered, the oldest of
//                                     64 live ones, or the game exits: not on Windows, where Steam releases them when
//                                     the process ends); without it the ticket lives until the game exits.
#define STEAM_OPTIONAL_FUNCTIONS(X)                                                                                    \
    X(SteamAPI_InitFlat, int, (char*))                                                                                 \
    X(SteamAPI_Init, bool, ())                                                                                         \
    X(SteamAPI_IsSteamRunning, bool, ())                                                                               \
    X(SteamAPI_ISteamUserStats_RequestCurrentStats, bool, (void*))                                                     \
    X(SteamAPI_ISteamUtils_IsSteamRunningOnSteamDeck, bool, (void*))                                                   \
    X(SteamAPI_ISteamUtils_IsSteamInBigPictureMode, bool, (void*))                                                     \
    X(SteamAPI_ISteamUtils_ShowFloatingGamepadTextInput, bool, (void*, int, int, int, int, int))                       \
    X(SteamAPI_ISteamUtils_DismissFloatingGamepadTextInput, bool, (void*))                                             \
    X(SteamAPI_ISteamUtils_ShowGamepadTextInput, bool, (void*, int, int, const char*, u32, const char*))               \
    X(SteamAPI_ISteamUtils_GetEnteredGamepadTextLength, u32, (void*))                                                  \
    X(SteamAPI_ISteamUtils_GetEnteredGamepadTextInput, bool, (void*, char*, u32))                                      \
    /* ISteamRemotePlay: RemotePlaySessionID_t is a u32, ESteamDeviceFormFactor a plain int */                         \
    X(SteamAPI_ISteamRemotePlay_GetSessionCount, u32, (void*))                                                         \
    X(SteamAPI_ISteamRemotePlay_GetSessionID, u32, (void*, int))                                                       \
    X(SteamAPI_ISteamRemotePlay_GetSessionSteamID, u64, (void*, u32))                                                  \
    X(SteamAPI_ISteamRemotePlay_GetSessionClientName, const char*, (void*, u32))                                       \
    X(SteamAPI_ISteamRemotePlay_GetSessionClientFormFactor, int, (void*, u32))                                         \
    X(SteamAPI_ISteamRemotePlay_BGetSessionClientResolution, bool, (void*, u32, int*, int*))                           \
    /* HAuthTicket is a u32; the ticket itself arrives in GetTicketForWebApiResponse_t */                              \
    X(SteamAPI_ISteamUser_GetAuthTicketForWebApi, u32, (void*, const char*))                                           \
    X(SteamAPI_ISteamUser_CancelAuthTicket, void, (void*, u32))                                                        \
    X(SteamAPI_RestartAppIfNecessary, bool, (u32))                                                                     \
    X(SteamAPI_ISteamApps_BIsSubscribedFromFamilySharing, bool, (void*))                                               \
    X(SteamAPI_ISteamApps_BIsSubscribedFromFreeWeekend, bool, (void*))                                                 \
    /* ISteamMatchmaking and what an invitation needs */                                                               \
    X(SteamAPI_ISteamMatchmaking_RequestLobbyList, u64, (void*))                                                       \
    X(SteamAPI_ISteamMatchmaking_AddRequestLobbyListStringFilter, void, (void*, const char*, const char*, int))        \
    X(SteamAPI_ISteamMatchmaking_AddRequestLobbyListFilterSlotsAvailable, void, (void*, int))                          \
    X(SteamAPI_ISteamMatchmaking_AddRequestLobbyListDistanceFilter, void, (void*, int))                                \
    X(SteamAPI_ISteamMatchmaking_AddRequestLobbyListResultCountFilter, void, (void*, int))                             \
    X(SteamAPI_ISteamMatchmaking_GetLobbyByIndex, u64, (void*, int))                                                   \
    X(SteamAPI_ISteamMatchmaking_CreateLobby, u64, (void*, int, int))                                                  \
    X(SteamAPI_ISteamMatchmaking_JoinLobby, u64, (void*, u64))                                                         \
    X(SteamAPI_ISteamMatchmaking_LeaveLobby, void, (void*, u64))                                                       \
    X(SteamAPI_ISteamMatchmaking_InviteUserToLobby, bool, (void*, u64, u64))                                           \
    X(SteamAPI_ISteamMatchmaking_GetNumLobbyMembers, int, (void*, u64))                                                \
    X(SteamAPI_ISteamMatchmaking_GetLobbyMemberByIndex, u64, (void*, u64, int))                                        \
    X(SteamAPI_ISteamMatchmaking_GetLobbyData, const char*, (void*, u64, const char*))                                 \
    X(SteamAPI_ISteamMatchmaking_SetLobbyData, bool, (void*, u64, const char*, const char*))                           \
    X(SteamAPI_ISteamMatchmaking_DeleteLobbyData, bool, (void*, u64, const char*))                                     \
    X(SteamAPI_ISteamMatchmaking_GetLobbyMemberData, const char*, (void*, u64, u64, const char*))                      \
    X(SteamAPI_ISteamMatchmaking_SetLobbyMemberData, void, (void*, u64, const char*, const char*))                     \
    X(SteamAPI_ISteamMatchmaking_SendLobbyChatMsg, bool, (void*, u64, const void*, int))                               \
    X(SteamAPI_ISteamMatchmaking_GetLobbyChatEntry, int, (void*, u64, int, u64*, void*, int, int*))                    \
    X(SteamAPI_ISteamMatchmaking_SetLobbyType, bool, (void*, u64, int))                                                \
    X(SteamAPI_ISteamMatchmaking_SetLobbyJoinable, bool, (void*, u64, bool))                                           \
    X(SteamAPI_ISteamMatchmaking_GetLobbyOwner, u64, (void*, u64))                                                     \
    X(SteamAPI_ISteamMatchmaking_GetLobbyMemberLimit, int, (void*, u64))                                               \
    X(SteamAPI_ISteamFriends_ActivateGameOverlayInviteDialog, void, (void*, u64))                                      \
    X(SteamAPI_ISteamApps_GetLaunchCommandLine, int, (void*, char*, int))

// The interface accessors of the SDK versions the plugin was checked against, newest first. Each interface is looked up
// under its candidates in order; the first the library exports wins. Verified against the headers of SDK 1.58a, 1.59, 1.60,
// 1.62 and 1.64. When none is exported, steam_loader.cpp probes the next kNewerVersionWindow versions above the first
// (newest) name of the interface: a later SDK that bumped an interface (1.65 did ISteamUtils) is used with a warning, since
// the flat functions the plugin calls are resolved by name and stay valid across interface versions.
#define STEAM_ACCESSORS(X)                                                                                             \
    X(user, "ISteamUser", "SteamAPI_SteamUser_v023")                                                                   \
    X(friends, "ISteamFriends", "SteamAPI_SteamFriends_v018", "SteamAPI_SteamFriends_v017")                            \
    X(utils, "ISteamUtils", "SteamAPI_SteamUtils_v010")                                                                \
    X(apps, "ISteamApps", "SteamAPI_SteamApps_v009", "SteamAPI_SteamApps_v008")                                        \
    X(userStats, "ISteamUserStats", "SteamAPI_SteamUserStats_v013", "SteamAPI_SteamUserStats_v012")                    \
    X(remoteStorage, "ISteamRemoteStorage", "SteamAPI_SteamRemoteStorage_v016")

// Interfaces that only some Steam clients give out (the plugin works without them; the field stays null). Same form as above.
#define STEAM_OPTIONAL_ACCESSORS(X)                                                                                    \
    X(remotePlay, "ISteamRemotePlay", "SteamAPI_SteamRemotePlay_v002", "SteamAPI_SteamRemotePlay_v001")                \
    X(matchmaking, "ISteamMatchmaking", "SteamAPI_SteamMatchmaking_v009")

// The Steamworks SDK versions whose flat API this plugin was checked against (the text of the errors and warnings).
inline constexpr const char* kCheckedSdk = "Steamworks SDK 1.58 to 1.64";
inline constexpr const char* kCheckedSdkRange = "1.58 to 1.64";

// How many interface versions above the newest known one are probed for (SteamAPI_SteamUtils_v010 -> v011 to v015).
inline constexpr int kNewerVersionWindow = 5;

}  // namespace steam_plugin
