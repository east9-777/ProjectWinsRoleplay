/*---------------------------------------------------------------------------------------------
 *  File: Organisation/EquipmentMenu.pwn
 *  Created at: 22/06/2025 14:05
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxRows 6

static PlayerText:gPEquipSlotsTDs[MAX_PLAYERS][kMaxRows][4];
static PlayerText:gPEquipMenuTDs[MAX_PLAYERS][14];
static PlayerText:gPMainTDs[MAX_PLAYERS][12];

static gPOrgID[MAX_PLAYERS];
static gPSlotSelected[MAX_PLAYERS];
static gPScrollSnap[MAX_PLAYERS];
static gPScrollSlotOffset[MAX_PLAYERS];

hook OnPlayerCharLoaded(playerid) {
    gPMainTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPMainTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        OrganisationEquipment_Close(playerid);

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (gPMainTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        OrganisationEquipment_Close(playerid);

    return 1;
}

static OnPlayerRequestToOpenEquipmentMenu(playerid, orgID) {
    if (gPlayers[playerid][sPlayer_OrgID] != orgID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PERTENCE A ESTA CORPORACAO");

    OrganisationEquipment_Open(playerid, orgID);

    return 1;
}

OrganisationEquipment_OnPlayerApproachIntbl(playerid, vehicleid, orgID) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    Interactable_AddToMenu(playerid, true, "Abrir menu de equipamento", __addressof(OnPlayerRequestToOpenEquipmentMenu), orgID);
}

OrganisationEquipment_Open(playerid, orgID) {
    for (new i; i < kMaxRows; ++i)
        gPEquipSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    gPEquipMenuTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    gPOrgID[playerid] = orgID;
    gPSlotSelected[playerid] = -1;
    gPScrollSnap[playerid] = 0;
    gPScrollSlotOffset[playerid] = 0;

    PlayerHud_Hide(playerid);
    CreateMainTDs(playerid);

    for (new i; i < sizeof gPMainTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPMainTDs[playerid][i]);

    UpdateScrollbar(playerid);
    RenderEquipmentSlots(playerid);
    SelectTextDraw(playerid, COLOUR_WINS);
}

PUBLIC:OrganisationEquipment_Close(playerid) {
    CancelSelectTextDraw(playerid);

    if (gPEquipMenuTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW) {
        for (new i; i != sizeof gPEquipMenuTDs[]; ++i)
            PlayerTextDrawDestroy(playerid, gPEquipMenuTDs[playerid][i]);
    }

    for (new i; i != sizeof gPEquipSlotsTDs[]; ++i) {
        if (gPEquipSlotsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j != sizeof gPEquipSlotsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPEquipSlotsTDs[playerid][i][j]);
    }

    for (new i; i != sizeof gPMainTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPMainTDs[playerid][i]);

    gPMainTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    PlayerHud_Show(playerid);
}

static RenderEquipmentSlots(playerid) {
    for (new i; i < kMaxRows; ++i) {
        if (gPEquipSlotsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPEquipSlotsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPEquipSlotsTDs[playerid][i][j]);

        gPEquipSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }

    new orgID = gPOrgID[playerid];
    new slot = gPScrollSlotOffset[playerid];

    for (new row; slot < kOrganisation_MaxEquipments && row < kMaxRows; ++slot) {
        if (gOrganisationsEquipment[orgID][slot][0] == kItem_None)
            continue;

        CreateEquipmentSlotTDs(
            playerid,
            row,
            slot,
            gOrganisationsEquipment[orgID][slot][0],
            gOrganisationsEquipment[orgID][slot][1]
        );

        for (new j; j != sizeof gPEquipSlotsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPEquipSlotsTDs[playerid][row][j]);

        ++row;
    }
}

static UpdateEquipmentMenuData(playerid, const name[], amount, maxAmount) {
    PlayerTextDrawSetString(playerid, gPEquipMenuTDs[playerid][6], name);
    PlayerTextDrawSetString(playerid, gPEquipMenuTDs[playerid][10], "%d", amount);

    PlayerTextDrawHide(playerid, gPEquipMenuTDs[playerid][9]);
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][9], 100.0 * amount / maxAmount, 3.098);
    PlayerTextDrawShow(playerid, gPEquipMenuTDs[playerid][9]);
}

static UpdateScrollbar(playerid) {
    new Float:scrollBarSize = float(
        (gOrganisationsEquipmentCount[gPOrgID[playerid]] + kMaxRows - 1) / kMaxRows);

    if (scrollBarSize < 1.0)
        scrollBarSize = 1.0;

    scrollBarSize = 177.4 / scrollBarSize;

    PlayerTextDrawHide(playerid, gPMainTDs[playerid][11]);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][11], 6.6, scrollBarSize);
    PlayerTextDrawSetPos(playerid, gPMainTDs[playerid][11], 215.899, 168.899 + scrollBarSize * gPScrollSnap[playerid]);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][11]);
}

PUBLIC:OrganisationEquipment_OnClickRow(playerid, slot) {
    new orgID = gPOrgID[playerid];
    new item = gOrganisationsEquipment[orgID][slot][0];
    new amount = gOrganisationsEquipment[orgID][slot][1];

    gPSlotSelected[playerid] = slot;

    if (gPEquipMenuTDs[playerid][0] == INVALID_PLAYER_TEXT_DRAW) {
        CreateEquipmentMenuTDs(playerid);

        for (new i; i < sizeof gPEquipMenuTDs[]; ++i)
            PlayerTextDrawShow(playerid, gPEquipMenuTDs[playerid][i]);
    }

    UpdateEquipmentMenuData(playerid, Item_GetName(item), amount, 2500);
}

PUBLIC:OrganisationEquipment_OnClickScrollbar(playerid) {
    new orgID = gPOrgID[playerid];
    new snapsCount = (gOrganisationsEquipmentCount[orgID] + kMaxRows - 1) / kMaxRows;

    gPScrollSnap[playerid] += 1;

    if (gPScrollSnap[playerid] >= snapsCount)
        gPScrollSnap[playerid] = 0;

    new slotOffset = gPScrollSlotOffset[playerid];

    for (new i; i < kMaxRows && slotOffset < kOrganisation_MaxEquipments; ++slotOffset) {
        if (gOrganisationsEquipment[orgID][slotOffset][0] == kItem_None)
            continue;

        ++i;
    }

    if (slotOffset < kOrganisation_MaxEquipments)
        gPScrollSlotOffset[playerid] = slotOffset;
    else
        gPScrollSlotOffset[playerid] = 0;

    UpdateScrollbar(playerid);
    RenderEquipmentSlots(playerid);
}

DIALOG:OrganisationEquipment_Use(playerid, response, listitem, inputtext[]) {
    if (!response || gPSlotSelected[playerid] == -1)
        return 1;

    new amountToUse;

    if (sscanf(inputtext, "i", amountToUse) || amountToUse < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "QUANTIDADE INVALIDA");

    new orgID = gPOrgID[playerid];
    new slot = gPSlotSelected[playerid];

    if (amountToUse > gOrganisationsEquipment[orgID][slot][1])
        return Notification_Show(playerid, eNotificationKind_Error, "NAO TEM ESSA QUANTIDADE NO ESTOQUE");

    new amountToRemove = Item_Use(
        playerid,
        gOrganisationsEquipment[orgID][slot][0],
        amountToUse,
        0,
        0
    );

    if (amountToRemove != 0) {
        gOrganisationsEquipment[orgID][slot][1] -= amountToRemove;

        if (gOrganisationsEquipment[orgID][slot][1] < 1) {
            gOrganisationsEquipment[orgID][slot][0] = kItem_None;
            gOrganisationsEquipment[orgID][slot][1] = 0;

            for (new i; i < sizeof gPEquipMenuTDs[]; ++i)
                PlayerTextDrawDestroy(playerid, gPEquipMenuTDs[playerid][i]);

            gPEquipMenuTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
        }
        else {
            UpdateEquipmentMenuData(
                playerid,
                Item_GetName(gOrganisationsEquipment[orgID][slot][0]),
                gOrganisationsEquipment[orgID][slot][1],
                2500
            );

            RenderEquipmentSlots(playerid);
        }
    }

    return 1;
}

PUBLIC:OrganisationEquipment_OnClickUse(playerid) {
    new orgID = gPOrgID[playerid];
    new slot = gPSlotSelected[playerid];

    DialogShow(playerid, OrganisationEquipment_Use, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Equipar", "Escreva a quantidade que você deseja equipar.\nQuantidade disponível: %d", "Equipar", "Cancelar", gOrganisationsEquipment[orgID][slot][1]);
}

static CreateEquipmentSlotTDs(playerid, row, slot, item, amount) {
    gPEquipSlotsTDs[playerid][row][0] = CreatePlayerTextDraw(playerid, 225.398, 169.000 + 26.8 * row, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPEquipSlotsTDs[playerid][row][0], 110.697, 25.798);
    PlayerTextDrawAlignment(playerid, gPEquipSlotsTDs[playerid][row][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipSlotsTDs[playerid][row][0], 454761303);
    PlayerTextDrawSetShadow(playerid, gPEquipSlotsTDs[playerid][row][0], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipSlotsTDs[playerid][row][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipSlotsTDs[playerid][row][0], 255);
    PlayerTextDrawFont(playerid, gPEquipSlotsTDs[playerid][row][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipSlotsTDs[playerid][row][0], true);
    PlayerTextDrawSetSelectable(playerid, gPEquipSlotsTDs[playerid][row][0], true);
    PlayerTextDrawSetClick(playerid, gPEquipSlotsTDs[playerid][row][0], "OrganisationEquipment_OnClickRow", "i", slot);

    gPEquipSlotsTDs[playerid][row][1] = CreatePlayerTextDraw(playerid, 226.100, 169.800 + 26.8 * row, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPEquipSlotsTDs[playerid][row][1], 109.197, 23.895);
    PlayerTextDrawAlignment(playerid, gPEquipSlotsTDs[playerid][row][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipSlotsTDs[playerid][row][1], 454761303);
    PlayerTextDrawSetShadow(playerid, gPEquipSlotsTDs[playerid][row][1], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipSlotsTDs[playerid][row][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipSlotsTDs[playerid][row][1], 255);
    PlayerTextDrawFont(playerid, gPEquipSlotsTDs[playerid][row][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipSlotsTDs[playerid][row][1], true);

    gPEquipSlotsTDs[playerid][row][2] = CreatePlayerTextDraw(playerid, 232.298, 176.798 + 26.8 * row, Item_GetName(item));
    PlayerTextDrawLetterSize(playerid, gPEquipSlotsTDs[playerid][row][2], 0.158, 0.926);
    PlayerTextDrawAlignment(playerid, gPEquipSlotsTDs[playerid][row][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipSlotsTDs[playerid][row][2], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipSlotsTDs[playerid][row][2], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipSlotsTDs[playerid][row][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipSlotsTDs[playerid][row][2], 150);
    PlayerTextDrawFont(playerid, gPEquipSlotsTDs[playerid][row][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipSlotsTDs[playerid][row][2], true);

    gPEquipSlotsTDs[playerid][row][3] = CreatePlayerTextDraw(playerid, 328.699, 177.800 + 26.8 * row, "Estq: %d", amount);
    PlayerTextDrawLetterSize(playerid, gPEquipSlotsTDs[playerid][row][3], 0.118, 0.787);
    PlayerTextDrawAlignment(playerid, gPEquipSlotsTDs[playerid][row][3], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPEquipSlotsTDs[playerid][row][3], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPEquipSlotsTDs[playerid][row][3], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipSlotsTDs[playerid][row][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipSlotsTDs[playerid][row][3], 150);
    PlayerTextDrawFont(playerid, gPEquipSlotsTDs[playerid][row][3], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipSlotsTDs[playerid][row][3], true);
}

static CreateEquipmentMenuTDs(playerid) {
    gPEquipMenuTDs[playerid][0] = CreatePlayerTextDraw(playerid, 343.398, 161.197, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][0], 12.498, 2.197);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][0], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][0], true);

    gPEquipMenuTDs[playerid][1] = CreatePlayerTextDraw(playerid, 343.398, 165.397, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][1], 12.498, 2.197);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][1], true);

    gPEquipMenuTDs[playerid][2] = CreatePlayerTextDraw(playerid, 343.398, 169.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][2], 12.498, 2.197);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][2], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][2], true);

    gPEquipMenuTDs[playerid][3] = CreatePlayerTextDraw(playerid, 358.299, 159.098, "INFORMACOES");
    PlayerTextDrawLetterSize(playerid, gPEquipMenuTDs[playerid][3], 0.179, 0.930);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][3], 150);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][3], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][3], true);

    gPEquipMenuTDs[playerid][4] = CreatePlayerTextDraw(playerid, 358.497, 165.998, "Informacoes do seu equipamento abaixo");
    PlayerTextDrawLetterSize(playerid, gPEquipMenuTDs[playerid][4], 0.128, 0.750);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][4], -155);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][4], 150);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][4], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][4], true);

    gPEquipMenuTDs[playerid][5] = CreatePlayerTextDraw(playerid, 343.199, 181.998, "Equipamento:");
    PlayerTextDrawLetterSize(playerid, gPEquipMenuTDs[playerid][5], 0.148, 0.839);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][5], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][5], 150);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][5], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][5], true);

    gPEquipMenuTDs[playerid][6] = CreatePlayerTextDraw(playerid, 343.199, 190.399, "");
    PlayerTextDrawLetterSize(playerid, gPEquipMenuTDs[playerid][6], 0.148, 0.829);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][6], -160);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][6], 150);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][6], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][6], true);

    gPEquipMenuTDs[playerid][7] = CreatePlayerTextDraw(playerid, 343.199, 207.399, "Quantidade Estq:");
    PlayerTextDrawLetterSize(playerid, gPEquipMenuTDs[playerid][7], 0.138, 0.810);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][7], 150);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][7], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][7], true);

    gPEquipMenuTDs[playerid][8] = CreatePlayerTextDraw(playerid, 343.500, 217.6, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][8], 100.000, 3.098);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][8], 454761291);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][8], true);

    gPEquipMenuTDs[playerid][9] = CreatePlayerTextDraw(playerid, 343.500, 217.6, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][9], 18.000, 3.098);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][9], 242482943);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][9], true);

    gPEquipMenuTDs[playerid][10] = CreatePlayerTextDraw(playerid, 443.299, 207.399, "");
    PlayerTextDrawLetterSize(playerid, gPEquipMenuTDs[playerid][10], 0.128, 0.800);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][10], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][10], 150);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][10], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][10], true);

    gPEquipMenuTDs[playerid][11] = CreatePlayerTextDraw(playerid, 343.500, 234.897, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][11], 100.195, 20.100);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][11], 242482768);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][11], true);
    PlayerTextDrawSetSelectable(playerid, gPEquipMenuTDs[playerid][11], true);
    PlayerTextDrawSetClick(playerid, gPEquipMenuTDs[playerid][11], "OrganisationEquipment_OnClickUse");

    gPEquipMenuTDs[playerid][12] = CreatePlayerTextDraw(playerid, 344.200, 235.897, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][12], 98.900, 18.000);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][12], 242482832);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][12], true);

    gPEquipMenuTDs[playerid][13] = CreatePlayerTextDraw(playerid, 393.600, 241.199, "Equipar Armamento");
    PlayerTextDrawLetterSize(playerid, gPEquipMenuTDs[playerid][13], 0.138, 0.839);
    PlayerTextDrawTextSize(playerid, gPEquipMenuTDs[playerid][13], 0.000, 88.000);
    PlayerTextDrawAlignment(playerid, gPEquipMenuTDs[playerid][13], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPEquipMenuTDs[playerid][13], -1);
    PlayerTextDrawSetShadow(playerid, gPEquipMenuTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPEquipMenuTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPEquipMenuTDs[playerid][13], 150);
    PlayerTextDrawFont(playerid, gPEquipMenuTDs[playerid][13], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPEquipMenuTDs[playerid][13], true);
}

static CreateMainTDs(playerid) {
    gPMainTDs[playerid][0] = CreatePlayerTextDraw(playerid, -58.200, -8.000, "_");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][0], 0.300, 93.510);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][0], -1);
    PlayerTextDrawUseBox(playerid, gPMainTDs[playerid][0], true);
    PlayerTextDrawBoxColour(playerid, gPMainTDs[playerid][0], 454761406);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][0], 1);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][0], true);

    gPMainTDs[playerid][1] = CreatePlayerTextDraw(playerid, 243.095, 139.800, "ARSENAL");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][1], 0.200, 1.090);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][1], true);

    gPMainTDs[playerid][2] = CreatePlayerTextDraw(playerid, 243.298, 148.699, "Pegue o seu equipamento policial abaixo.");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][2], 0.128, 0.750);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][2], -155);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][2], true);

    gPMainTDs[playerid][3] = CreatePlayerTextDraw(playerid, 225.397, 161.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][3], 110.998, 2.000);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][3], -188);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][3], true);

    gPMainTDs[playerid][4] = CreatePlayerTextDraw(playerid, 215.899, 168.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][4], 6.598, 177.399);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][4], 454761316);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][4], true);

    gPMainTDs[playerid][5] = CreatePlayerTextDraw(playerid, 235.000, 140.000, ">");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][5], 0.158, 1.179);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][5], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][5], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][5], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][5], true);

    gPMainTDs[playerid][6] = CreatePlayerTextDraw(playerid, 224.397, 146.699, "<");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][6], 0.158, 1.179);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][6], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][6], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][6], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][6], true);

    gPMainTDs[playerid][7] = CreatePlayerTextDraw(playerid, 226.000, 151.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][7], 12.498, 1.498);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][7], true);

    gPMainTDs[playerid][8] = CreatePlayerTextDraw(playerid, 224.897, 144.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][8], 12.498, 1.498);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][8], true);

    gPMainTDs[playerid][9] = CreatePlayerTextDraw(playerid, 427.398, 128.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][9], 20.600, 24.099);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][9], -170);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][9], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][9], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][9], "OrganisationEquipment_Close");

    gPMainTDs[playerid][10] = CreatePlayerTextDraw(playerid, 437.799, 137.199, "X");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][10], 0.128, 0.800);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][10], 0.000, 88.000);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][10], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][10], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][10], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][10], true);

    gPMainTDs[playerid][11] = CreatePlayerTextDraw(playerid, 215.899, 168.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][11], 6.598, 32.200);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][11], 454761383);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][11], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][11], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][11], "OrganisationEquipment_OnClickScrollbar");
}

#undef kMaxRows
