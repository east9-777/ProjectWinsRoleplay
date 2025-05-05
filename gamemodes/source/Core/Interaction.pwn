/*---------------------------------------------------------------------------------------------
 *  File: Core/Interaction.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxInteractablesInMenu 5

static Text:gMenuBackgroundTDs[6];
static PlayerText:gPMenuSlotsTDs[MAX_PLAYERS][kMaxInteractablesInMenu][2];

static gPMenuThreshold[MAX_PLAYERS];
static gPMenuInteractablesCallback[MAX_PLAYERS][kMaxInteractablesInMenu];
static gPMenuInteractablesUserData[MAX_PLAYERS][kMaxInteractablesInMenu];
static gPMenuInteractablesCount[MAX_PLAYERS];

hook OnGameModeInit() {
    gMenuBackgroundTDs[0] = TextDrawCreate(346.100, 178.000, "LD_SPAC:white");
    TextDrawTextSize(gMenuBackgroundTDs[0], 64.000, 20.599);
    TextDrawAlignment(gMenuBackgroundTDs[0], TEXT_DRAW_ALIGN_LEFT);
    TextDrawColour(gMenuBackgroundTDs[0], 252711423);
    TextDrawSetShadow(gMenuBackgroundTDs[0], 0);
    TextDrawSetOutline(gMenuBackgroundTDs[0], 0);
    TextDrawBackgroundColour(gMenuBackgroundTDs[0], 255);
    TextDrawFont(gMenuBackgroundTDs[0], TEXT_DRAW_FONT_SPRITE_DRAW);
    TextDrawSetProportional(gMenuBackgroundTDs[0], true);

    gMenuBackgroundTDs[1] = TextDrawCreate(340.000, 171.000, "LD_BEAT:chit");
    TextDrawTextSize(gMenuBackgroundTDs[1], 13.699, 16.100);
    TextDrawAlignment(gMenuBackgroundTDs[1], TEXT_DRAW_ALIGN_LEFT);
    TextDrawColour(gMenuBackgroundTDs[1], 252711423);
    TextDrawSetShadow(gMenuBackgroundTDs[1], 0);
    TextDrawSetOutline(gMenuBackgroundTDs[1], 0);
    TextDrawBackgroundColour(gMenuBackgroundTDs[1], 255);
    TextDrawFont(gMenuBackgroundTDs[1], TEXT_DRAW_FONT_SPRITE_DRAW);
    TextDrawSetProportional(gMenuBackgroundTDs[1], true);

    gMenuBackgroundTDs[2] = TextDrawCreate(411.599, 171.000, "LD_BEAT:chit");
    TextDrawTextSize(gMenuBackgroundTDs[2], 13.699, 16.100);
    TextDrawAlignment(gMenuBackgroundTDs[2], TEXT_DRAW_ALIGN_LEFT);
    TextDrawColour(gMenuBackgroundTDs[2], 252711423);
    TextDrawSetShadow(gMenuBackgroundTDs[2], 0);
    TextDrawSetOutline(gMenuBackgroundTDs[2], 0);
    TextDrawBackgroundColour(gMenuBackgroundTDs[2], 255);
    TextDrawFont(gMenuBackgroundTDs[2], TEXT_DRAW_FONT_SPRITE_DRAW);
    TextDrawSetProportional(gMenuBackgroundTDs[2], true);

    gMenuBackgroundTDs[3] = TextDrawCreate(346.100, 173.700, "LD_SPAC:white");
    TextDrawTextSize(gMenuBackgroundTDs[3], 73.000, 20.599);
    TextDrawAlignment(gMenuBackgroundTDs[3], TEXT_DRAW_ALIGN_LEFT);
    TextDrawColour(gMenuBackgroundTDs[3], 252711423);
    TextDrawSetShadow(gMenuBackgroundTDs[3], 0);
    TextDrawSetOutline(gMenuBackgroundTDs[3], 0);
    TextDrawBackgroundColour(gMenuBackgroundTDs[3], 255);
    TextDrawFont(gMenuBackgroundTDs[3], TEXT_DRAW_FONT_SPRITE_DRAW);
    TextDrawSetProportional(gMenuBackgroundTDs[3], true);

    gMenuBackgroundTDs[4] = TextDrawCreate(342.399, 178.000, "LD_SPAC:white");
    TextDrawTextSize(gMenuBackgroundTDs[4], 80.799, 20.599);
    TextDrawAlignment(gMenuBackgroundTDs[4], TEXT_DRAW_ALIGN_LEFT);
    TextDrawColour(gMenuBackgroundTDs[4], 252711423);
    TextDrawSetShadow(gMenuBackgroundTDs[4], 0);
    TextDrawSetOutline(gMenuBackgroundTDs[4], 0);
    TextDrawBackgroundColour(gMenuBackgroundTDs[4], 255);
    TextDrawFont(gMenuBackgroundTDs[4], TEXT_DRAW_FONT_SPRITE_DRAW);
    TextDrawSetProportional(gMenuBackgroundTDs[4], true);

    gMenuBackgroundTDs[5] = TextDrawCreate(382.600, 182.000, "INTERACAO");
    TextDrawLetterSize(gMenuBackgroundTDs[5], 0.150, 0.830);
    TextDrawTextSize(gMenuBackgroundTDs[5], -0.800, 76.800);
    TextDrawAlignment(gMenuBackgroundTDs[5], TEXT_DRAW_ALIGN_CENTER);
    TextDrawColour(gMenuBackgroundTDs[5], -1313754625);
    TextDrawSetShadow(gMenuBackgroundTDs[5], 0);
    TextDrawSetOutline(gMenuBackgroundTDs[5], 0);
    TextDrawBackgroundColour(gMenuBackgroundTDs[5], 150);
    TextDrawFont(gMenuBackgroundTDs[5], TEXT_DRAW_FONT_1);
    TextDrawSetProportional(gMenuBackgroundTDs[5], true);

    return 1;
}

static CreateMenuSlotTDs(playerid, slotID, const name[], callback, userData) {
    gPMenuSlotsTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, 342.100, 200.000 + slotID * 20.0, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMenuSlotsTDs[playerid][slotID][0], 81.299, 19.099);
    PlayerTextDrawAlignment(playerid, gPMenuSlotsTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMenuSlotsTDs[playerid][slotID][0], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMenuSlotsTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPMenuSlotsTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMenuSlotsTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPMenuSlotsTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMenuSlotsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetSelectable(playerid, gPMenuSlotsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetClick(playerid, gPMenuSlotsTDs[playerid][slotID][0], "Interactable_OnInteract", "ii", callback, userData);

    gPMenuSlotsTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, 382.900, 205.799 + slotID * 20.0, name);
    PlayerTextDrawLetterSize(playerid, gPMenuSlotsTDs[playerid][slotID][1], 0.129, 0.810);
    PlayerTextDrawTextSize(playerid, gPMenuSlotsTDs[playerid][slotID][1], -0.800, 77.100);
    PlayerTextDrawAlignment(playerid, gPMenuSlotsTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMenuSlotsTDs[playerid][slotID][1], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMenuSlotsTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPMenuSlotsTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMenuSlotsTDs[playerid][slotID][1], 150);
    PlayerTextDrawFont(playerid, gPMenuSlotsTDs[playerid][slotID][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMenuSlotsTDs[playerid][slotID][1], true);
}

Interactable_Register(onApproach, streamerType, STREAMER_ALL_TAGS:id, userData) {
    Streamer_SetIntData(streamerType, id, E_STREAMER_CUSTOM(5), onApproach);
    Streamer_SetIntData(streamerType, id, E_STREAMER_CUSTOM(7), userData);
}

PUBLIC:Interactable_OnInteract(playerid, callback, userData) {
    if (IsTextDrawVisibleForPlayer(playerid, gMenuBackgroundTDs[0]))
        HideMenu(playerid);

    return __emit(
        PUSH.S userData,
        PUSH.S playerid,
        PUSH.C 8,
        DYN_CALL_S(callback)
    );
}

static Interactable_OnApproach(playerid, vehicleid, callback, userData) {
    return __emit(
        PUSH.S userData,
        PUSH.S vehicleid,
        PUSH.S playerid,
        PUSH.C 12,
        DYN_CALL_S(callback)
    );
}

static ShowMenu(playerid) {
    for (new i; i < sizeof gMenuBackgroundTDs; ++i)
        TextDrawShowForPlayer(playerid, gMenuBackgroundTDs[i]);

    for (new i; i < gPMenuInteractablesCount[playerid]; ++i) {
        for (new j; j < sizeof gPMenuSlotsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPMenuSlotsTDs[playerid][i][j]);
    }

    SelectTextDraw(playerid, -1313754625);
}

static HideMenu(playerid) {
    CancelSelectTextDraw(playerid);               

    for (new i; i < sizeof gMenuBackgroundTDs; ++i)
        TextDrawHideForPlayer(playerid, gMenuBackgroundTDs[i]);

    for (new i; i < gPMenuInteractablesCount[playerid]; ++i) {
        if (i >= gPMenuThreshold[playerid]) {
            for (new j; j < sizeof gPMenuSlotsTDs[][]; ++j)
                PlayerTextDrawDestroy(playerid, gPMenuSlotsTDs[playerid][i][j]);
        }
        else {
            for (new j; j < sizeof gPMenuSlotsTDs[][]; ++j)
                PlayerTextDrawHide(playerid, gPMenuSlotsTDs[playerid][i][j]);
        }
    }

    gPMenuInteractablesCount[playerid] = gPMenuThreshold[playerid];
}

stock Interactable_AddToMenu(playerid, bool:tmp, const name[], callback, userData) {
    if (gPMenuInteractablesCount[playerid] >= kMaxInteractablesInMenu)
        return 0;

    if (!tmp) {
        assert gPMenuInteractablesCount[playerid] == gPMenuThreshold[playerid];
        ++gPMenuThreshold[playerid];
    }

    new slotID = gPMenuInteractablesCount[playerid];
    ++gPMenuInteractablesCount[playerid];

    gPMenuInteractablesCallback[playerid][slotID] = callback;
    gPMenuInteractablesUserData[playerid][slotID] = userData;

    CreateMenuSlotTDs(playerid, slotID, name, callback, userData);

    return 1;
}

stock Interactable_RemoveFromMenu(playerid, callback) {
    assert gPMenuInteractablesCount[playerid] == gPMenuThreshold[playerid];

    new slotID = 0xFFFFFFFF;

    for (new i; i < gPMenuThreshold[playerid]; ++i) {
        if (gPMenuInteractablesCallback[playerid][i] == callback) {
            slotID = i;
            break;
        }
    }

    if (slotID == 0xFFFFFFFF)
        return 0;

    --gPMenuThreshold[playerid];
    --gPMenuInteractablesCount[playerid];

    for (new i = slotID; i < gPMenuThreshold[playerid]; ++i) {
        gPMenuInteractablesCallback[playerid][i] = gPMenuInteractablesCallback[playerid][i + 1];
        gPMenuInteractablesUserData[playerid][i] = gPMenuInteractablesUserData[playerid][i + 1];

        for (new j; j < sizeof gPMenuSlotsTDs[][]; ++j)
            gPMenuSlotsTDs[playerid][i][j] = gPMenuSlotsTDs[playerid][i + 1][j];
    }

    return 1;
}

static FindNearestInteractables(
    playerid,
    vehicleid,
    Float:x, Float:y, Float:z,
    Float:range,
    worldid,
    streamerType
) {
    static items[32];

    if (gPMenuInteractablesCount[playerid] >= kMaxInteractablesInMenu)
        return;

    new itemsCount = Streamer_GetNearbyItems(x, y, z, streamerType, items, sizeof items, range, worldid);

    // `Streamer_GetNearbyItems` returns the number of found items **not limited by the maxitems argument**.
    // https://github.com/samp-incognito/samp-streamer-plugin/wiki/Natives-(Miscellaneous)#streamer_getnearbyitemsfloatx-floaty-floatz-type-items-maxitems--sizeof-items-floatrange--3000-worldid---1
    if (itemsCount > sizeof items)
        itemsCount = sizeof items;

    for (new i; i < itemsCount; ++i) {
        new onApproach = Streamer_GetIntData(streamerType, items[i], E_STREAMER_CUSTOM(5));

        if (onApproach == 0)
            continue;

        Interactable_OnApproach(
            playerid,
            vehicleid,
            onApproach,
            Streamer_GetIntData(streamerType, items[i], E_STREAMER_CUSTOM(7))
        );

        if (gPMenuInteractablesCount[playerid] >= kMaxInteractablesInMenu)
            break;
    }
}

hook OnPlayerKeyStateChange(playerid, KEY:newkeys, KEY:oldkeys) {
    static s_pLastUseTimestamp[MAX_PLAYERS];

    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    new playerState = GetPlayerState(playerid);
    new vehicleid = INVALID_VEHICLE_ID;
    new Float:range = 3.0;

    if (playerState == PLAYER_STATE_ONFOOT) {
        if (!PRESSED(KEY_YES))
            return 1;
    }
    else if (playerState == PLAYER_STATE_DRIVER) {
        if (!PRESSED(KEY_CROUCH))
            return 1;

        vehicleid = GetPlayerVehicleID(playerid);
        range = 8.0;
    }
    else {
        return 1;
    }

    new now = GetTickCount();

    // Ant flood.
    if (1500 > now - s_pLastUseTimestamp[playerid])
        return 1;

    s_pLastUseTimestamp[playerid] = now;

    new worldid = GetPlayerVirtualWorld(playerid);

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    // FindNearestInteractables(playerid, vehicleid, x, y, z, range, worldid, STREAMER_TYPE_PICKUP);
    FindNearestInteractables(playerid, vehicleid, x, y, z, range, worldid, STREAMER_TYPE_3D_TEXT_LABEL);
    FindNearestInteractables(playerid, vehicleid, x, y, z, range, worldid, STREAMER_TYPE_AREA);

    if (playerState == PLAYER_STATE_ONFOOT) {
        vehicleid = GetClosestVehicle(playerid, 3.0);

        if (vehicleid != INVALID_VEHICLE_ID)
            CallLocalFunction("OnPlayerApproachVehicle", "ii", playerid, vehicleid);
    }

    if (gPMenuInteractablesCount[playerid] == 0)
        return 1;

    if (gPMenuInteractablesCount[playerid] == 1) {
        Interactable_OnInteract(playerid, gPMenuInteractablesCallback[playerid][0], gPMenuInteractablesUserData[playerid][0]);

        if (gPMenuThreshold[playerid] == 0)
            gPMenuInteractablesCount[playerid] = 0;
    }
    else {
        ShowMenu(playerid);
    }

    return 1;
}

hook OnPlayerLogin(playerid) {
    gPMenuThreshold[playerid] = 0;
    gPMenuInteractablesCount[playerid] = 0;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (IsTextDrawVisibleForPlayer(playerid, gMenuBackgroundTDs[0]))
        HideMenu(playerid);

    gPMenuThreshold[playerid] = 0;
    gPMenuInteractablesCount[playerid] = 0;

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (IsTextDrawVisibleForPlayer(playerid, gMenuBackgroundTDs[0]))
        HideMenu(playerid);

    return 1;
}

#undef kMaxInteractablesInMenu
