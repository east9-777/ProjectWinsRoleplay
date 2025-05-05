/*---------------------------------------------------------------------------------------------
 *  File: General/DailyReward.pwn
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

static PlayerText:gPTDs[MAX_PLAYERS][53];
static bool:gPGotReward[MAX_PLAYERS];
static gMinDay;

hook OnGameModeInit() {
    getdate(.day = gMinDay);

    gDailyRewards[0][sDailyReward_Item] = Item_Create(eItemClassID_Weapon, WEAPON_DEAGLE);
    gDailyRewards[0][sDailyReward_Amount] = RandomEx(10, 25);

    gDailyRewards[1][sDailyReward_Item] = Item_Create(eItemClassID_Weapon, WEAPON_SHOTGUN);
    gDailyRewards[1][sDailyReward_Amount] = RandomEx(10, 32);

    gDailyRewards[2][sDailyReward_Item] = Item_Create(eItemClassID_Weapon, WEAPON_TEC9);
    gDailyRewards[2][sDailyReward_Amount] = RandomEx(75, 250);

    gDailyRewards[3][sDailyReward_Item] = Item_Create(eItemClassID_Weapon, WEAPON_M4);
    gDailyRewards[3][sDailyReward_Amount] = RandomEx(100, 250);

    gDailyRewards[4][sDailyReward_Item] = Item_Create(eItemClassID_Weapon, WEAPON_SNIPER);
    gDailyRewards[4][sDailyReward_Amount] = RandomEx(5, 25);

    gDailyRewards[5][sDailyReward_Item] = Item_Create(eItemClassID_Weapon, WEAPON_ROCKETLAUNCHER);
    gDailyRewards[5][sDailyReward_Amount] = RandomEx(5, 15);

    gDailyRewards[6][sDailyReward_Item] = Item_Create(eItemClassID_Weapon, WEAPON_GRENADE);
    gDailyRewards[6][sDailyReward_Amount] = RandomEx(1, 7);

    return 1;
}

hook OnPlayerLogin(playerid) {
    new year, month, day;
    getdate(year, month, day);

    new ltYear, ltMonth, ltDay;
    DecodeDate(gPlayers[playerid][sPlayer_DailyRewardDate], ltYear, ltMonth, ltDay);

    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
    gPGotReward[playerid] = (ltDay == day && ltMonth == month && ltYear == year);

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    if (gPGotReward[playerid]) {
        PlayerHud_Show(playerid);
        return 1;
    }

    new day;
    getdate(.day = day);

    // PlayerHud_Hide(playerid);

    CreateTDs(playerid, day - gMinDay);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    SelectTextDraw(playerid, 0);

    return 1;
}

hook OnChangeHour(now, hour) {
    if (hour != 0)
        return 1;

    foreach (new i : Player) {
        gPGotReward[i] = false;

        if (gPlayers[i][sPlayer_CharDBID] == kCharacter_InvalidDBID)
            continue;

        Notification_Show(i, eNotificationKind_Info, "USE /REWARD PARA PEGAR SUA RECOMPENSA DIARIA");
    }

    new day;
    getdate(.day = day);

    if (day > gMinDay + 7)
        gMinDay = day;

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (gPTDs[playerid][0] == INVALID_PLAYER_TEXT_DRAW)
        return 1;

    CloseMenu(playerid);

    return 1;
}

PUBLIC:DailyReward_Get(playerid, slotID) {
    new item = gDailyRewards[slotID][sDailyReward_Item];
    new amount = gDailyRewards[slotID][sDailyReward_Amount];

    if (Inventory_AddItem(playerid, item, amount) == kInventorySlot_InvalidID)
        return Notification_Show(playerid, eNotificationKind_Error, "NAO FOI POSSIVEL PEGAR O ITEM, SEU INVENTARIO ESTA CHEIO");

    gPGotReward[playerid] = true;

    CancelSelectTextDraw(playerid);
    CloseMenu(playerid);
    Notification_Show(playerid, eNotificationKind_Success, "O ITEM FOI PARA SEU INVENTARIO");

    new year, month, day;
    getdate(year, month, day);

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "UPDATE Players SET DailyRewardDate=%d WHERE ID=%d;",
        EncodeDate(year, month, day),
        gPlayers[playerid][sPlayer_DBID]
    );

    mysql_tquery(gDBHandle, gQuery);

    return 1;
}

CMD:reward(playerid) {
    if (!gPGotReward[playerid]) {
        new year, month, day;
        getdate(year, month, day);

        CreateTDs(playerid, day - gMinDay);
    }
    else {
        CreateTDs(playerid, -1);
    }

    PlayerHud_Hide(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    SelectTextDraw(playerid, 0);

    return 1;
}

static CloseMenu(playerid) {
    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    PlayerHud_Show(playerid);
}

static CreateTDs(playerid, slotID) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, 288.000, 143.098, "RECOMPENSA");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][0], 0.319, 1.649);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 319.898, 135.899, "- D I A R I A -");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][1], 0.140, 0.778);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][1], 0.000, 61.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, -8.300, 167.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][2], 679.299, 79.197);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], 252711423);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    for (new i; i < 7; ++i) {
        new item = gDailyRewards[i][sDailyReward_Item];

        gPTDs[playerid][3 + i * 7] = CreatePlayerTextDraw(playerid, 184.298 + i * 44.0, 175.298, "DIA %d", gMinDay + i);
        PlayerTextDrawLetterSize(playerid, gPTDs[playerid][3 + i * 7], 0.140, 0.778);
        PlayerTextDrawTextSize(playerid, gPTDs[playerid][3 + i * 7], 0.000, 37.499);
        PlayerTextDrawAlignment(playerid, gPTDs[playerid][3 + i * 7], TEXT_DRAW_ALIGN_CENTER);
        PlayerTextDrawColour(playerid, gPTDs[playerid][3 + i * 7], -1313754625);
        PlayerTextDrawUseBox(playerid, gPTDs[playerid][3 + i * 7], true);
        PlayerTextDrawBoxColour(playerid, gPTDs[playerid][3 + i * 7], 421141503);
        PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3 + i * 7], 0);
        PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3 + i * 7], 0);
        PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3 + i * 7], 150);
        PlayerTextDrawFont(playerid, gPTDs[playerid][3 + i * 7], TEXT_DRAW_FONT_1);
        PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3 + i * 7], true);

        gPTDs[playerid][4 + i * 7] = CreatePlayerTextDraw(playerid, 164.000 + i * 44.0, 184.800, "LD_SPAC:white");
        PlayerTextDrawTextSize(playerid, gPTDs[playerid][4 + i * 7], 40.597, 56.298);
        PlayerTextDrawAlignment(playerid, gPTDs[playerid][4 + i * 7], TEXT_DRAW_ALIGN_LEFT);
        PlayerTextDrawColour(playerid, gPTDs[playerid][4 + i * 7], 724315647);
        PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4 + i * 7], 0);
        PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4 + i * 7], 0);
        PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4 + i * 7], 255);
        PlayerTextDrawFont(playerid, gPTDs[playerid][4 + i * 7], TEXT_DRAW_FONT_SPRITE_DRAW);
        PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4 + i * 7], true);

        gPTDs[playerid][5 + i * 7] = CreatePlayerTextDraw(playerid, 164.600 + i * 44.0, 186.000, "LD_SPAC:white");
        PlayerTextDrawTextSize(playerid, gPTDs[playerid][5 + i * 7], 39.298, 54.199);
        PlayerTextDrawAlignment(playerid, gPTDs[playerid][5 + i * 7], TEXT_DRAW_ALIGN_LEFT);
        PlayerTextDrawColour(playerid, gPTDs[playerid][5 + i * 7], 421141503);
        PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5 + i * 7], 0);
        PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5 + i * 7], 0);
        PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5 + i * 7], 255);
        PlayerTextDrawFont(playerid, gPTDs[playerid][5 + i * 7], TEXT_DRAW_FONT_SPRITE_DRAW);
        PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5 + i * 7], true);

        gPTDs[playerid][6 + i * 7] = CreatePlayerTextDraw(playerid, 184.300 + i * 44.0, 222.899, Item_GetName(item));
        PlayerTextDrawLetterSize(playerid, gPTDs[playerid][6 + i * 7], 0.129, 0.759);
        PlayerTextDrawAlignment(playerid, gPTDs[playerid][6 + i * 7], TEXT_DRAW_ALIGN_CENTER);
        PlayerTextDrawColour(playerid, gPTDs[playerid][6 + i * 7], -1);
        PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6 + i * 7], 0);
        PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6 + i * 7], 0);
        PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6 + i * 7], 150);
        PlayerTextDrawFont(playerid, gPTDs[playerid][6 + i * 7], TEXT_DRAW_FONT_1);
        PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6 + i * 7], true);

        gPTDs[playerid][7 + i * 7] = CreatePlayerTextDraw(playerid, 184.300 + i * 44.0, 230.199, "%d", gDailyRewards[i][sDailyReward_Amount]);
        PlayerTextDrawLetterSize(playerid, gPTDs[playerid][7 + i * 7], 0.119, 0.730);
        PlayerTextDrawAlignment(playerid, gPTDs[playerid][7 + i * 7], TEXT_DRAW_ALIGN_CENTER);
        PlayerTextDrawColour(playerid, gPTDs[playerid][7 + i * 7], -1869573889);
        PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7 + i * 7], 0);
        PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7 + i * 7], 0);
        PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7 + i * 7], 150);
        PlayerTextDrawFont(playerid, gPTDs[playerid][7 + i * 7], TEXT_DRAW_FONT_1);
        PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7 + i * 7], true);

        new itemPreviewModel;
        new Float:itemPreviewRotX;
        new Float:itemPreviewRotY;
        new Float:itemPreviewRotZ;
        new Float:itemPreviewZoom;

        Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

        gPTDs[playerid][8 + i * 7] = CreatePlayerTextDraw(playerid, 167.899 + i * 44.0, 186.298, "_");
        PlayerTextDrawTextSize(playerid, gPTDs[playerid][8 + i * 7], 33.499, 41.298);
        PlayerTextDrawAlignment(playerid, gPTDs[playerid][8 + i * 7], TEXT_DRAW_ALIGN_LEFT);
        PlayerTextDrawColour(playerid, gPTDs[playerid][8 + i * 7], -1);
        PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8 + i * 7], 0);
        PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8 + i * 7], 0);
        PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8 + i * 7], 0);
        PlayerTextDrawFont(playerid, gPTDs[playerid][8 + i * 7], TEXT_DRAW_FONT_MODEL_PREVIEW);
        PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8 + i * 7], false);
        PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][8 + i * 7], itemPreviewModel);
        PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][8 + i * 7], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);
        PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][8 + i * 7], 0, 0);

        gPTDs[playerid][9 + i * 7] = CreatePlayerTextDraw(playerid, 201.000 + i * 44.0, 194.699, "L");
        PlayerTextDrawLetterSize(playerid, gPTDs[playerid][9 + i * 7], -0.149, -0.859);
        PlayerTextDrawAlignment(playerid, gPTDs[playerid][9 + i * 7], TEXT_DRAW_ALIGN_CENTER);
        PlayerTextDrawColour(playerid, gPTDs[playerid][9 + i * 7], -1869573889);
        PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9 + i * 7], 0);
        PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9 + i * 7], 0);
        PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9 + i * 7], 150);
        PlayerTextDrawFont(playerid, gPTDs[playerid][9 + i * 7], TEXT_DRAW_FONT_1);
        PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9 + i * 7], true);
    }

    gPTDs[playerid][52] = CreatePlayerTextDraw(playerid, 608.299, 235.699, "discord.gg/wins");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][52], 0.108, 0.589);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][52], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][52], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][52], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][52], true);

    /* ---------------------------------------------------------------- */

    if (slotID < 0)
        return;

    PlayerTextDrawColour(playerid, gPTDs[playerid][3 + slotID * 7], 0xFFFFFFFF);
    PlayerTextDrawBoxColour(playerid, gPTDs[playerid][3 + slotID * 7], 0x0E73FEFF);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4 + slotID * 7], 0x0E73FEFF);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5 + slotID * 7], 0x163C70FF);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9 + slotID * 7], 0xFFFFFFFF);

    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][4 + slotID * 7], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][4 + slotID * 7], "DailyReward_Get", "i", slotID);
}
