/*---------------------------------------------------------------------------------------------
 *  File: Player/Character/SpawnLocation.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static PlayerText:gPTDs[MAX_PLAYERS][10];
static PlayerText:gPSlotsTDs[MAX_PLAYERS][4][4];
static gPSlotSelected[MAX_PLAYERS];
static gPSlotLocationID[MAX_PLAYERS];

static
    Float:gPLastPosX[MAX_PLAYERS],
    Float:gPLastPosY[MAX_PLAYERS],
    Float:gPLastPosZ[MAX_PLAYERS],
    Float:gPLastRotZ[MAX_PLAYERS],
    gPLastInt[MAX_PLAYERS],
    gPLastWorld[MAX_PLAYERS]
;

hook OnPlayerLogin(playerid) {
    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    for (new i; i < sizeof gPSlotsTDs[]; ++i)
        gPSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPTDs[playerid][0] == INVALID_PLAYER_TEXT_DRAW)
        return 1;

    SelectTextDraw(playerid, 0x0000FFAA);

    return 1;
}

static SetupSlotsForPlayer(playerid) {
    new slotID;

    CreateSlot(playerid, slotID++, 0, "Ultima_Localizacao", "HUD:radar_saveGame");
    CreateSlot(playerid, slotID++, 1, "Los_Santos", "HUD:radar_WOOZIE");

    if (gPlayers[playerid][sPlayer_HouseID] != kHouse_InvalidID)
        CreateSlot(playerid, slotID++, 2, "Casa", "HUD:radar_propertyR");

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    if (orgID != kOrganisation_InvalidID) {
        if (OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind]))
            CreateSlot(playerid, slotID++, 3, "Organizacao", "HUD:radar_LocoSyndicate");
        else
            CreateSlot(playerid, slotID++, 3, "Corporacao", "HUD:radar_police");
    }
}

SpawnLocation_Show(playerid, Float:x, Float:y, Float:z, Float:rotZ, interior, world) {
    gPLastPosX[playerid] = x;
    gPLastPosY[playerid] = y;
    gPLastPosZ[playerid] = z;
    gPLastRotZ[playerid] = rotZ;
    gPLastInt[playerid] = interior;
    gPLastWorld[playerid] = world;

    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, -52.000, -11.000, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][0], 0.300, 55.528);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], -1);
    PlayerTextDrawUseBox(playerid, gPTDs[playerid][0], true);
    PlayerTextDrawBoxColour(playerid, gPTDs[playerid][0], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 203.000, 80.899, "SPAWN");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][1], 0.328, 1.549);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 202.798, 98.300, "Escolha onde deseja spawnar no servidor.");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][2], 0.128, 0.850);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 202.699, 112.899, "samaps:gtasamapbit1");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 113.199, 131.699);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 315.898, 112.899, "samaps:gtasamapbit2");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 113.199, 131.699);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 202.699, 244.598, "samaps:gtasamapbit3");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 113.199, 131.699);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 315.898, 244.598, "samaps:gtasamapbit4");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 113.199, 131.699);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 202.699, 379.898, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 226.299, 21.999);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][7], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][7], "SpawnLocation_Confirm");

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 315.700, 386.899, "Confirmar");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][8], 0.129, 0.900);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], 0.000, 218.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 377.299, 298.099, "HUD:radar_gangB");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 10.500, 10.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    SetupSlotsForPlayer(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    for (new i; i < sizeof gPSlotsTDs[]; ++i) {
        if (gPSlotsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][i][j]);
    }

    gPSlotSelected[playerid] = -1;
    // gPSlotLocationID[playerid] = -1;

    SpawnLocationSelect(playerid, 0, 0);

    SelectTextDraw(playerid, 0x0000FFAA);
}

static DestroyAllTDsAndCancelSelect(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    for (new i; i < sizeof gPSlotsTDs[]; ++i) {
        if (gPSlotsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPSlotsTDs[playerid][i][j]);
    }

    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
}

static CreateSlot(playerid, slotID, locationID, const name[], const sprite[]) {
    gPSlotsTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, 431.100, 112.798 + slotID * 28.0, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPSlotsTDs[playerid][slotID][0], 110.000, 25.899);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][0], 656877567);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetSelectable(playerid, gPSlotsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetClick(playerid, gPSlotsTDs[playerid][slotID][0], "SpawnLocationSelect", "ii", slotID, locationID);

    gPSlotsTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, 436.699, 120.999 + slotID * 28.0, sprite);
    PlayerTextDrawTextSize(playerid, gPSlotsTDs[playerid][slotID][1], 9.300, 9.400);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][1], -1);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][1], 255);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][1], true);

    gPSlotsTDs[playerid][slotID][2] = CreatePlayerTextDraw(playerid, 452.799, 121.699 + slotID * 28.0, name);
    PlayerTextDrawLetterSize(playerid, gPSlotsTDs[playerid][slotID][2], 0.129, 0.900);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][2], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][2], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][2], 150);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][2], true);

    gPSlotsTDs[playerid][slotID][3] = CreatePlayerTextDraw(playerid, 537.699, 117.798 + slotID * 28.0, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPSlotsTDs[playerid][slotID][3], -1.799, 15.899);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][3], 842150655);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][3], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][3], 255);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][3], true);
}

static SetWaypointPos(playerid, Float:x, Float:y) {
    x = 202.699 - 5.75 + ((x + 3000.0) * 113.199 / 3000.0);
    y = 376.297 - 5.8 - ((y + 3000.0) * 131.699 / 3000.0);

    PlayerTextDrawSetPos(playerid, gPTDs[playerid][9], x, y);
}

PUBLIC:SpawnLocationSelect(playerid, slotID, locationID) {
    switch (locationID) {
        case 0:
            SetWaypointPos(playerid, gPLastPosX[playerid], gPLastPosY[playerid]);

        case 1:
            SetWaypointPos(playerid, 1735.1791, -1269.8937);

        case 2: {
            new houseID = gPlayers[playerid][sPlayer_HouseID];

            SetWaypointPos(
                playerid,
                gHouses[houseID][sHouse_PosX],
                gHouses[houseID][sHouse_PosY]
            );
        }

        case 3: {
            new orgID = gPlayers[playerid][sPlayer_OrgID];

            SetWaypointPos(
                playerid,
                gOrganisations[orgID][sOrganisation_SpawnLocation][0],
                gOrganisations[orgID][sOrganisation_SpawnLocation][1]
            );
        }

        default:
            assert 0; // unreachable
    }

    new prevSlotID = gPSlotSelected[playerid];
    gPSlotSelected[playerid] = slotID;

    if (prevSlotID != -1) {
        PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][prevSlotID][3], 842150655);
        PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][prevSlotID][3]);
    }

    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][3], COLOUR_WINS);
    PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][slotID][3]);

    gPSlotLocationID[playerid] = locationID;
}

PUBLIC:SpawnLocation_Confirm(playerid) {
    TogglePlayerSpectating(playerid, false);
    SetPlayerScore(playerid, gPlayers[playerid][sPlayer_DBID]);
    SetPlayerName(playerid, gPlayers[playerid][sPlayer_CharName]);
    SetSpawnInfo(playerid, NO_TEAM, gPlayers[playerid][sPlayer_Skin], 0.0, 0.0, 0.0, 0.0);
    SpawnPlayer(playerid);
    SetPlayerSkin(playerid, gPlayers[playerid][sPlayer_Skin]);
    SetCameraBehindPlayer(playerid);

    switch (gPSlotLocationID[playerid]) {
        case 0: {
            SetPlayerPos(playerid, gPLastPosX[playerid], gPLastPosY[playerid], gPLastPosZ[playerid]);
            SetPlayerFacingAngle(playerid, gPLastRotZ[playerid]);
            SetPlayerInterior(playerid, gPLastInt[playerid]);
            SetPlayerVirtualWorld(playerid, gPLastWorld[playerid]);

            Streamer_UpdateEx(
                playerid,
                gPLastPosX[playerid], gPLastPosY[playerid], gPLastPosZ[playerid],
                gPLastWorld[playerid], gPLastInt[playerid]
            );
        }

        case 1: {
            SetPlayerPos(playerid, 1735.1791, -1269.8937, 13.5451);
            SetPlayerFacingAngle(playerid, 151.6678);
            SetPlayerInterior(playerid, 0);
            SetPlayerVirtualWorld(playerid, 0);
        }

        case 2: {
            PutPlayerInHouse(playerid, gPlayers[playerid][sPlayer_HouseID]);
        }

        case 3: {
            new orgID = gPlayers[playerid][sPlayer_OrgID];

            SetPlayerPos(
                playerid,
                gOrganisations[orgID][sOrganisation_SpawnLocation][0],
                gOrganisations[orgID][sOrganisation_SpawnLocation][1],
                gOrganisations[orgID][sOrganisation_SpawnLocation][2]
            );

            SetPlayerFacingAngle(
                playerid,
                gOrganisations[orgID][sOrganisation_SpawnLocation][3]
            );

            SetPlayerInterior(playerid, 0);
            SetPlayerVirtualWorld(playerid, 0);
        }

        default:
            assert 0; // unreachable
    }

    DestroyAllTDsAndCancelSelect(playerid);
    CallLocalFunction("OnPlayerCharLoaded", "i", playerid);

    return 1;
}
