
#define NO_TAGS
#define STREAMER_REMOVE_TEXT3D_TAG
#define MAX_PLAYERS 32
#define CGEN_MEMORY 32768

#include <open.mp>

// Plugins headers.
#include <streamer>
#include <sscanf2>
#include <samp-precise-timers>
#include <discord-connector>
#include <a_mysql>
#include <Pawn.RakNet>
#include <Pawn.CMD>
#include <mapandreas>
#include <chrono>

// Non-plugins headers.B
#include <DialogPlus>
#include <discord-cmd>
#include <VehiclePartPosition>
#include <YSI\YSI_Data\y_iterate>
#include <YSI\YSI_Coding\y_va>
#include <Stack>
#include <Pool>

// Special cases.
#include <textdraw-streamer>

#define WINS_VERSION_MAJOR 0
#define WINS_VERSION_MINOR 1
#define WINS_VERSION_PATCH 0

#if !defined FINAL
    #warning =======================================================================================
    #warning | GM compilada EXCLUSIVAMENTE para testes, NUNCA deve ser utilizada para lancamentos. |
    #warning =======================================================================================
#endif

main() {}

public OnGameModeInit() {
    MapAndreas_Init(MAP_ANDREAS_MODE_MINIMAL, "scriptfiles/SAmin.hmap");
    SetGameModeText("RP");
    DisableInteriorEnterExits();
    UsePlayerPedAnims();
    EnableStuntBonusForAll(false);
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_OFF);
    SetWeather(0);
    SetWorldTime(8);
    ManualVehicleEngineAndLights();                                                                                                                                                 
    ShowNameTags(false);
    Streamer_SetVisibleItems(STREAMER_TYPE_OBJECT, MAX_OBJECTS);

    return 1;
}

/* -------------------------------------------------------------------------------------------------------------------------------- */

#pragma warning push

// `redundant code: constant expression is zero`
#pragma warning disable 205

#include "source/Definitions.pwn"
#include "source/HighPriorityHooks.pwn"
#include "source/WINS.pwn"

#pragma warning pop

/* -------------------------------------------------------------------------------------------------------------------------------- */
