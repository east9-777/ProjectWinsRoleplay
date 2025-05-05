/*---------------------------------------------------------------------------------------------
 *  File: General/Garage.pwn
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

#define kMaxVehiclesPerPage 3

static PlayerText:gPMainTDs[MAX_PLAYERS][39];
static PlayerText:gPSlotTDs[MAX_PLAYERS][kMaxVehiclesPerPage][7];

static gPGarageID[MAX_PLAYERS];
static gPVehicleSelectedDBID[MAX_PLAYERS];
static gPPageNumber[MAX_PLAYERS];
static gPPageCurMinID[MAX_PLAYERS];
static gPPageCurMaxID[MAX_PLAYERS];

hook OnPlayerConnect(playerid) {
    gPMainTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPMainTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        Garage_CloseMenu(playerid);

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPMainTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        Garage_CloseMenu(playerid);

    return 1;
}

Garage_OpenMenu(playerid, garageid) {
    gPGarageID[playerid] = garageid;
    gPVehicleSelectedDBID[playerid] = kVehicle_InvalidDBID;
    gPPageNumber[playerid] = 0;
    gPPageCurMinID[playerid] = 0;
    gPPageCurMaxID[playerid] = 0;

    CreateTDs(playerid);

    for (new i; i < sizeof gPMainTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPMainTDs[playerid][i]);

    SelectTextDraw(playerid, COLOUR_WHITE);

    for (new i; i < kMaxVehiclesPerPage; ++i)
        gPSlotTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    LoadPage(playerid, 0, true);
}

PUBLIC:Garage_CloseMenu(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < kMaxVehiclesPerPage; ++i) {
        if (gPSlotTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPSlotTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPSlotTDs[playerid][i][j]);
    }

    for (new i; i < sizeof gPMainTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPMainTDs[playerid][i]);

    gPMainTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
}

static LoadPage(playerid, minID, bool:asc) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "SELECT ID, Model, Fuel, Health, Col1, Col2 FROM Vehicles WHERE Owner=%d AND ID %s %d ORDER BY ID %s LIMIT %d",

        gPlayers[playerid][sPlayer_CharDBID],
        asc ? ">=" : "<=",
        minID,
        asc ? "ASC" : "DESC",
        kMaxVehiclesPerPage
    );

    mysql_tquery(gDBHandle, gQuery, "Garage_OnPageDataLoaded", "ii", playerid, asc);
}

PUBLIC:Garage_OnPageDataLoaded(playerid, bool:asc) {
    new count;
    cache_get_row_count(count);

    if (count < 1)
        return;

    new dbid;
    new model;
    new fuel;
    new Float:health;
    new col1, col2;

    gPPageNumber[playerid] += asc ? 1 : -1;

    for (new i = count - 1; i >= 0; --i) {
        cache_get_value_index_int(i, 0, dbid);
        cache_get_value_index_int(i, 1, model);
        cache_get_value_index_int(i, 2, fuel);
        cache_get_value_index_float(i, 3, health);
        cache_get_value_index_int(i, 4, col1);
        cache_get_value_index_int(i, 5, col2);

        CreateSlotTDs(playerid, i, dbid, model, fuel, health, col1, col2);
    }

    for (new i = count; i < kMaxVehiclesPerPage; ++i) {
        if (gPSlotTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPSlotTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPSlotTDs[playerid][i][j]);

        gPSlotTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }

    if (count > 0) {
        if (asc) {
            cache_get_value_index_int(0, 0, gPPageCurMinID[playerid]);
            cache_get_value_index_int(count - 1, 0, gPPageCurMaxID[playerid]);
        }
        else {
            cache_get_value_index_int(count - 1, 0, gPPageCurMinID[playerid]);
            cache_get_value_index_int(0, 0, gPPageCurMaxID[playerid]);
        }

        Garage_OnSelectVehicle(playerid, count - 1, dbid, model, fuel, health, col1, col2);
    }

    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][38], "%d", gPPageNumber[playerid]);
}

PUBLIC:Garage_OnSelectVehicle(playerid, slotID, dbid, model, fuel, Float:health, col1, col2) {
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][18], 100.0 * health / 1000.0, 3.600);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][18]);

    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][22], 100.0 * fuel / 100.0, 3.600);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][22]);

    PlayerTextDrawHide(playerid, gPMainTDs[playerid][13]);
    PlayerTextDrawSetPreviewModel(playerid, gPMainTDs[playerid][13], model);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPMainTDs[playerid][13], col1, col2);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][13]);

    PlayerTextDrawHide(playerid, gPMainTDs[playerid][14]);
    PlayerTextDrawSetPreviewModel(playerid, gPMainTDs[playerid][14], model);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPMainTDs[playerid][14], col1, col2);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][14]);

    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][11], kVehiclesName[model - 400]);
    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][12], "WINS-%04d", dbid);
    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][19], "%.0f%", health / 10.0);
    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][23], "%d L", fuel);

    gPVehicleSelectedDBID[playerid] = dbid;
}

static OnVehicleLoaded(playerid, vehicleid) {
    if (vehicleid == INVALID_VEHICLE_ID)
        return Notification_Show(playerid, eNotificationKind_Error, "NAO FOI POSSIVEL CARREGAR O VEICULO");

    gVehicles[vehicleid][sVehicle_OwnerID] = playerid;
    gPlayers[playerid][sPlayer_VehiclesSpawnedCount] += 1;

    SetVehicleParamsForPlayer(vehicleid, playerid, false, true);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    Garage_CloseMenu(playerid);

    return 1;
}

PUBLIC:Garage_SpawnVehicle(playerid) {
    if (gPlayers[playerid][sPlayer_VehiclesSpawnedCount] >= 3)
        return Notification_Show(playerid, eNotificationKind_Error, "LIMITE DE VEICULOS SPAWNADOS ATINGIDO");

    new vehicledbid = gPVehicleSelectedDBID[playerid];

    foreach (new vehicleid : Vehicle) {
        if (gVehicles[vehicleid][sVehicle_DBID] != vehicledbid)
            continue;

        return Notification_Show(playerid, eNotificationKind_Error, "VEICULO JA SPAWNADO");
    }

    new const garageid = gPGarageID[playerid];

    Vehicle_LoadFromDB(
        __addressof(OnVehicleLoaded),
        playerid,
        gPVehicleSelectedDBID[playerid],
        gGaragePoints[garageid][sGaragePoint_SpawnX],
        gGaragePoints[garageid][sGaragePoint_SpawnY],
        gGaragePoints[garageid][sGaragePoint_SpawnZ],
        gGaragePoints[garageid][sGaragePoint_SpawnR]
    );

    return 1;
}

PUBLIC:Garage_AdvancePage(playerid, bool:next) {
    if (next)
        LoadPage(playerid, gPPageCurMaxID[playerid] + 1, true);
    else if (gPPageNumber[playerid] > 1)
        LoadPage(playerid, gPPageCurMinID[playerid] - 1, false);
}

static CreateSlotTDs(playerid, slotID, dbid, model, fuel, Float:health, col1, col2) {
    assert slotID < kMaxVehiclesPerPage;

    if (gPSlotTDs[playerid][slotID][0] != INVALID_PLAYER_TEXT_DRAW) {
        PlayerTextDrawHide(playerid, gPSlotTDs[playerid][slotID][3]);
        PlayerTextDrawSetPreviewModel(playerid, gPSlotTDs[playerid][slotID][3], model);
        PlayerTextDrawSetPreviewVehicleColours(playerid, gPSlotTDs[playerid][slotID][3], col1, col2);
        PlayerTextDrawShow(playerid, gPSlotTDs[playerid][slotID][3]);

        PlayerTextDrawHide(playerid, gPSlotTDs[playerid][slotID][4]);
        PlayerTextDrawSetPreviewModel(playerid, gPSlotTDs[playerid][slotID][4], model);
        PlayerTextDrawSetPreviewVehicleColours(playerid, gPSlotTDs[playerid][slotID][4], col1, col2);
        PlayerTextDrawSetClick(playerid, gPSlotTDs[playerid][slotID][4], "Garage_OnSelectVehicle", "iiiifii", slotID, dbid, model, fuel, health, col1, col2);
        PlayerTextDrawShow(playerid, gPSlotTDs[playerid][slotID][4]);

        PlayerTextDrawSetString(playerid, gPSlotTDs[playerid][slotID][5], kVehiclesName[model - 400]);
        PlayerTextDrawSetString(playerid, gPSlotTDs[playerid][slotID][6], "WINS-%04d", dbid);

        return;
    }

    gPSlotTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, 166.600 + 84.7 * slotID, 312.700, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPSlotTDs[playerid][slotID][0], 81.699, 46.099);
    PlayerTextDrawAlignment(playerid, gPSlotTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotTDs[playerid][slotID][0], 242482943);
    PlayerTextDrawSetShadow(playerid, gPSlotTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPSlotTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotTDs[playerid][slotID][0], true);

    gPSlotTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, 167.600 + 84.7 * slotID, 313.800, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPSlotTDs[playerid][slotID][1], 79.900, 44.000);
    PlayerTextDrawAlignment(playerid, gPSlotTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotTDs[playerid][slotID][1], 84943103);
    PlayerTextDrawSetShadow(playerid, gPSlotTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotTDs[playerid][slotID][1], 255);
    PlayerTextDrawFont(playerid, gPSlotTDs[playerid][slotID][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotTDs[playerid][slotID][1], true);

    gPSlotTDs[playerid][slotID][2] = CreatePlayerTextDraw(playerid, 168.199 + 84.7 * slotID, 325.600, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPSlotTDs[playerid][slotID][2], 78.799, 32.099);
    PlayerTextDrawAlignment(playerid, gPSlotTDs[playerid][slotID][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotTDs[playerid][slotID][2], 242482773);
    PlayerTextDrawSetShadow(playerid, gPSlotTDs[playerid][slotID][2], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotTDs[playerid][slotID][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotTDs[playerid][slotID][2], 255);
    PlayerTextDrawFont(playerid, gPSlotTDs[playerid][slotID][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotTDs[playerid][slotID][2], true);

    gPSlotTDs[playerid][slotID][3] = CreatePlayerTextDraw(playerid, 172.000 + 84.7 * slotID, 327.900, "_");
    PlayerTextDrawTextSize(playerid, gPSlotTDs[playerid][slotID][3], 63.099, 34.499);
    PlayerTextDrawAlignment(playerid, gPSlotTDs[playerid][slotID][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotTDs[playerid][slotID][3], 153);
    PlayerTextDrawSetShadow(playerid, gPSlotTDs[playerid][slotID][3], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotTDs[playerid][slotID][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotTDs[playerid][slotID][3], 0);
    PlayerTextDrawFont(playerid, gPSlotTDs[playerid][slotID][3], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPSlotTDs[playerid][slotID][3], false);
    PlayerTextDrawSetPreviewModel(playerid, gPSlotTDs[playerid][slotID][3], model);
    PlayerTextDrawSetPreviewRot(playerid, gPSlotTDs[playerid][slotID][3], 0.000, 0.000, 40.099, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPSlotTDs[playerid][slotID][3], col1, col2);

    gPSlotTDs[playerid][slotID][4] = CreatePlayerTextDraw(playerid, 172.000 + 84.7 * slotID, 299.000, "_");
    PlayerTextDrawTextSize(playerid, gPSlotTDs[playerid][slotID][4], 63.099, 80.499);
    PlayerTextDrawAlignment(playerid, gPSlotTDs[playerid][slotID][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotTDs[playerid][slotID][4], -1);
    PlayerTextDrawSetShadow(playerid, gPSlotTDs[playerid][slotID][4], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotTDs[playerid][slotID][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotTDs[playerid][slotID][4], 0);
    PlayerTextDrawFont(playerid, gPSlotTDs[playerid][slotID][4], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPSlotTDs[playerid][slotID][4], false);
    PlayerTextDrawSetPreviewModel(playerid, gPSlotTDs[playerid][slotID][4], model);
    PlayerTextDrawSetPreviewRot(playerid, gPSlotTDs[playerid][slotID][4], 0.000, 0.000, 40.099, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPSlotTDs[playerid][slotID][4], col1, col2);
    PlayerTextDrawSetSelectable(playerid, gPSlotTDs[playerid][slotID][4], true);
    PlayerTextDrawSetClick(playerid, gPSlotTDs[playerid][slotID][4], "Garage_OnSelectVehicle", "iiiifii", slotID, dbid, model, fuel, health, col1, col2);

    gPSlotTDs[playerid][slotID][5] = CreatePlayerTextDraw(playerid, 172.699 + 84.7 * slotID, 317.500, kVehiclesName[model - 400]);
    PlayerTextDrawLetterSize(playerid, gPSlotTDs[playerid][slotID][5], 0.160, 0.900);
    PlayerTextDrawAlignment(playerid, gPSlotTDs[playerid][slotID][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotTDs[playerid][slotID][5], -1);
    PlayerTextDrawSetShadow(playerid, gPSlotTDs[playerid][slotID][5], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotTDs[playerid][slotID][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotTDs[playerid][slotID][5], 150);
    PlayerTextDrawFont(playerid, gPSlotTDs[playerid][slotID][5], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPSlotTDs[playerid][slotID][5], true);

    gPSlotTDs[playerid][slotID][6] = CreatePlayerTextDraw(playerid, 172.699 + 84.7 * slotID, 325.700, "WINS-%04d", dbid);
    PlayerTextDrawLetterSize(playerid, gPSlotTDs[playerid][slotID][6], 0.129, 0.770);
    PlayerTextDrawAlignment(playerid, gPSlotTDs[playerid][slotID][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotTDs[playerid][slotID][6], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPSlotTDs[playerid][slotID][6], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotTDs[playerid][slotID][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotTDs[playerid][slotID][6], 150);
    PlayerTextDrawFont(playerid, gPSlotTDs[playerid][slotID][6], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPSlotTDs[playerid][slotID][6], true);

    for (new i; i < sizeof gPSlotTDs[][]; ++i)
        PlayerTextDrawShow(playerid, gPSlotTDs[playerid][slotID][i]);
}

#undef kMaxVehiclesPerPage

static CreateTDs(playerid) {
    gPMainTDs[playerid][0] = CreatePlayerTextDraw(playerid, 160.399, 128.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][0], 316.000, 234.000);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][0], 84943103);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][0], true);

    gPMainTDs[playerid][1] = CreatePlayerTextDraw(playerid, 152.798, 119.400, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][1], 17.399, 20.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][1], 84943103);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][1], true);

    gPMainTDs[playerid][2] = CreatePlayerTextDraw(playerid, 466.597, 119.400, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][2], 17.399, 20.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][2], 84943103);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][2], true);

    gPMainTDs[playerid][3] = CreatePlayerTextDraw(playerid, 152.798, 350.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][3], 17.399, 20.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][3], 84943103);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][3], true);

    gPMainTDs[playerid][4] = CreatePlayerTextDraw(playerid, 466.597, 350.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][4], 17.399, 20.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][4], 84943103);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][4], true);

    gPMainTDs[playerid][5] = CreatePlayerTextDraw(playerid, 160.399, 122.597, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][5], 316.000, 245.098);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][5], 84943103);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][5], true);

    gPMainTDs[playerid][6] = CreatePlayerTextDraw(playerid, 155.699, 128.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][6], 325.500, 234.000);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][6], 84943103);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][6], true);

    gPMainTDs[playerid][7] = CreatePlayerTextDraw(playerid, 180.000, 250.697, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][7], 282.000, -127.999);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][7], 67967743);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][7], true);

    gPMainTDs[playerid][8] = CreatePlayerTextDraw(playerid, 167.499, 134.900, "GARAGEM");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][8], 0.329, 1.519);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][8], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][8], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][8], true);

    gPMainTDs[playerid][9] = CreatePlayerTextDraw(playerid, 167.399, 153.699, "Seja bem-vindo(a) garagem publica.");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][9], 0.129, 0.820);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][9], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][9], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][9], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][9], true);

    gPMainTDs[playerid][10] = CreatePlayerTextDraw(playerid, 167.900, 167.800, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][10], 296.100, 1.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][10], 67967743);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][10], true);

    gPMainTDs[playerid][11] = CreatePlayerTextDraw(playerid, 169.199, 178.099, "");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][11], 0.260, 1.330);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][11], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][11], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][11], true);

    gPMainTDs[playerid][12] = CreatePlayerTextDraw(playerid, 169.700, 190.700, "");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][12], 0.129, 0.800);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][12], 1048367615);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][12], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][12], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][12], true);

    gPMainTDs[playerid][13] = CreatePlayerTextDraw(playerid, 171.400, 142.900, "_");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][13], 161.199, 204.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][13], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][13], 0);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][13], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][13], false);
    PlayerTextDrawSetPreviewModel(playerid, gPMainTDs[playerid][13], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPMainTDs[playerid][13], 0.000, 0.000, 40.099, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPMainTDs[playerid][13], 1, 0);

    gPMainTDs[playerid][14] = CreatePlayerTextDraw(playerid, 171.400, 142.900, "_");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][14], 161.199, 204.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][14], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][14], 0);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][14], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][14], false);
    PlayerTextDrawSetPreviewModel(playerid, gPMainTDs[playerid][14], 560);
    PlayerTextDrawSetPreviewRot(playerid, gPMainTDs[playerid][14], 0.000, 0.000, 40.099, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPMainTDs[playerid][14], 1, 0);

    gPMainTDs[playerid][15] = CreatePlayerTextDraw(playerid, 363.199, 178.099, "Informacoes:");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][15], 0.150, 1.040);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][15], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][15], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][15], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][15], true);

    gPMainTDs[playerid][16] = CreatePlayerTextDraw(playerid, 363.199, 194.199, "Lataria");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][16], 0.150, 1.040);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][16], 1048367615);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][16], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][16], true);

    gPMainTDs[playerid][17] = CreatePlayerTextDraw(playerid, 363.500, 209.299, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][17], 100.000, 3.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][17], 67967743);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][17], true);

    gPMainTDs[playerid][18] = CreatePlayerTextDraw(playerid, 363.500, 209.299, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][18], 0.0, 3.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][18], 1048367615);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][18], true);

    gPMainTDs[playerid][19] = CreatePlayerTextDraw(playerid, 464.499, 196.199, "");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][19], 0.129, 0.780);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][19], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][19], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][19], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][19], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][19], true);

    gPMainTDs[playerid][20] = CreatePlayerTextDraw(playerid, 363.199, 219.199, "Gasolina");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][20], 0.150, 1.040);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][20], 1048367615);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][20], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][20], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][20], true);

    gPMainTDs[playerid][21] = CreatePlayerTextDraw(playerid, 363.500, 234.299, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][21], 100.000, 3.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][21], 67967743);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][21], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][21], true);

    gPMainTDs[playerid][22] = CreatePlayerTextDraw(playerid, 363.500, 234.299, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][22], 0.0, 3.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][22], 1048367615);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][22], true);

    gPMainTDs[playerid][23] = CreatePlayerTextDraw(playerid, 464.499, 221.199, "");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][23], 0.129, 0.780);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][23], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][23], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][23], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][23], true);

    gPMainTDs[playerid][24] = CreatePlayerTextDraw(playerid, 376.799, 255.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][24], 76.000, 16.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][24], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][24], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][24], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][24], "Garage_SpawnVehicle");

    gPMainTDs[playerid][25] = CreatePlayerTextDraw(playerid, 366.600, 250.999, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][25], 20.799, 24.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][25], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][25], true);

    gPMainTDs[playerid][26] = CreatePlayerTextDraw(playerid, 442.600, 250.999, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][26], 20.799, 24.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][26], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][26], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][26], true);

    gPMainTDs[playerid][27] = CreatePlayerTextDraw(playerid, 415.000, 258.700, "Retirar");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][27], 0.160, 0.980);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][27], -0.800, 82.900);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][27], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][27], 454761471);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][27], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][27], true);

    gPMainTDs[playerid][28] = CreatePlayerTextDraw(playerid, 376.799, 275.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][28], 76.000, 16.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][28], 51124223);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][28], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][28], true);

    gPMainTDs[playerid][29] = CreatePlayerTextDraw(playerid, 366.600, 270.999, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][29], 20.799, 24.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][29], 51124223);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][29], true);

    gPMainTDs[playerid][30] = CreatePlayerTextDraw(playerid, 442.600, 270.999, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][30], 20.799, 24.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][30], 51124223);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][30], true);

    gPMainTDs[playerid][31] = CreatePlayerTextDraw(playerid, 415.000, 278.700, "Consertar");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][31], 0.160, 0.980);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][31], -0.800, 82.900);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][31], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][31], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][31], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][31], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][31], true);

    gPMainTDs[playerid][32] = CreatePlayerTextDraw(playerid, 457.498, 124.299, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][32], 21.999, 26.499);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][32], 51124223);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][32], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][32], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][32], "Garage_CloseMenu");

    gPMainTDs[playerid][33] = CreatePlayerTextDraw(playerid, 468.600, 133.699, "X");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][33], 0.128, 0.790);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][33], -0.800, 82.900);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][33], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][33], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][33], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][33], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][33], true);

    gPMainTDs[playerid][34] = CreatePlayerTextDraw(playerid, 161.400, 280.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][34], 20.799, 24.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][34], 51124223);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][34], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][34], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][34], "Garage_AdvancePage", "i", 0);

    gPMainTDs[playerid][35] = CreatePlayerTextDraw(playerid, 171.500, 289.400, "<");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][35], 0.129, 0.800);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][35], -0.800, 82.900);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][35], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][35], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][35], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][35], true);

    gPMainTDs[playerid][36] = CreatePlayerTextDraw(playerid, 195.400, 280.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][36], 20.799, 24.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][36], 51124223);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][36], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][36], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][36], "Garage_AdvancePage", "i", 1);

    gPMainTDs[playerid][37] = CreatePlayerTextDraw(playerid, 206.100, 289.400, ">");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][37], 0.129, 0.800);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][37], -0.800, 82.900);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][37], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][37], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][37], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][37], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][37], true);

    gPMainTDs[playerid][38] = CreatePlayerTextDraw(playerid, 188.400, 289.400, "1");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][38], 0.129, 0.800);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][38], -0.800, 82.900);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][38], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][38], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][38], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][38], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][38], true);
}
