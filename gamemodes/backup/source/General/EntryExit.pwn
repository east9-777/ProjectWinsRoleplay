/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static enum sEntryExit {
    sEntryExit_Name[24],

    sEntryExit_EntryWorld,
    sEntryExit_EntryInterior,
    Float:sEntryExit_EntryLocation[4],

    sEntryExit_ExitWorld,
    sEntryExit_ExitInterior,
    Float:sEntryExit_ExitLocation[4]
}

static const kEntryExits[][sEntryExit] = {
    {
        "Agencia de empregos",
        0, 0, { 1310.1656, -1368.5676, 13.5509, 0.0 },
        1, 0, { 1869.0881, -1851.0304, 966.4348, 180.0 }
    },
    {
        "Prefeitura",
        0, 0, { 1481.0471, -1772.3131, 18.7958, 180.0 },
        1, 0, { 1472.7590, -1799.1744, 882.8870, 90.0 }
    },
    {
        "Prefeitura #1",
        1, 0, { 1465.6720, -1809.3610, 882.8870, 0.0 },
        1, 0, { 1465.5962, -1786.0646, 882.8870, 360.0 }
    },
    {
        "Prefeitura #11",
        1, 0, { 1465.6428, -1771.0946, 882.8870, 180.0 },
        1, 0, { 1465.6525, -1829.1571, 882.8870, 180.0 }
    }
};

static Interaction_Entry(playerid, id) {
    SetPlayerInterior(playerid, kEntryExits[id][sEntryExit_ExitInterior]);
    SetPlayerVirtualWorld(playerid, kEntryExits[id][sEntryExit_ExitWorld]);
    SetPlayerPos(
        playerid,
        kEntryExits[id][sEntryExit_ExitLocation][0],
        kEntryExits[id][sEntryExit_ExitLocation][1],
        kEntryExits[id][sEntryExit_ExitLocation][2]
    );
    SetPlayerFacingAngle(playerid, kEntryExits[id][sEntryExit_ExitLocation][3]);
    SetCameraBehindPlayer(playerid);

    Streamer_UpdateEx(
        playerid,
        kEntryExits[id][sEntryExit_ExitLocation][0],
        kEntryExits[id][sEntryExit_ExitLocation][1],
        kEntryExits[id][sEntryExit_ExitLocation][2],
        kEntryExits[id][sEntryExit_ExitWorld],
        kEntryExits[id][sEntryExit_ExitInterior]
    );
}

static Interaction_Exit(playerid, id) {
    SetPlayerInterior(playerid, kEntryExits[id][sEntryExit_EntryInterior]);
    SetPlayerVirtualWorld(playerid, kEntryExits[id][sEntryExit_EntryWorld]);
    SetPlayerPos(
        playerid,
        kEntryExits[id][sEntryExit_EntryLocation][0],
        kEntryExits[id][sEntryExit_EntryLocation][1],
        kEntryExits[id][sEntryExit_EntryLocation][2]
    );
    SetPlayerFacingAngle(playerid, kEntryExits[id][sEntryExit_EntryLocation][3]);
    SetCameraBehindPlayer(playerid);

    Streamer_UpdateEx(
        playerid,
        kEntryExits[id][sEntryExit_EntryLocation][0],
        kEntryExits[id][sEntryExit_EntryLocation][1],
        kEntryExits[id][sEntryExit_EntryLocation][2],
        kEntryExits[id][sEntryExit_EntryWorld],
        kEntryExits[id][sEntryExit_EntryInterior]
    );
}

static OnPlayerApproachEntry(playerid, vehicleid, id) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return 1;

    format(gHugeBuffer, kHugeBufferLength, "Entrar %s", kEntryExits[id][sEntryExit_Name]);
    Interactable_AddToMenu(playerid, true, gHugeBuffer, __addressof(Interaction_Entry), id);

    return 1;
}

static OnPlayerApproachExit(playerid, vehicleid, id) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return 1;

    format(gHugeBuffer, kHugeBufferLength, "Sair %s", kEntryExits[id][sEntryExit_Name]);
    Interactable_AddToMenu(playerid, true, gHugeBuffer, __addressof(Interaction_Exit), id);

    return 1;
}

static Float:Angle_Add(Float:angle, Float:val) {
    angle += val;

    if (angle > 360.0)
        angle -= 360.0;
    else if (angle < 0.0)
        angle += 360.0;

    return angle;
}

hook OnGameModeInit() {
    for (new i; i < sizeof kEntryExits; ++i) {
        new entryLabel = CreateDynamic3DTextLabel(
            "Pressione {909090}[Y]{FFFFFF} para entrar",
            0xFFFFFFFF,
            kEntryExits[i][sEntryExit_EntryLocation][0],
            kEntryExits[i][sEntryExit_EntryLocation][1],
            kEntryExits[i][sEntryExit_EntryLocation][2],
            10.0,
            .worldid = kEntryExits[i][sEntryExit_EntryWorld],
            .interiorid = kEntryExits[i][sEntryExit_EntryInterior]
        );

        new exitLabel = CreateDynamic3DTextLabel(
            "Pressione {909090}[Y]{FFFFFF} para sair",
            0xFFFFFFFF,
            kEntryExits[i][sEntryExit_ExitLocation][0],
            kEntryExits[i][sEntryExit_ExitLocation][1],
            kEntryExits[i][sEntryExit_ExitLocation][2],
            10.0,
            .worldid = kEntryExits[i][sEntryExit_ExitWorld],
            .interiorid = kEntryExits[i][sEntryExit_ExitInterior]
        );

        CreateDynamicObject(
            1318,
            kEntryExits[i][sEntryExit_EntryLocation][0],
            kEntryExits[i][sEntryExit_EntryLocation][1],
            kEntryExits[i][sEntryExit_EntryLocation][2],
            0.0,
            0.0,
            Angle_Add(kEntryExits[i][sEntryExit_EntryLocation][3], -90.0),
            .worldid = kEntryExits[i][sEntryExit_EntryWorld],
            .interiorid = kEntryExits[i][sEntryExit_EntryInterior]
        );

        CreateDynamicObject(
            1318,
            kEntryExits[i][sEntryExit_ExitLocation][0],
            kEntryExits[i][sEntryExit_ExitLocation][1],
            kEntryExits[i][sEntryExit_ExitLocation][2],
            0.0,
            0.0,
            Angle_Add(kEntryExits[i][sEntryExit_ExitLocation][3], -90.0),
            .worldid = kEntryExits[i][sEntryExit_ExitWorld],
            .interiorid = kEntryExits[i][sEntryExit_ExitInterior]
        );

        Interactable_Register(__addressof(OnPlayerApproachEntry), STREAMER_TYPE_3D_TEXT_LABEL, entryLabel, i);
        Interactable_Register(__addressof(OnPlayerApproachExit), STREAMER_TYPE_3D_TEXT_LABEL, exitLabel, i);
    }

    return 1;
}
