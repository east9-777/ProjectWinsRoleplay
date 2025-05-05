/*---------------------------------------------------------------------------------------------
 *  File: General/Chest/Menu.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static const kIndicesOfSelectableChestSlots[kChest_SlotCount] = {
    115, 117, 119, 121, 123, 125, 131, 133, 135, 137
};

static const kIndicesOfSelectableInvSlots[kInventory_NumSlotsPerPage] = {
    4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 42
};

static PlayerText:gPTDs[MAX_PLAYERS][172];

static gPChestID[MAX_PLAYERS];
static gPCurChestPage[MAX_PLAYERS];
static gPChestSlotSelected[MAX_PLAYERS];
static gPCurInventoryPage[MAX_PLAYERS];
static gPInventorySlotSelected[MAX_PLAYERS];

hook OnPlayerLogin(playerid) {
    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
    gPChestID[playerid] = kChest_InvalidID;
    gPCurChestPage[playerid] = -1;
    gPChestSlotSelected[playerid] = kChest_InvalidSlotID;
    gPCurInventoryPage[playerid] = -1;
    gPInventorySlotSelected[playerid] = kInventorySlot_InvalidID;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (Chest_IsMenuOpen(playerid))
        Chest_CloseMenu(playerid);

    return 1;
}

Chest_IsMenuOpen(playerid) {
    return (
        gPlayers[playerid][sPlayer_CharDBID] != kCharacter_InvalidDBID
        && gPTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW
        && IsPlayerTextDrawVisible(playerid, gPTDs[playerid][0])
    );
}

Chest_OpenMenu(playerid, chestID) {
    PlayerHud_Hide(playerid);

    gPChestID[playerid] = chestID;

    if (gPTDs[playerid][0] == INVALID_PLAYER_TEXT_DRAW)
        CreateTDs(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    SelectChestPage(playerid, 0);
    SelectInventoryPage(playerid, 0);

    SelectTextDraw(playerid, 0x0E73FE99);
}

PUBLIC:Chest_CloseMenu(playerid) {
    new chestID = gPChestID[playerid];

    if (chestID == kChest_InvalidID)
        return;

    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawHide(playerid, gPTDs[playerid][i]);

    PlayerHud_Show(playerid);
}

DIALOG:Chest_MoveFromInventoryToChest(playerid, response, listitem, inputtext[]) {
    if (!response) {
        SelectInventorySlot(playerid, kInventorySlot_InvalidID);
        SelectChestSlot(playerid, kChest_InvalidSlotID);
        return 1;
    }

    new amount;

    if (sscanf(inputtext, "i", amount) || amount <= 0)
        return Notification_Show(playerid, eNotificationKind_Error, "QUANTIDADE INVALIDA");

    new inventorySlotID = gPInventorySlotSelected[playerid];
    new chestSlotID = gPChestSlotSelected[playerid];

    if (inventorySlotID == kInventorySlot_InvalidID || chestSlotID == kChest_InvalidSlotID)
        return 1; // Safety check.

    if (amount > gPInventoryItemsAmount[playerid][inventorySlotID])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM ESSA QUANTIDADE");

    new chestID = gPChestID[playerid];

    gChests[chestID][sChest_Items][chestSlotID] = gPInventoryItems[playerid][inventorySlotID];
    gChests[chestID][sChest_Amount][chestSlotID] += amount;

    InventorySlot_Set(
        playerid,
        inventorySlotID,
        gPInventoryItems[playerid][inventorySlotID],
        gPInventoryItemsAmount[playerid][inventorySlotID] - amount
    );

    UpdateInventorySlotTDs(playerid, inventorySlotID);
    UpdateChestSlotTDs(playerid, chestSlotID);

    SelectInventorySlot(playerid, kInventorySlot_InvalidID);
    SelectChestSlot(playerid, kChest_InvalidSlotID);

    return 1;
}

DIALOG:Chest_MoveFromChestToInventory(playerid, response, listitem, inputtext[]) {
    if (!response) {
        SelectInventorySlot(playerid, kInventorySlot_InvalidID);
        SelectChestSlot(playerid, kChest_InvalidSlotID);
        return 1;
    }

    new amount;

    if (sscanf(inputtext, "i", amount) || amount <= 0)
        return Notification_Show(playerid, eNotificationKind_Error, "QUANTIDADE INVALIDA");

    new inventorySlotID = gPInventorySlotSelected[playerid];
    new chestSlotID = gPChestSlotSelected[playerid];

    if (inventorySlotID == kInventorySlot_InvalidID || chestSlotID == kChest_InvalidSlotID)
        return 1; // Safety check.

    new chestID = gPChestID[playerid];

    if (amount > gChests[chestID][sChest_Amount][chestSlotID])
        return Notification_Show(playerid, eNotificationKind_Error, "O BAU NAO TEM ESSA QUANTIDADE");

    InventorySlot_Set(
        playerid,
        inventorySlotID,
        gChests[chestID][sChest_Items][chestSlotID],
        gPInventoryItemsAmount[playerid][inventorySlotID] + amount
    );

    gChests[chestID][sChest_Amount][chestSlotID] -= amount;

    if (gChests[chestID][sChest_Amount][chestSlotID] == 0)
        gChests[chestID][sChest_Items][chestSlotID] = kItem_None;

    UpdateInventorySlotTDs(playerid, inventorySlotID);
    UpdateChestSlotTDs(playerid, chestSlotID);

    SelectInventorySlot(playerid, kInventorySlot_InvalidID);
    SelectChestSlot(playerid, kChest_InvalidSlotID);

    return 1;
}

PUBLIC:Chest_OnClickInventorySlot(playerid, slotID) {
    slotID += gPCurInventoryPage[playerid] * kInventory_NumSlotsPerPage;

    if (gPChestSlotSelected[playerid] != kChest_InvalidSlotID) {
        new chestID = gPChestID[playerid];

        if (gChests[chestID][sChest_OwnerKind] == eChestOwnerKind_Organisation) {
            if (!Organisation_IsLevelAllowedToDo(gChests[chestID][sChest_OwnerDBID], gPlayers[playerid][sPlayer_OrgLevel], kOrganisationLevelFlag_RemoveItemFromChest))
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO PARA PEGAR ITENS DO BAU");
        }

        SelectInventorySlot(playerid, slotID);

        new chestSlotID = gPChestSlotSelected[playerid];

        if (gPInventoryItems[playerid][slotID] != kItem_None && gChests[chestID][sChest_Items][chestSlotID] != gPInventoryItems[playerid][slotID])
            return Notification_Show(playerid, eNotificationKind_Error, "NAO E POSSIVEL JUNTAR ITENS DIFERENTES");

        DialogShow(playerid, Chest_MoveFromChestToInventory, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Bau", "Escreva a quantidade que você deseja mover.\nQuantidade disponível: %d", "Mover", "Cancelar", gChests[chestID][sChest_Amount][chestSlotID]);
    }
    else {
        if (gPInventoryItems[playerid][slotID] != kItem_None)
            SelectInventorySlot(playerid, slotID);
        else
            SelectInventorySlot(playerid, kInventorySlot_InvalidID);
    }

    return 1;
}

PUBLIC:Chest_OnClickChestSlot(playerid, slotID) {
    slotID += gPCurChestPage[playerid] * kChest_SlotsPerPage;

    if (gPInventorySlotSelected[playerid] != kInventorySlot_InvalidID) {
        new chestID = gPChestID[playerid];

        if (gChests[chestID][sChest_OwnerKind] == eChestOwnerKind_Organisation) {
            if (!Organisation_IsLevelAllowedToDo(gChests[chestID][sChest_OwnerDBID], gPlayers[playerid][sPlayer_OrgLevel], kOrganisationLevelFlag_AddItemToChest))
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO PARA COLOCAR ITENS NO BAU");
        }

        SelectChestSlot(playerid, slotID);

        new inventorySlotID = gPInventorySlotSelected[playerid];

        if (gChests[chestID][sChest_Items][slotID] != kItem_None && gPInventoryItems[playerid][inventorySlotID] != gChests[chestID][sChest_Items][slotID])
            return Notification_Show(playerid, eNotificationKind_Error, "NAO E POSSIVEL JUNTAR ITENS DIFERENTES");

        DialogShow(playerid, Chest_MoveFromInventoryToChest, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Bau", "Escreva a quantidade que você deseja mover.\nQuantidade disponível: %d", "Mover", "Cancelar", gPInventoryItemsAmount[playerid][inventorySlotID]);
    }
    else {
        if (gChests[gPChestID[playerid]][sChest_Items][slotID] != kItem_None)
            SelectChestSlot(playerid, slotID);
        else
            SelectChestSlot(playerid, kChest_InvalidSlotID);
    }

    return 1;
}


PUBLIC:Chest_OnClickAdvanceInvPage(playerid, bool:next) {
    new page = gPCurInventoryPage[playerid];

    if (next) {
        ++page;

        if (page >= 3)
            page = 0;
    }
    else {
        --page;

        if (page < 0)
            page = 2;
    }

    SelectInventoryPage(playerid, page);
}

PUBLIC:Chest_OnClickAdvanceChestPage(playerid, bool:next) {
    new page = gPCurChestPage[playerid];

    if (next) {
        ++page;

        if (page >= 2)
            page = 0;
    }
    else {
        --page;

        if (page < 0)
            page = 1;
    }

    SelectChestPage(playerid, page);
}

hook OnCancelDynamicTextDraw(playerid) {
    if (Chest_IsMenuOpen(playerid))
        Chest_CloseMenu(playerid);

    return 1;
}

/* -------------------------------- Inventory -------------------------------- */

static SelectInventorySlot(playerid, slotID) {
    if (gPInventorySlotSelected[playerid] != kInventorySlot_InvalidID) {
        new offset = gPInventorySlotSelected[playerid] % kInventory_NumSlotsPerPage;

        PlayerTextDrawHide(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][44 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][64 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][84 + offset]);

        PlayerTextDrawColour(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]], 724315545);

        PlayerTextDrawShow(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][44 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][64 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][84 + offset]);
    }

    if (slotID != kInventorySlot_InvalidID) {
        new offset = slotID % kInventory_NumSlotsPerPage;

        PlayerTextDrawHide(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][44 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][64 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][84 + offset]);

        PlayerTextDrawColour(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]], 0x0E73FE64);

        PlayerTextDrawShow(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][44 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][64 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][84 + offset]);
    }

    gPInventorySlotSelected[playerid] = slotID;
}

static SelectInventoryPage(playerid, page) {
    SelectInventorySlot(playerid, kInventorySlot_InvalidID);

    gPCurInventoryPage[playerid] = page;

    for (new i; i < kInventory_NumSlotsPerPage; ++i)
        UpdateInventorySlotTDs(playerid, kInventory_NumSlotsPerPage * page + i);

    PlayerTextDrawSetString(playerid, gPTDs[playerid][109], "%d/3", page + 1);
}

static UpdateInventorySlotTDs(playerid, slotID) {
    new page = slotID / kInventory_NumSlotsPerPage;

    if (page != gPCurInventoryPage[playerid])
        return;

    new item = gPInventoryItems[playerid][slotID];
    new offset = slotID % kInventory_NumSlotsPerPage;

    PlayerTextDrawHide(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]]);
    PlayerTextDrawHide(playerid, gPTDs[playerid][44 + offset]);

    if (item != kItem_None) {
        new itemPreviewModel;
        new Float:itemPreviewRotX;
        new Float:itemPreviewRotY;
        new Float:itemPreviewRotZ;
        new Float:itemPreviewZoom;

        Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

        PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][44 + offset], itemPreviewModel);
        PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][44 + offset], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

        PlayerTextDrawSetString(playerid, gPTDs[playerid][64 + offset], Item_GetName(item));
        PlayerTextDrawSetString(playerid, gPTDs[playerid][84 + offset], "%dx", gPInventoryItemsAmount[playerid][slotID]);
    }
    else {
        PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][44 + offset], kModelNone);
        PlayerTextDrawSetString(playerid, gPTDs[playerid][64 + offset], "");
        PlayerTextDrawSetString(playerid, gPTDs[playerid][84 + offset], "");
    }

    PlayerTextDrawShow(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[offset]]);
    PlayerTextDrawShow(playerid, gPTDs[playerid][44 + offset]);
}

/* -------------------------------- Chest -------------------------------- */

static SelectChestSlot(playerid, slotID) {
    if (gPChestSlotSelected[playerid] != kChest_InvalidSlotID) {
        new offset = gPChestSlotSelected[playerid] % kChest_SlotsPerPage;

        PlayerTextDrawHide(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][139 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][149 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][159 + offset]);

        PlayerTextDrawColour(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]], 724315545);

        PlayerTextDrawShow(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][139 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][149 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][159 + offset]);
    }

    if (slotID != kChest_InvalidSlotID) {
        new offset = slotID % kChest_SlotsPerPage;

        PlayerTextDrawHide(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][139 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][149 + offset]);
        PlayerTextDrawHide(playerid, gPTDs[playerid][159 + offset]);

        PlayerTextDrawColour(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]], 0x0E73FE64);

        PlayerTextDrawShow(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][139 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][149 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][159 + offset]);
    }

    gPChestSlotSelected[playerid] = slotID;
}

static SelectChestPage(playerid, page) {
    SelectChestSlot(playerid, kChest_InvalidSlotID);

    gPCurChestPage[playerid] = page;

    for (new i; i < kChest_SlotsPerPage; ++i)
        UpdateChestSlotTDs(playerid, kChest_SlotsPerPage * page + i);

    PlayerTextDrawSetString(playerid, gPTDs[playerid][106], "%d/2", page + 1);
}

static UpdateChestSlotTDs(playerid, slotID) {
    new page = slotID / kChest_SlotsPerPage;

    if (page != gPCurChestPage[playerid])
        return;

    new chestID = gPChestID[playerid];
    new item = gChests[chestID][sChest_Items][slotID];
    new offset = slotID % kChest_SlotsPerPage;

    PlayerTextDrawHide(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]]);
    PlayerTextDrawHide(playerid, gPTDs[playerid][139 + offset]);

    if (item != kItem_None) {
        new itemPreviewModel;
        new Float:itemPreviewRotX;
        new Float:itemPreviewRotY;
        new Float:itemPreviewRotZ;
        new Float:itemPreviewZoom;

        Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

        PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][139 + offset], itemPreviewModel);
        PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][139 + offset], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);
    
        PlayerTextDrawSetString(playerid, gPTDs[playerid][149 + offset], Item_GetName(item));
        PlayerTextDrawSetString(playerid, gPTDs[playerid][159 + offset], "%dx", gChests[chestID][sChest_Amount][slotID]);
    }
    else {
        PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][139 + offset], kModelNone);
        PlayerTextDrawSetString(playerid, gPTDs[playerid][149 + offset], "");
        PlayerTextDrawSetString(playerid, gPTDs[playerid][159 + offset], "");
    }

    PlayerTextDrawShow(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[offset]]);
    PlayerTextDrawShow(playerid, gPTDs[playerid][139 + offset]);
}

/* -------------------------------- --------- -------------------------------- */

static CreateTDs(playerid) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, -93.000, 0.000, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][0], 0.300, 56.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], -1);
    PlayerTextDrawUseBox(playerid, gPTDs[playerid][0], true);
    PlayerTextDrawBoxColour(playerid, gPTDs[playerid][0], 454761269);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 148.899, 131.000, "INVENTARIO");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][1], 0.209, 1.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 149.199, 142.199, "Bem vindo ao seu inventario :)");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][2], 0.128, 0.777);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 149.199, 153.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 176.899, 1.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 149.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 149.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 185.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 185.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 221.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 221.996, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 257.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 257.997, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][11], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 293.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][12], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][12], true);

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 293.997, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][13], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 149.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][14], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 149.998, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][15], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 185.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][16], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 185.998, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][17], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 221.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][18], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 221.996, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 257.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 257.997, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][21], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], true);

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 293.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][22], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 293.997, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][23], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 149.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][24], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 149.998, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][25], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 185.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][26], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][26], true);

    gPTDs[playerid][27] = CreatePlayerTextDraw(playerid, 185.998, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][27], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][27], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][27], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][27], true);

    gPTDs[playerid][28] = CreatePlayerTextDraw(playerid, 221.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][28], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][28], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][28], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][28], true);

    gPTDs[playerid][29] = CreatePlayerTextDraw(playerid, 221.996, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][29], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][29], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][29], true);

    gPTDs[playerid][30] = CreatePlayerTextDraw(playerid, 257.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][30], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][30], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][30], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][30], true);

    gPTDs[playerid][31] = CreatePlayerTextDraw(playerid, 257.997, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][31], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][31], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][31], true);

    gPTDs[playerid][32] = CreatePlayerTextDraw(playerid, 293.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][32], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][32], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][32], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][32], true);

    gPTDs[playerid][33] = CreatePlayerTextDraw(playerid, 293.997, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][33], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][33], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][33], true);

    gPTDs[playerid][34] = CreatePlayerTextDraw(playerid, 149.199, 300.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][34], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][34], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][34], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][34], true);

    gPTDs[playerid][35] = CreatePlayerTextDraw(playerid, 149.998, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][35], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][35], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][35], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][35], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][35], true);

    gPTDs[playerid][36] = CreatePlayerTextDraw(playerid, 185.199, 300.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][36], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][36], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][36], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][36], true);

    gPTDs[playerid][37] = CreatePlayerTextDraw(playerid, 185.998, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][37], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][37], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][37], true);

    gPTDs[playerid][38] = CreatePlayerTextDraw(playerid, 221.199, 300.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][38], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][38], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][38], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][38], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][38], true);

    gPTDs[playerid][39] = CreatePlayerTextDraw(playerid, 221.996, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][39], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][39], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][39], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][39], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][39], true);

    gPTDs[playerid][40] = CreatePlayerTextDraw(playerid, 257.199, 300.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][40], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][40], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][40], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][40], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][40], true);

    gPTDs[playerid][41] = CreatePlayerTextDraw(playerid, 257.997, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][41], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][41], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][41], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][41], true);

    gPTDs[playerid][42] = CreatePlayerTextDraw(playerid, 293.199, 300.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][42], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][42], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][42], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][42], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][42], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][42], true);

    gPTDs[playerid][43] = CreatePlayerTextDraw(playerid, 293.997, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][43], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][43], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][43], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][43], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][43], true);

    gPTDs[playerid][44] = CreatePlayerTextDraw(playerid, 153.000, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][44], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][44], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][44], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][44], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][44], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][44], 0, 0);

    gPTDs[playerid][45] = CreatePlayerTextDraw(playerid, 188.699, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][45], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][45], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][45], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][45], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][45], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][45], 0, 0);

    gPTDs[playerid][46] = CreatePlayerTextDraw(playerid, 224.699, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][46], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][46], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][46], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][46], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][46], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][46], 0, 0);

    gPTDs[playerid][47] = CreatePlayerTextDraw(playerid, 260.898, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][47], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][47], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][47], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][47], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][47], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][47], 0, 0);

    gPTDs[playerid][48] = CreatePlayerTextDraw(playerid, 297.000, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][48], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][48], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][48], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][48], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][48], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][48], 0, 0);

    gPTDs[playerid][49] = CreatePlayerTextDraw(playerid, 153.000, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][49], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][49], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][49], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][49], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][49], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][49], 0, 0);

    gPTDs[playerid][50] = CreatePlayerTextDraw(playerid, 188.699, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][50], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][50], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][50], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][50], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][50], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][50], 0, 0);

    gPTDs[playerid][51] = CreatePlayerTextDraw(playerid, 224.699, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][51], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][51], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][51], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][51], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][51], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][51], 0, 0);

    gPTDs[playerid][52] = CreatePlayerTextDraw(playerid, 260.898, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][52], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][52], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][52], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][52], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][52], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][52], 0, 0);

    gPTDs[playerid][53] = CreatePlayerTextDraw(playerid, 297.000, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][53], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][53], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][53], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][53], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][53], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][53], 0, 0);

    gPTDs[playerid][54] = CreatePlayerTextDraw(playerid, 153.000, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][54], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][54], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][54], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][54], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][54], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][54], 0, 0);

    gPTDs[playerid][55] = CreatePlayerTextDraw(playerid, 188.699, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][55], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][55], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][55], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][55], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][55], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][55], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][55], 0, 0);

    gPTDs[playerid][56] = CreatePlayerTextDraw(playerid, 224.699, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][56], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][56], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][56], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][56], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][56], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][56], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][56], 0, 0);

    gPTDs[playerid][57] = CreatePlayerTextDraw(playerid, 260.898, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][57], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][57], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][57], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][57], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][57], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][57], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][57], 0, 0);

    gPTDs[playerid][58] = CreatePlayerTextDraw(playerid, 297.000, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][58], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][58], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][58], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][58], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][58], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][58], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][58], 0, 0);

    gPTDs[playerid][59] = CreatePlayerTextDraw(playerid, 153.000, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][59], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][59], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][59], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][59], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][59], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][59], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][59], 0, 0);

    gPTDs[playerid][60] = CreatePlayerTextDraw(playerid, 188.699, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][60], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][60], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][60], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][60], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][60], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][60], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][60], 0, 0);

    gPTDs[playerid][61] = CreatePlayerTextDraw(playerid, 224.699, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][61], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][61], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][61], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][61], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][61], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][61], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][61], 0, 0);

    gPTDs[playerid][62] = CreatePlayerTextDraw(playerid, 260.898, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][62], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][62], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][62], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][62], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][62], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][62], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][62], 0, 0);

    gPTDs[playerid][63] = CreatePlayerTextDraw(playerid, 297.000, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][63], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][63], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][63], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][63], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][63], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][63], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][63], 0, 0);

    gPTDs[playerid][64] = CreatePlayerTextDraw(playerid, 166.199, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][64], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][64], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][64], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][64], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][64], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][64], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][64], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][64], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][64], true);

    gPTDs[playerid][65] = CreatePlayerTextDraw(playerid, 202.100, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][65], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][65], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][65], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][65], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][65], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][65], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][65], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][65], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][65], true);

    gPTDs[playerid][66] = CreatePlayerTextDraw(playerid, 238.199, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][66], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][66], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][66], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][66], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][66], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][66], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][66], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][66], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][66], true);

    gPTDs[playerid][67] = CreatePlayerTextDraw(playerid, 274.200, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][67], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][67], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][67], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][67], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][67], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][67], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][67], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][67], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][67], true);

    gPTDs[playerid][68] = CreatePlayerTextDraw(playerid, 310.200, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][68], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][68], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][68], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][68], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][68], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][68], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][68], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][68], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][68], true);

    gPTDs[playerid][69] = CreatePlayerTextDraw(playerid, 166.199, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][69], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][69], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][69], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][69], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][69], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][69], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][69], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][69], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][69], true);

    gPTDs[playerid][70] = CreatePlayerTextDraw(playerid, 202.100, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][70], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][70], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][70], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][70], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][70], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][70], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][70], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][70], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][70], true);

    gPTDs[playerid][71] = CreatePlayerTextDraw(playerid, 238.199, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][71], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][71], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][71], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][71], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][71], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][71], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][71], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][71], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][71], true);

    gPTDs[playerid][72] = CreatePlayerTextDraw(playerid, 274.200, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][72], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][72], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][72], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][72], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][72], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][72], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][72], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][72], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][72], true);

    gPTDs[playerid][73] = CreatePlayerTextDraw(playerid, 310.200, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][73], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][73], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][73], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][73], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][73], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][73], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][73], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][73], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][73], true);

    gPTDs[playerid][74] = CreatePlayerTextDraw(playerid, 166.199, 286.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][74], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][74], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][74], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][74], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][74], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][74], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][74], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][74], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][74], true);

    gPTDs[playerid][75] = CreatePlayerTextDraw(playerid, 202.100, 286.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][75], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][75], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][75], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][75], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][75], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][75], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][75], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][75], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][75], true);

    gPTDs[playerid][76] = CreatePlayerTextDraw(playerid, 238.199, 286.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][76], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][76], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][76], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][76], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][76], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][76], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][76], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][76], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][76], true);

    gPTDs[playerid][77] = CreatePlayerTextDraw(playerid, 274.200, 286.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][77], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][77], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][77], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][77], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][77], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][77], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][77], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][77], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][77], true);

    gPTDs[playerid][78] = CreatePlayerTextDraw(playerid, 310.200, 286.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][78], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][78], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][78], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][78], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][78], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][78], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][78], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][78], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][78], true);

    gPTDs[playerid][79] = CreatePlayerTextDraw(playerid, 166.199, 333.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][79], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][79], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][79], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][79], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][79], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][79], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][79], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][79], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][79], true);

    gPTDs[playerid][80] = CreatePlayerTextDraw(playerid, 202.100, 333.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][80], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][80], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][80], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][80], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][80], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][80], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][80], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][80], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][80], true);

    gPTDs[playerid][81] = CreatePlayerTextDraw(playerid, 238.199, 333.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][81], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][81], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][81], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][81], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][81], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][81], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][81], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][81], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][81], true);

    gPTDs[playerid][82] = CreatePlayerTextDraw(playerid, 274.200, 333.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][82], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][82], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][82], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][82], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][82], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][82], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][82], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][82], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][82], true);

    gPTDs[playerid][83] = CreatePlayerTextDraw(playerid, 310.200, 333.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][83], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][83], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][83], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][83], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][83], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][83], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][83], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][83], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][83], true);

    gPTDs[playerid][84] = CreatePlayerTextDraw(playerid, 152.000, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][84], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][84], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][84], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][84], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][84], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][84], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][84], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][84], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][84], true);

    gPTDs[playerid][85] = CreatePlayerTextDraw(playerid, 187.897, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][85], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][85], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][85], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][85], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][85], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][85], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][85], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][85], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][85], true);

    gPTDs[playerid][86] = CreatePlayerTextDraw(playerid, 223.600, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][86], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][86], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][86], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][86], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][86], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][86], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][86], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][86], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][86], true);

    gPTDs[playerid][87] = CreatePlayerTextDraw(playerid, 259.700, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][87], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][87], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][87], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][87], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][87], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][87], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][87], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][87], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][87], true);

    gPTDs[playerid][88] = CreatePlayerTextDraw(playerid, 295.700, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][88], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][88], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][88], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][88], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][88], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][88], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][88], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][88], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][88], true);

    gPTDs[playerid][89] = CreatePlayerTextDraw(playerid, 152.000, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][89], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][89], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][89], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][89], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][89], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][89], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][89], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][89], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][89], true);

    gPTDs[playerid][90] = CreatePlayerTextDraw(playerid, 187.897, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][90], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][90], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][90], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][90], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][90], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][90], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][90], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][90], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][90], true);

    gPTDs[playerid][91] = CreatePlayerTextDraw(playerid, 223.600, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][91], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][91], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][91], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][91], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][91], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][91], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][91], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][91], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][91], true);

    gPTDs[playerid][92] = CreatePlayerTextDraw(playerid, 259.700, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][92], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][92], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][92], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][92], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][92], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][92], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][92], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][92], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][92], true);

    gPTDs[playerid][93] = CreatePlayerTextDraw(playerid, 295.700, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][93], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][93], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][93], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][93], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][93], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][93], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][93], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][93], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][93], true);

    gPTDs[playerid][94] = CreatePlayerTextDraw(playerid, 152.000, 257.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][94], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][94], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][94], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][94], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][94], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][94], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][94], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][94], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][94], true);

    gPTDs[playerid][95] = CreatePlayerTextDraw(playerid, 187.897, 257.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][95], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][95], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][95], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][95], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][95], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][95], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][95], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][95], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][95], true);

    gPTDs[playerid][96] = CreatePlayerTextDraw(playerid, 223.600, 257.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][96], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][96], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][96], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][96], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][96], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][96], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][96], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][96], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][96], true);

    gPTDs[playerid][97] = CreatePlayerTextDraw(playerid, 259.700, 257.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][97], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][97], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][97], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][97], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][97], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][97], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][97], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][97], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][97], true);

    gPTDs[playerid][98] = CreatePlayerTextDraw(playerid, 295.700, 257.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][98], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][98], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][98], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][98], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][98], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][98], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][98], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][98], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][98], true);

    gPTDs[playerid][99] = CreatePlayerTextDraw(playerid, 152.000, 304.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][99], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][99], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][99], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][99], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][99], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][99], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][99], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][99], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][99], true);

    gPTDs[playerid][100] = CreatePlayerTextDraw(playerid, 187.897, 304.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][100], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][100], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][100], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][100], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][100], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][100], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][100], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][100], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][100], true);

    gPTDs[playerid][101] = CreatePlayerTextDraw(playerid, 223.600, 304.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][101], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][101], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][101], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][101], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][101], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][101], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][101], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][101], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][101], true);

    gPTDs[playerid][102] = CreatePlayerTextDraw(playerid, 259.700, 304.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][102], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][102], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][102], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][102], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][102], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][102], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][102], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][102], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][102], true);

    gPTDs[playerid][103] = CreatePlayerTextDraw(playerid, 295.799, 304.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][103], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][103], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][103], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][103], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][103], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][103], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][103], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][103], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][103], true);

    gPTDs[playerid][104] = CreatePlayerTextDraw(playerid, 430.898, 255.798, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][104], 23.000, 28.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][104], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][104], 421141401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][104], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][104], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][104], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][104], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][104], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][104], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][104], "Chest_OnClickAdvanceChestPage", "i", 1);

    gPTDs[playerid][105] = CreatePlayerTextDraw(playerid, 440.299, 264.497, ">");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][105], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][105], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][105], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][105], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][105], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][105], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][105], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][105], true);

    gPTDs[playerid][106] = CreatePlayerTextDraw(playerid, 418.997, 264.497, "1/2");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][106], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][106], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][106], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][106], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][106], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][106], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][106], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][106], true);

    gPTDs[playerid][107] = CreatePlayerTextDraw(playerid, 244.798, 349.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][107], 23.000, 28.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][107], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][107], 421141401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][107], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][107], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][107], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][107], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][107], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][107], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][107], "Chest_OnClickAdvanceInvPage", "i", 1);

    gPTDs[playerid][108] = CreatePlayerTextDraw(playerid, 254.199, 358.497, ">");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][108], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][108], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][108], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][108], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][108], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][108], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][108], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][108], true);

    gPTDs[playerid][109] = CreatePlayerTextDraw(playerid, 231.397, 358.497, "1/3");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][109], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][109], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][109], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][109], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][109], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][109], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][109], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][109], true);

    gPTDs[playerid][110] = CreatePlayerTextDraw(playerid, 204.798, 349.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][110], 23.000, 28.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][110], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][110], 421141401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][110], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][110], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][110], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][110], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][110], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][110], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][110], "Chest_OnClickAdvanceInvPage", "i", 0);

    gPTDs[playerid][111] = CreatePlayerTextDraw(playerid, 213.397, 358.497, "<");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][111], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][111], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][111], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][111], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][111], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][111], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][111], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][111], true);

    gPTDs[playerid][112] = CreatePlayerTextDraw(playerid, 337.299, 131.000, "BAU");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][112], 0.209, 1.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][112], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][112], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][112], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][112], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][112], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][112], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][112], true);

    gPTDs[playerid][113] = CreatePlayerTextDraw(playerid, 337.599, 142.199, "" /* "Bem vindo ao bau da sua organizacao ;)" */);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][113], 0.128, 0.777);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][113], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][113], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][113], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][113], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][113], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][113], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][113], true);

    gPTDs[playerid][114] = CreatePlayerTextDraw(playerid, 337.199, 153.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][114], 176.899, 1.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][114], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][114], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][114], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][114], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][114], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][114], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][114], true);

    gPTDs[playerid][115] = CreatePlayerTextDraw(playerid, 337.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][115], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][115], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][115], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][115], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][115], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][115], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][115], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][115], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][115], true);

    gPTDs[playerid][116] = CreatePlayerTextDraw(playerid, 337.997, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][116], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][116], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][116], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][116], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][116], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][116], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][116], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][116], true);

    gPTDs[playerid][117] = CreatePlayerTextDraw(playerid, 373.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][117], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][117], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][117], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][117], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][117], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][117], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][117], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][117], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][117], true);

    gPTDs[playerid][118] = CreatePlayerTextDraw(playerid, 373.997, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][118], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][118], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][118], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][118], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][118], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][118], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][118], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][118], true);

    gPTDs[playerid][119] = CreatePlayerTextDraw(playerid, 409.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][119], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][119], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][119], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][119], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][119], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][119], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][119], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][119], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][119], true);

    gPTDs[playerid][120] = CreatePlayerTextDraw(playerid, 409.997, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][120], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][120], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][120], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][120], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][120], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][120], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][120], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][120], true);

    gPTDs[playerid][121] = CreatePlayerTextDraw(playerid, 445.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][121], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][121], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][121], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][121], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][121], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][121], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][121], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][121], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][121], true);

    gPTDs[playerid][122] = CreatePlayerTextDraw(playerid, 445.997, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][122], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][122], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][122], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][122], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][122], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][122], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][122], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][122], true);

    gPTDs[playerid][123] = CreatePlayerTextDraw(playerid, 481.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][123], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][123], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][123], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][123], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][123], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][123], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][123], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][123], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][123], true);

    gPTDs[playerid][124] = CreatePlayerTextDraw(playerid, 481.997, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][124], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][124], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][124], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][124], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][124], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][124], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][124], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][124], true);

    gPTDs[playerid][125] = CreatePlayerTextDraw(playerid, 337.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][125], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][125], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][125], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][125], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][125], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][125], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][125], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][125], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][125], true);

    gPTDs[playerid][126] = CreatePlayerTextDraw(playerid, 337.997, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][126], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][126], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][126], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][126], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][126], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][126], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][126], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][126], true);

    gPTDs[playerid][127] = CreatePlayerTextDraw(playerid, 501.100, 150.597, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][127], 15.798, -13.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][127], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][127], -16761208);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][127], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][127], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][127], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][127], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][127], true);

    gPTDs[playerid][128] = CreatePlayerTextDraw(playerid, 412.200, 100.300, "X");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][128], 0.180, 1.019);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][128], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][128], 0);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][128], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][128], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][128], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][128], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][128], true);

    gPTDs[playerid][129] = CreatePlayerTextDraw(playerid, 497.098, 129.696, "Fechar");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][129], 0.140, 0.970);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][129], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][129], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][129], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][129], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][129], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][129], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][129], true);

    gPTDs[playerid][130] = CreatePlayerTextDraw(playerid, 497.898, 120.695, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][130], 22.700, 27.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][130], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][130], -16761089);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][130], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][130], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][130], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][130], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][130], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][130], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][130], "Chest_CloseMenu");

    gPTDs[playerid][131] = CreatePlayerTextDraw(playerid, 373.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][131], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][131], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][131], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][131], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][131], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][131], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][131], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][131], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][131], true);

    gPTDs[playerid][132] = CreatePlayerTextDraw(playerid, 373.997, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][132], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][132], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][132], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][132], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][132], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][132], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][132], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][132], true);

    gPTDs[playerid][133] = CreatePlayerTextDraw(playerid, 409.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][133], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][133], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][133], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][133], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][133], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][133], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][133], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][133], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][133], true);

    gPTDs[playerid][134] = CreatePlayerTextDraw(playerid, 409.997, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][134], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][134], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][134], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][134], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][134], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][134], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][134], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][134], true);

    gPTDs[playerid][135] = CreatePlayerTextDraw(playerid, 445.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][135], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][135], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][135], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][135], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][135], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][135], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][135], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][135], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][135], true);

    gPTDs[playerid][136] = CreatePlayerTextDraw(playerid, 445.997, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][136], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][136], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][136], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][136], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][136], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][136], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][136], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][136], true);

    gPTDs[playerid][137] = CreatePlayerTextDraw(playerid, 481.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][137], 33.597, 43.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][137], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][137], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][137], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][137], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][137], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][137], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][137], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][137], true);

    gPTDs[playerid][138] = CreatePlayerTextDraw(playerid, 481.997, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][138], 32.199, 41.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][138], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][138], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][138], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][138], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][138], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][138], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][138], true);

    gPTDs[playerid][139] = CreatePlayerTextDraw(playerid, 341.000, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][139], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][139], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][139], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][139], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][139], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][139], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][139], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][139], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][139], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][139], 0, 0);

    gPTDs[playerid][140] = CreatePlayerTextDraw(playerid, 376.700, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][140], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][140], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][140], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][140], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][140], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][140], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][140], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][140], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][140], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][140], 0, 0);

    gPTDs[playerid][141] = CreatePlayerTextDraw(playerid, 412.700, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][141], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][141], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][141], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][141], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][141], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][141], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][141], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][141], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][141], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][141], 0, 0);

    gPTDs[playerid][142] = CreatePlayerTextDraw(playerid, 448.898, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][142], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][142], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][142], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][142], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][142], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][142], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][142], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][142], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][142], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][142], 0, 0);

    gPTDs[playerid][143] = CreatePlayerTextDraw(playerid, 485.000, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][143], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][143], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][143], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][143], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][143], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][143], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][143], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][143], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][143], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][143], 0, 0);

    gPTDs[playerid][144] = CreatePlayerTextDraw(playerid, 341.000, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][144], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][144], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][144], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][144], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][144], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][144], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][144], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][144], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][144], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][144], 0, 0);

    gPTDs[playerid][145] = CreatePlayerTextDraw(playerid, 376.700, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][145], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][145], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][145], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][145], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][145], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][145], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][145], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][145], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][145], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][145], 0, 0);

    gPTDs[playerid][146] = CreatePlayerTextDraw(playerid, 412.700, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][146], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][146], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][146], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][146], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][146], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][146], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][146], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][146], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][146], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][146], 0, 0);

    gPTDs[playerid][147] = CreatePlayerTextDraw(playerid, 448.898, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][147], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][147], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][147], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][147], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][147], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][147], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][147], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][147], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][147], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][147], 0, 0);

    gPTDs[playerid][148] = CreatePlayerTextDraw(playerid, 485.000, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][148], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][148], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][148], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][148], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][148], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][148], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][148], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][148], false);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][148], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][148], 0, 0);

    gPTDs[playerid][149] = CreatePlayerTextDraw(playerid, 354.199, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][149], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][149], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][149], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][149], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][149], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][149], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][149], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][149], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][149], true);

    gPTDs[playerid][150] = CreatePlayerTextDraw(playerid, 390.100, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][150], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][150], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][150], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][150], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][150], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][150], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][150], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][150], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][150], true);

    gPTDs[playerid][151] = CreatePlayerTextDraw(playerid, 426.200, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][151], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][151], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][151], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][151], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][151], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][151], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][151], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][151], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][151], true);

    gPTDs[playerid][152] = CreatePlayerTextDraw(playerid, 462.200, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][152], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][152], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][152], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][152], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][152], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][152], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][152], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][152], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][152], true);

    gPTDs[playerid][153] = CreatePlayerTextDraw(playerid, 498.200, 192.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][153], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][153], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][153], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][153], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][153], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][153], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][153], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][153], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][153], true);

    gPTDs[playerid][154] = CreatePlayerTextDraw(playerid, 354.199, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][154], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][154], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][154], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][154], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][154], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][154], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][154], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][154], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][154], true);

    gPTDs[playerid][155] = CreatePlayerTextDraw(playerid, 390.100, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][155], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][155], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][155], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][155], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][155], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][155], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][155], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][155], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][155], true);

    gPTDs[playerid][156] = CreatePlayerTextDraw(playerid, 426.200, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][156], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][156], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][156], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][156], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][156], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][156], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][156], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][156], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][156], true);

    gPTDs[playerid][157] = CreatePlayerTextDraw(playerid, 462.200, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][157], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][157], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][157], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][157], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][157], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][157], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][157], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][157], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][157], true);

    gPTDs[playerid][158] = CreatePlayerTextDraw(playerid, 498.200, 239.600, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][158], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][158], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][158], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][158], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][158], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][158], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][158], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][158], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][158], true);

    gPTDs[playerid][159] = CreatePlayerTextDraw(playerid, 340.000, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][159], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][159], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][159], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][159], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][159], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][159], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][159], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][159], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][159], true);

    gPTDs[playerid][160] = CreatePlayerTextDraw(playerid, 375.898, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][160], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][160], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][160], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][160], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][160], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][160], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][160], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][160], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][160], true);

    gPTDs[playerid][161] = CreatePlayerTextDraw(playerid, 411.600, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][161], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][161], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][161], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][161], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][161], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][161], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][161], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][161], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][161], true);

    gPTDs[playerid][162] = CreatePlayerTextDraw(playerid, 447.700, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][162], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][162], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][162], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][162], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][162], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][162], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][162], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][162], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][162], true);

    gPTDs[playerid][163] = CreatePlayerTextDraw(playerid, 483.700, 163.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][163], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][163], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][163], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][163], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][163], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][163], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][163], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][163], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][163], true);

    gPTDs[playerid][164] = CreatePlayerTextDraw(playerid, 340.000, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][164], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][164], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][164], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][164], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][164], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][164], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][164], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][164], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][164], true);

    gPTDs[playerid][165] = CreatePlayerTextDraw(playerid, 375.898, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][165], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][165], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][165], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][165], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][165], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][165], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][165], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][165], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][165], true);

    gPTDs[playerid][166] = CreatePlayerTextDraw(playerid, 411.600, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][166], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][166], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][166], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][166], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][166], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][166], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][166], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][166], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][166], true);

    gPTDs[playerid][167] = CreatePlayerTextDraw(playerid, 447.700, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][167], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][167], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][167], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][167], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][167], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][167], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][167], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][167], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][167], true);

    gPTDs[playerid][168] = CreatePlayerTextDraw(playerid, 483.700, 210.000, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][168], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][168], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][168], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][168], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][168], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][168], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][168], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][168], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][168], true);

    gPTDs[playerid][169] = CreatePlayerTextDraw(playerid, 394.799, 255.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][169], 23.000, 28.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][169], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][169], 421141401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][169], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][169], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][169], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][169], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][169], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][169], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][169], "Chest_OnClickAdvanceChestPage", "i", 0);

    gPTDs[playerid][170] = CreatePlayerTextDraw(playerid, 403.497, 264.497, "<");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][170], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][170], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][170], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][170], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][170], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][170], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][170], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][170], true);

    gPTDs[playerid][171] = CreatePlayerTextDraw(playerid, 507.098, 129.300, "X");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][171], 0.180, 1.019);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][171], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][171], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][171], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][171], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][171], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][171], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][171], true);

    for (new i ; i < sizeof kIndicesOfSelectableInvSlots; ++i)
        PlayerTextDrawSetClick(playerid, gPTDs[playerid][kIndicesOfSelectableInvSlots[i]], "Chest_OnClickInventorySlot", "i", i);

    for (new i ; i < sizeof kIndicesOfSelectableChestSlots; ++i)
        PlayerTextDrawSetClick(playerid, gPTDs[playerid][kIndicesOfSelectableChestSlots[i]], "Chest_OnClickChestSlot", "i", i);
}
