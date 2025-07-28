/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxColumns 4

static PlayerText:gPBaseTDs[MAX_PLAYERS][38];
static PlayerText:gPColumnsTDs[MAX_PLAYERS][kMaxColumns][10];

static gPOrgID[MAX_PLAYERS];
static gPVehModelSelected[MAX_PLAYERS];

static OnPlayerRequestToOpenGarage(playerid, orgID) {
    if (gPlayers[playerid][sPlayer_OrgID] != orgID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PERTENCE A ESTA CORPORACAO");

    OrganisationGarage_Open(playerid, orgID);

    return 1;
}

OrganisationGarage_OnPlayerApproachIntbl(playerid, vehicleid, orgID) {
    if (vehicleid != INVALID_VEHICLE_ID) {
        if (vehicleid == gPOrgGarageVehID[playerid]) {
            Vehicle_Destroy(vehicleid);
            gPOrgGarageVehID[playerid] = INVALID_VEHICLE_ID;
        }

        return;
    }

    Interactable_AddToMenu(playerid, true, "Abrir garagem", __addressof(OnPlayerRequestToOpenGarage), orgID);
}

hook OnPlayerCharLoaded(playerid) {
    gPBaseTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
    gPOrgGarageVehID[playerid] = INVALID_VEHICLE_ID;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPBaseTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        OrganisationGarage_Close(playerid);

    if (gPOrgGarageVehID[playerid] != INVALID_VEHICLE_ID)
        Vehicle_Destroy(gPOrgGarageVehID[playerid]);

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (gPBaseTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        OrganisationGarage_Close(playerid);

    return 1;
}

OrganisationGarage_Open(playerid, orgID) {
    gPOrgID[playerid] = orgID;
    gPVehModelSelected[playerid] = -1;

    PlayerHud_Hide(playerid);
    CreateBaseTDs(playerid);

    for (new i; i < sizeof gPBaseTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPBaseTDs[playerid][i]);

    for (new i; i < kMaxColumns; ++i)
        gPColumnsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    RenderVehicles(playerid);
    OrganisationGarage_OnClickVeh(playerid, gOrganisations[orgID][sOrganisation_VehicleModels][0]);

    if (gPOrgGarageVehID[playerid] != INVALID_VEHICLE_ID)
        ToggleSaveButton(playerid, true);

    SelectTextDraw(playerid, 0);
}

PUBLIC:OrganisationGarage_Close(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < kMaxColumns; ++i) {
        if (gPColumnsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPColumnsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPColumnsTDs[playerid][i][j]);
    }

    for (new i; i < sizeof gPBaseTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPBaseTDs[playerid][i]);

    PlayerHud_Show(playerid);
}

static RenderVehicles(playerid) {
    new orgID = gPOrgID[playerid];
    new vehModelsCount = gOrganisations[orgID][sOrganisation_VehicleModelsCount];

    new i;

    for (; i < kMaxColumns && i < vehModelsCount; ++i) {
        CreateColumnTDs(playerid, i, gOrganisations[orgID][sOrganisation_VehicleModels][i]);

        for (new j; j < sizeof gPColumnsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPColumnsTDs[playerid][i][j]);
    }

    for (; i < kMaxColumns; ++i) {
        if (gPColumnsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPColumnsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPColumnsTDs[playerid][i][j]);

        gPColumnsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }
}

PUBLIC:OrganisationGarage_OnClickVeh(playerid, vehModel) {
    gPVehModelSelected[playerid] = vehModel;

    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][13], kVehiclesName[vehModel - 400]);
    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][14], kVehicleDescriptions[vehModel - 400]);

    PlayerTextDrawHide(playerid, gPBaseTDs[playerid][15]);
    PlayerTextDrawSetPreviewModel(playerid, gPBaseTDs[playerid][15], vehModel);
    PlayerTextDrawShow(playerid, gPBaseTDs[playerid][15]);

    PlayerTextDrawHide(playerid, gPBaseTDs[playerid][16]);
    PlayerTextDrawSetPreviewModel(playerid, gPBaseTDs[playerid][16], vehModel);
    PlayerTextDrawShow(playerid, gPBaseTDs[playerid][16]);
}

PUBLIC:OrganisationGarage_OnClickRequestVeh(playerid) {
    OrganisationGarage_Close(playerid);

    if (gPOrgGarageVehID[playerid] != INVALID_VEHICLE_ID)
        Vehicle_Destroy(gPOrgGarageVehID[playerid]);

    new orgID = gPOrgID[playerid];

    new vehicleid = Vehicle_CreateTemp(
        gPVehModelSelected[playerid],
        gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][0],
        gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][1],
        gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][2],
        gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][3],
        0,
        0,
        playerid,
        0,
        true
    );

    DisableRemoteVehicleCollsTime(playerid, 30_000);

    SetVehicleParamsForPlayer(vehicleid, playerid, false, true);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    gPOrgGarageVehID[playerid] = vehicleid;
}

PUBLIC:OrganisationGarage_OnClickSaveVeh(playerid) {
    // Safety check.
    if (gPOrgGarageVehID[playerid] == INVALID_VEHICLE_ID)
        return;

    Vehicle_Destroy(gPOrgGarageVehID[playerid]);
    gPOrgGarageVehID[playerid] = INVALID_VEHICLE_ID;

    ToggleSaveButton(playerid, false);
}

static ToggleSaveButton(playerid, bool:enable) {
    new boxColour = enable ? 242482943 : 320613119;

    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][23], enable);

    for (new i = 22; i < 26; ++i) {
        PlayerTextDrawHide(playerid, gPBaseTDs[playerid][i]);
        PlayerTextDrawColour(playerid, gPBaseTDs[playerid][i], boxColour);
        PlayerTextDrawShow(playerid, gPBaseTDs[playerid][i]);
    }

    PlayerTextDrawHide(playerid, gPBaseTDs[playerid][26]);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][26], enable ? -1 : 1567193855);
    PlayerTextDrawShow(playerid, gPBaseTDs[playerid][26]);
}

#undef kMaxColumns

static CreateColumnTDs(playerid, columnIndex, vehModel) {
    gPColumnsTDs[playerid][columnIndex][0] = CreatePlayerTextDraw(playerid, 191.000 + 61.0 * columnIndex, 302.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][0], 53.200, 31.899);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][0], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][0], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][0], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][0], true);
    PlayerTextDrawSetSelectable(playerid, gPColumnsTDs[playerid][columnIndex][0], true);
    PlayerTextDrawSetClick(playerid, gPColumnsTDs[playerid][columnIndex][0], "OrganisationGarage_OnClickVeh", "i", vehModel);

    gPColumnsTDs[playerid][columnIndex][1] = CreatePlayerTextDraw(playerid, 191.000 + 61.0 * columnIndex, 302.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][1], 53.200, 31.899);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][1], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][1], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][1], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][1], true);

    gPColumnsTDs[playerid][columnIndex][2] = CreatePlayerTextDraw(playerid, 187.100 + 61.0 * columnIndex, 297.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][2], 8.900, 11.299);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][2], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][2], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][2], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][2], true);

    gPColumnsTDs[playerid][columnIndex][3] = CreatePlayerTextDraw(playerid, 239.399 + 61.0 * columnIndex, 297.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][3], 8.900, 11.299);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][3], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][3], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][3], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][3], true);

    gPColumnsTDs[playerid][columnIndex][4] = CreatePlayerTextDraw(playerid, 187.100 + 61.0 * columnIndex, 327.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][4], 8.900, 11.299);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][4], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][4], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][4], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][4], true);

    gPColumnsTDs[playerid][columnIndex][5] = CreatePlayerTextDraw(playerid, 239.399 + 61.0 * columnIndex, 327.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][5], 8.900, 11.299);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][5], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][5], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][5], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][5], true);

    gPColumnsTDs[playerid][columnIndex][6] = CreatePlayerTextDraw(playerid, 191.000 + 61.0 * columnIndex, 298.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][6], 52.000, 37.599);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][6], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][6], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][6], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][6], true);

    gPColumnsTDs[playerid][columnIndex][7] = CreatePlayerTextDraw(playerid, 188.599 + 61.0 * columnIndex, 302.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][7], 58.399, 31.899);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][7], 50860287);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][7], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][7], 255);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][7], true);

    gPColumnsTDs[playerid][columnIndex][8] = CreatePlayerTextDraw(playerid, 193.400 + 61.0 * columnIndex, 302.700, kVehiclesName[vehModel - 400]);
    PlayerTextDrawLetterSize(playerid, gPColumnsTDs[playerid][columnIndex][8], 0.129, 0.820);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][8], 1567193855);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][8], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][8], 150);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][8], true);

    gPColumnsTDs[playerid][columnIndex][9] = CreatePlayerTextDraw(playerid, 196.400 + 61.0 * columnIndex, 300.199, "_");
    PlayerTextDrawTextSize(playerid, gPColumnsTDs[playerid][columnIndex][9], 38.000, 40.000);
    PlayerTextDrawAlignment(playerid, gPColumnsTDs[playerid][columnIndex][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPColumnsTDs[playerid][columnIndex][9], -1);
    PlayerTextDrawSetShadow(playerid, gPColumnsTDs[playerid][columnIndex][9], 0);
    PlayerTextDrawSetOutline(playerid, gPColumnsTDs[playerid][columnIndex][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPColumnsTDs[playerid][columnIndex][9], 0);
    PlayerTextDrawFont(playerid, gPColumnsTDs[playerid][columnIndex][9], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPColumnsTDs[playerid][columnIndex][9], false);
    PlayerTextDrawSetPreviewModel(playerid, gPColumnsTDs[playerid][columnIndex][9], vehModel);
    PlayerTextDrawSetPreviewRot(playerid, gPColumnsTDs[playerid][columnIndex][9], 0.000, 0.000, 40.799, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPColumnsTDs[playerid][columnIndex][9], 1, 0);
}

static CreateBaseTDs(playerid) {
    gPBaseTDs[playerid][0] = CreatePlayerTextDraw(playerid, 189.000, 138.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][0], 245.000, 201.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][0], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][0], true);

    gPBaseTDs[playerid][1] = CreatePlayerTextDraw(playerid, 180.300, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][1], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][1], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][1], true);

    gPBaseTDs[playerid][2] = CreatePlayerTextDraw(playerid, 424.100, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][2], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][2], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][2], true);

    gPBaseTDs[playerid][3] = CreatePlayerTextDraw(playerid, 180.300, 325.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][3], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][3], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][3], true);

    gPBaseTDs[playerid][4] = CreatePlayerTextDraw(playerid, 424.100, 325.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][4], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][4], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][4], true);

    gPBaseTDs[playerid][5] = CreatePlayerTextDraw(playerid, 188.598, 133.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][5], 243.699, 210.098);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][5], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][5], true);

    gPBaseTDs[playerid][6] = CreatePlayerTextDraw(playerid, 183.100, 138.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][6], 254.799, 199.598);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][6], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][6], true);

    gPBaseTDs[playerid][7] = CreatePlayerTextDraw(playerid, 180.300, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][7], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][7], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][7], true);

    gPBaseTDs[playerid][8] = CreatePlayerTextDraw(playerid, 424.100, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][8], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][8], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][8], true);

    gPBaseTDs[playerid][9] = CreatePlayerTextDraw(playerid, 188.598, 133.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][9], 243.699, 29.098);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][9], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][9], true);

    gPBaseTDs[playerid][10] = CreatePlayerTextDraw(playerid, 183.100, 138.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][10], 254.799, 23.797);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][10], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][10], true);

    gPBaseTDs[playerid][11] = CreatePlayerTextDraw(playerid, 189.699, 139.000, "GARAGEM POLICIAL");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][11], 0.187, 1.090);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][11], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][11], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][11], true);

    gPBaseTDs[playerid][12] = CreatePlayerTextDraw(playerid, 190.298, 149.100, "Escolha sua viatura abaixo.");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][12], 0.140, 0.768);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][12], 320613119);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][12], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][12], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][12], true);

    gPBaseTDs[playerid][13] = CreatePlayerTextDraw(playerid, 193.400, 174.700, "");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][13], 0.210, 1.090);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][13], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][13], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][13], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][13], true);

    gPBaseTDs[playerid][14] = CreatePlayerTextDraw(playerid, 194.400, 185.800, "");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][14], 0.129, 0.760);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][14], 320613119);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][14], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][14], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][14], true);

    gPBaseTDs[playerid][15] = CreatePlayerTextDraw(playerid, 195.699, 216.000, "_");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][15], 109.399, 67.599);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][15], 43);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][15], 0);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][15], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][15], false);
    PlayerTextDrawSetPreviewModel(playerid, gPBaseTDs[playerid][15], 490);
    PlayerTextDrawSetPreviewRot(playerid, gPBaseTDs[playerid][15], 0.000, 0.000, 35.099, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPBaseTDs[playerid][15], 1, 0);

    gPBaseTDs[playerid][16] = CreatePlayerTextDraw(playerid, 195.699, 184.000, "_");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][16], 109.399, 111.599);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][16], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][16], 0);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][16], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][16], false);
    PlayerTextDrawSetPreviewModel(playerid, gPBaseTDs[playerid][16], 490);
    PlayerTextDrawSetPreviewRot(playerid, gPBaseTDs[playerid][16], 0.000, 0.000, 35.099, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPBaseTDs[playerid][16], 1, 0);

    gPBaseTDs[playerid][17] = CreatePlayerTextDraw(playerid, 356.000, 234.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][17], 18.300, 23.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][17], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][17], true);

    gPBaseTDs[playerid][18] = CreatePlayerTextDraw(playerid, 364.599, 237.400, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][18], 49.700, 16.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][18], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][18], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][18], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][18], "OrganisationGarage_OnClickRequestVeh");

    gPBaseTDs[playerid][19] = CreatePlayerTextDraw(playerid, 364.599, 237.400, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][19], 49.700, 16.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][19], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][19], true);

    gPBaseTDs[playerid][20] = CreatePlayerTextDraw(playerid, 404.999, 234.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][20], 18.300, 23.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][20], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][20], true);

    gPBaseTDs[playerid][21] = CreatePlayerTextDraw(playerid, 389.900, 241.499, "SOLICITAR");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][21], 0.140, 0.880);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][21], 7.000, 54.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][21], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][21], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][21], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][21], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][21], true);

    gPBaseTDs[playerid][22] = CreatePlayerTextDraw(playerid, 356.000, 256.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][22], 18.300, 23.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][22], 320613119);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][22], true);

    gPBaseTDs[playerid][23] = CreatePlayerTextDraw(playerid, 364.599, 259.400, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][23], 49.700, 16.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][23], 320613119);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][23], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][23], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][23], "OrganisationGarage_OnClickSaveVeh");

    gPBaseTDs[playerid][24] = CreatePlayerTextDraw(playerid, 364.599, 259.400, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][24], 49.700, 16.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][24], 320613119);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][24], true);

    gPBaseTDs[playerid][25] = CreatePlayerTextDraw(playerid, 404.999, 256.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][25], 18.300, 23.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][25], 320613119);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][25], true);

    gPBaseTDs[playerid][26] = CreatePlayerTextDraw(playerid, 389.900, 263.400, "GUARDAR");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][26], 0.140, 0.880);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][26], 7.000, 54.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][26], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][26], 1567193855);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][26], true);

    gPBaseTDs[playerid][27] = CreatePlayerTextDraw(playerid, 418.898, 141.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][27], 12.696, 13.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][27], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][27], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][27], true);

    gPBaseTDs[playerid][28] = CreatePlayerTextDraw(playerid, 425.799, 136.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][28], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][28], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][28], true);

    gPBaseTDs[playerid][29] = CreatePlayerTextDraw(playerid, 414.898, 136.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][29], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][29], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][29], true);

    gPBaseTDs[playerid][30] = CreatePlayerTextDraw(playerid, 414.898, 148.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][30], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][30], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][30], true);

    gPBaseTDs[playerid][31] = CreatePlayerTextDraw(playerid, 425.799, 148.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][31], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][31], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][31], true);

    gPBaseTDs[playerid][32] = CreatePlayerTextDraw(playerid, 418.898, 137.996, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][32], 12.696, 19.798);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][32], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][32], true);

    gPBaseTDs[playerid][33] = CreatePlayerTextDraw(playerid, 416.398, 141.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][33], 17.496, 13.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][33], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][33], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][33], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][33], "OrganisationGarage_Close");

    gPBaseTDs[playerid][34] = CreatePlayerTextDraw(playerid, 416.398, 141.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][34], 17.496, 13.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][34], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][34], true);

    gPBaseTDs[playerid][35] = CreatePlayerTextDraw(playerid, 420.696, 141.996, "<");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][35], 0.200, 1.228);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][35], 6.498, 110.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][35], -1455669505);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][35], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][35], true);

    gPBaseTDs[playerid][36] = CreatePlayerTextDraw(playerid, 421.799, 147.597, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][36], 7.296, 0.898);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][36], -1455669505);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][36], true);

    gPBaseTDs[playerid][37] = CreatePlayerTextDraw(playerid, 179.697, 234.998, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][37], 246.000, 108.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][37], -241);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][37], true);
}
