/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

new bool:InvJackAb[MAX_PLAYERS];
/* ------------------------------------------------------------------------------------------------ */

static PlayerText:gPTDs[MAX_PLAYERS][131];

static gPCurPageIndex[MAX_PLAYERS];
static gPSlotSelected[MAX_PLAYERS];

static const kSlotsSelectableIndices[kInventory_NumSlotsPerPage] = {
    4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 42
};

/* ------------------------------------------------------------------------------------------------ */

hook OnDatabaseLoaded() {
    mysql_query_file(gDBHandle, "SQL/Inventory.sql", false);

    return 1;
}

hook OnAccountCreated(playerid, dbid) {
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "INSERT INTO Invs (ID) VALUES (%d)", dbid);
    mysql_tquery(gDBHandle, gQuery);
}

hook OnPlayerLogin(playerid) {
    gPCurPageIndex[playerid] = 0;
    gPSlotSelected[playerid] = kInventorySlot_InvalidID;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT * FROM Invs WHERE ID=%d", gPlayers[playerid][sPlayer_DBID]);
    mysql_tquery(gDBHandle, gQuery, "Inventory_OnDataLoaded", "i", playerid);

    return 1;
}

hook OnPlayerLoginDisconnect(playerid) {
    Inventory_SaveData(playerid);

    return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID || gPCarryItem[playerid] != kItem_None)
        return 1;

    if (PRESSED(KEY_NO)) {
		if(InvJackAb[playerid] == false) {
      	  Inventory_Open(playerid);
		} else { 
			Inventory_Close(playerid, false);
		}
	}
    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (Inventory_IsOpen(playerid))
        Inventory_Close(playerid, true);

    return 1;
}

hook SaveAll() {
    foreach (new playerid : Player) {
        if (gPlayers[playerid][sPlayer_DBID] != kPlayer_InvalidDBID)
            Inventory_SaveData(playerid);
    }

    return 1;
}

PUBLIC:Inventory_OnDataLoaded(playerid) {
    for (new i; i < kInventory_NumSlots; ++i)
        cache_get_value_index_int(0, 1 + i, gPInventoryItems[playerid][i]);

    for (new i; i < kInventory_NumSlots; ++i)
        cache_get_value_index_int(0, 1 + kInventory_NumSlots + i, gPInventoryItemsAmount[playerid][i]);

    CreateTDs(playerid);
    ChangePage(playerid, 0);
}

stock Inventory_SaveData(playerid) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "UPDATE Invs SET "      \
            "I0=%d,A0=%d,"      \
            "I1=%d,A1=%d,"      \
            "I2=%d,A2=%d,"      \
            "I3=%d,A3=%d,"      \
            "I4=%d,A4=%d,"      \
            "I5=%d,A5=%d,"      \
            "I6=%d,A6=%d,"      \
            "I7=%d,A7=%d,"      \
            "I8=%d,A8=%d,"      \
            "I9=%d,A9=%d,"      \
            "I10=%d,A10=%d,"    \
            "I11=%d,A11=%d,"    \
            "I12=%d,A12=%d,"    \
            "I13=%d,A13=%d,"    \
            "I14=%d,A14=%d,"    \
            "I15=%d,A15=%d,"    \
            "I16=%d,A16=%d,"    \
            "I17=%d,A17=%d,"    \
            "I18=%d,A18=%d,"    \
            "I19=%d,A19=%d,"    \
            "I20=%d,A20=%d,"    \
            "I21=%d,A21=%d,"    \
            "I22=%d,A22=%d,"    \
            "I23=%d,A23=%d,"    \
            "I24=%d,A24=%d,"    \
            "I25=%d,A25=%d,"    \
            "I26=%d,A26=%d,"    \
            "I27=%d,A27=%d,"    \
            "I28=%d,A28=%d,"    \
            "I29=%d,A29=%d,"    \
            "I30=%d,A30=%d,"    \
            "I31=%d,A31=%d,"    \
            "I32=%d,A32=%d,"    \
            "I33=%d,A33=%d,"    \
            "I34=%d,A34=%d,"    \
            "I35=%d,A35=%d,"    \
            "I36=%d,A36=%d,"    \
            "I37=%d,A37=%d,"    \
            "I38=%d,A38=%d,"    \
            "I39=%d,A39=%d,"    \
            "I40=%d,A40=%d,"    \
            "I41=%d,A41=%d,"    \
            "I42=%d,A42=%d,"    \
            "I43=%d,A43=%d,"    \
            "I44=%d,A44=%d,"    \
            "I45=%d,A45=%d,"    \
            "I46=%d,A46=%d,"    \
            "I47=%d,A47=%d,"    \
            "I48=%d,A48=%d,"    \
            "I49=%d,A49=%d,"    \
            "I50=%d,A50=%d,"    \
            "I51=%d,A51=%d,"    \
            "I52=%d,A52=%d,"    \
            "I53=%d,A53=%d,"    \
            "I54=%d,A54=%d,"    \
            "I55=%d,A55=%d,"    \
            "I56=%d,A56=%d,"    \
            "I57=%d,A57=%d,"    \
            "I58=%d,A58=%d,"    \
            "I59=%d,A59=%d "    \
        "WHERE ID=%d",

        gPInventoryItems[playerid][0], gPInventoryItemsAmount[playerid][0],
        gPInventoryItems[playerid][1], gPInventoryItemsAmount[playerid][1],
        gPInventoryItems[playerid][2], gPInventoryItemsAmount[playerid][2],
        gPInventoryItems[playerid][3], gPInventoryItemsAmount[playerid][3],
        gPInventoryItems[playerid][4], gPInventoryItemsAmount[playerid][4],
        gPInventoryItems[playerid][5], gPInventoryItemsAmount[playerid][5],
        gPInventoryItems[playerid][6], gPInventoryItemsAmount[playerid][6],
        gPInventoryItems[playerid][7], gPInventoryItemsAmount[playerid][7],
        gPInventoryItems[playerid][8], gPInventoryItemsAmount[playerid][8],
        gPInventoryItems[playerid][9], gPInventoryItemsAmount[playerid][9],
        gPInventoryItems[playerid][10], gPInventoryItemsAmount[playerid][10],
        gPInventoryItems[playerid][11], gPInventoryItemsAmount[playerid][11],
        gPInventoryItems[playerid][12], gPInventoryItemsAmount[playerid][12],
        gPInventoryItems[playerid][13], gPInventoryItemsAmount[playerid][13],
        gPInventoryItems[playerid][14], gPInventoryItemsAmount[playerid][14],
        gPInventoryItems[playerid][15], gPInventoryItemsAmount[playerid][15],
        gPInventoryItems[playerid][16], gPInventoryItemsAmount[playerid][16],
        gPInventoryItems[playerid][17], gPInventoryItemsAmount[playerid][17],
        gPInventoryItems[playerid][18], gPInventoryItemsAmount[playerid][18],
        gPInventoryItems[playerid][19], gPInventoryItemsAmount[playerid][19],
        gPInventoryItems[playerid][20], gPInventoryItemsAmount[playerid][20],
        gPInventoryItems[playerid][21], gPInventoryItemsAmount[playerid][21],
        gPInventoryItems[playerid][22], gPInventoryItemsAmount[playerid][22],
        gPInventoryItems[playerid][23], gPInventoryItemsAmount[playerid][23],
        gPInventoryItems[playerid][24], gPInventoryItemsAmount[playerid][24],
        gPInventoryItems[playerid][25], gPInventoryItemsAmount[playerid][25],
        gPInventoryItems[playerid][26], gPInventoryItemsAmount[playerid][26],
        gPInventoryItems[playerid][27], gPInventoryItemsAmount[playerid][27],
        gPInventoryItems[playerid][28], gPInventoryItemsAmount[playerid][28],
        gPInventoryItems[playerid][29], gPInventoryItemsAmount[playerid][29],
        gPInventoryItems[playerid][30], gPInventoryItemsAmount[playerid][30],
        gPInventoryItems[playerid][31], gPInventoryItemsAmount[playerid][31],
        gPInventoryItems[playerid][32], gPInventoryItemsAmount[playerid][32],
        gPInventoryItems[playerid][33], gPInventoryItemsAmount[playerid][33],
        gPInventoryItems[playerid][34], gPInventoryItemsAmount[playerid][34],
        gPInventoryItems[playerid][35], gPInventoryItemsAmount[playerid][35],
        gPInventoryItems[playerid][36], gPInventoryItemsAmount[playerid][36],
        gPInventoryItems[playerid][37], gPInventoryItemsAmount[playerid][37],
        gPInventoryItems[playerid][38], gPInventoryItemsAmount[playerid][38],
        gPInventoryItems[playerid][39], gPInventoryItemsAmount[playerid][39],
        gPInventoryItems[playerid][40], gPInventoryItemsAmount[playerid][40],
        gPInventoryItems[playerid][41], gPInventoryItemsAmount[playerid][41],
        gPInventoryItems[playerid][42], gPInventoryItemsAmount[playerid][42],
        gPInventoryItems[playerid][43], gPInventoryItemsAmount[playerid][43],
        gPInventoryItems[playerid][44], gPInventoryItemsAmount[playerid][44],
        gPInventoryItems[playerid][45], gPInventoryItemsAmount[playerid][45],
        gPInventoryItems[playerid][46], gPInventoryItemsAmount[playerid][46],
        gPInventoryItems[playerid][47], gPInventoryItemsAmount[playerid][47],
        gPInventoryItems[playerid][48], gPInventoryItemsAmount[playerid][48],
        gPInventoryItems[playerid][49], gPInventoryItemsAmount[playerid][49],
        gPInventoryItems[playerid][50], gPInventoryItemsAmount[playerid][50],
        gPInventoryItems[playerid][51], gPInventoryItemsAmount[playerid][51],
        gPInventoryItems[playerid][52], gPInventoryItemsAmount[playerid][52],
        gPInventoryItems[playerid][53], gPInventoryItemsAmount[playerid][53],
        gPInventoryItems[playerid][54], gPInventoryItemsAmount[playerid][54],
        gPInventoryItems[playerid][55], gPInventoryItemsAmount[playerid][55],
        gPInventoryItems[playerid][56], gPInventoryItemsAmount[playerid][56],
        gPInventoryItems[playerid][57], gPInventoryItemsAmount[playerid][57],
        gPInventoryItems[playerid][58], gPInventoryItemsAmount[playerid][58],
        gPInventoryItems[playerid][59], gPInventoryItemsAmount[playerid][59],
        gPlayers[playerid][sPlayer_DBID]
    );

    mysql_tquery(gDBHandle, gQuery);
}

stock Inventory_IsOpen(playerid) {
    // Certifique-se de que o jogador esteja conectado, pois `IsPlayerTextDrawVisible` SÓ pode ser usado. 
    // após a criação dos TextDraws em `OnPlayerLogin`. 
    if (!gPlayers[playerid][sPlayer_IsLogged])
        return 0;

    return IsPlayerTextDrawVisible(playerid, gPTDs[playerid][0]);
}

stock Inventory_Open(playerid) {
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        format(gHugeBuffer, kHugeBufferLength, "* %s abriu o inventário.", gPlayers[playerid][sPlayer_CharName]);
        Chat_SendLocal(COLOUR_WINS, gHugeBuffer, x, y, z, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
    }
	InvJackAb[playerid] = true;
    PlayerHud_Hide(playerid);

    // Avoid possible player errors.
    SelectSlot(playerid, kInventorySlot_InvalidID);

    if (gPCurPageIndex[playerid] != 0)
        ChangePage(playerid, 0);

    for (new i; i < 116; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    SelectTextDraw(playerid, 0x0E73FE99);
}

PUBLIC:Inventory_Close(playerid, bool:silence) {
    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawHide(playerid, gPTDs[playerid][i]);

    PlayerHud_Show(playerid);
	
	InvJackAb[playerid] = false;
	
    if (!silence) {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        format(gHugeBuffer, kHugeBufferLength, "* %s fechou o inventário.", gPlayers[playerid][sPlayer_CharName]);
        Chat_SendLocal(COLOUR_WINS, gHugeBuffer, x, y, z, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
    }
}

stock Inventory_GetFreeSlot(playerid) {
    for (new i; i < kInventory_NumSlots; ++i) {
        if (gPInventoryItemsAmount[playerid][i] != 0)
            continue;

        return i;
    }

    return kInventorySlot_InvalidID;
}

/// Inserts a new item into the inventory.
/// @returns The item slot on success or `kInventorySlot_InvalidID` if the inventory is full.
stock Inventory_AddItem(playerid, item, amount, bool:silent = false) {
    new slotID = kInventorySlot_InvalidID;

    for (new i; i < kInventory_NumSlots; ++i) {
        if (gPInventoryItems[playerid][i] == item) {
            slotID = i;
            break;
        }
    }

    if (slotID == kInventorySlot_InvalidID) {
        slotID = Inventory_GetFreeSlot(playerid);

        if (slotID == kInventorySlot_InvalidID)
            return kInventorySlot_InvalidID;

        InventorySlot_Set(playerid, slotID, item, amount);
    }
    else {
        InventorySlot_Set(playerid, slotID, item, gPInventoryItemsAmount[playerid][slotID] + amount);
    }

    if (!silent)
        InventoryItemNotification_Show(playerid, item, amount, 0x0E73FE99, "Adicionado");

    return slotID;
}

/// Sets an item and its amount in the specified slot.
stock InventorySlot_Set(playerid, slotID, item, amount) {
    if (amount < 1) {
        gPInventoryItems[playerid][slotID] = kItem_None;
        gPInventoryItemsAmount[playerid][slotID] = 0;
    }
    else {
        gPInventoryItems[playerid][slotID] = item;
        gPInventoryItemsAmount[playerid][slotID] = amount;
    }

    UpdateSlotTDs(playerid, slotID);
}

stock InventorySlot_Give(playerid, slotID, amount) {
    gPInventoryItemsAmount[playerid][slotID] += amount;

    if (amount > 0)
        InventoryItemNotification_Show(playerid, gPInventoryItems[playerid][slotID], amount, 0x0E73FE99, "Adicionado");
    else
        InventoryItemNotification_Show(playerid, gPInventoryItems[playerid][slotID], amount, 0xE5333399, "Removido");

    if (gPInventoryItemsAmount[playerid][slotID] < 1) {
        gPInventoryItems[playerid][slotID] = kItem_None;
        gPInventoryItemsAmount[playerid][slotID] = 0;
    }

    UpdateSlotTDs(playerid, slotID);
}

stock Inventory_HasItemClass(playerid, eItemClassID:classID) {
    for (new i; i < kInventory_NumSlots; ++i) {
        if (Item_GetClass(gPInventoryItems[playerid][i]) == classID)
            return 1;
    }

    return 0;
}

stock Inventory_FindItemSlot(playerid, item) {
    for (new i; i < kInventory_NumSlots; ++i) {
        if (gPInventoryItems[playerid][i] == item)
            return i;
    }

    return kInventorySlot_InvalidID;
}

static SelectSlot(playerid, slotID) {
    if (gPSlotSelected[playerid] != kInventorySlot_InvalidID) {
        new previousSlotID = gPSlotSelected[playerid];

        new PlayerText:textDraw
            = gPTDs[playerid][kSlotsSelectableIndices[previousSlotID % kInventory_NumSlotsPerPage]];

        PlayerTextDrawColour(playerid, textDraw, 724315545);

        if (Inventory_IsOpen(playerid)) {
            PlayerTextDrawHide(playerid, textDraw);
            PlayerTextDrawShow(playerid, textDraw);
        }
    }

    if (slotID != kInventorySlot_InvalidID) {
        new PlayerText:textDraw
            = gPTDs[playerid][kSlotsSelectableIndices[slotID % kInventory_NumSlotsPerPage]];

        PlayerTextDrawColour(playerid, textDraw, 0x0E73FE64);
        PlayerTextDrawShow(playerid, textDraw);

        if (!IsPlayerTextDrawVisible(playerid, gPTDs[playerid][116])) {
            for (new i = 116; i < sizeof gPTDs[]; ++i)
                PlayerTextDrawShow(playerid, gPTDs[playerid][i]);
        }

        UpdateSelectedSlotInfo(playerid, gPInventoryItems[playerid][slotID], gPInventoryItemsAmount[playerid][slotID]);
    }
    else {
        if (IsPlayerTextDrawVisible(playerid, gPTDs[playerid][116])) {
            for (new i = 116; i < sizeof gPTDs[]; ++i)
                PlayerTextDrawHide(playerid, gPTDs[playerid][i]);
        }

        UpdateSelectedSlotInfo(playerid, kItem_None, 0);
    }

    gPSlotSelected[playerid] = slotID;
}

static ChangePage(playerid, newPageIndex) {
    SelectSlot(playerid, kInventorySlot_InvalidID);

    gPCurPageIndex[playerid] = newPageIndex;

    for (new i; i < kInventory_NumSlotsPerPage; ++i)
        UpdateSlotTDs(playerid, newPageIndex * kInventory_NumSlotsPerPage + i);

    PlayerTextDrawSetString(playerid, gPTDs[playerid][109], "%d/3", newPageIndex + 1);
}

PUBLIC:Inventory_OnClickSlot(playerid, index) {
    new slotID = gPCurPageIndex[playerid] * kInventory_NumSlotsPerPage + index;

    SelectSlot(
        playerid,
        gPInventoryItems[playerid][slotID] == kItem_None ? kInventorySlot_InvalidID : slotID
    );
}

static UseSelectedItem(playerid, amount) {
    new slotID = gPSlotSelected[playerid];
    new item = gPInventoryItems[playerid][slotID];

    new amountToRemove = Item_Use(playerid, item, amount, 1, slotID);

    if (amountToRemove != 0) {
        gPInventoryItemsAmount[playerid][slotID] -= amountToRemove;
        InventoryItemNotification_Show(playerid, item, amount, 0xE5333399, "Removido");

        if (gPInventoryItemsAmount[playerid][slotID] < 1) {
            gPInventoryItems[playerid][slotID] = kItem_None;
            gPInventoryItemsAmount[playerid][slotID] = 0;
        }

        UpdateSlotTDs(playerid, slotID);
    }

    SelectSlot(playerid, kInventorySlot_InvalidID);
}

DIALOG:Inventory_SetAmountToUse(playerid, response, listitem, inputtext[]) {
    if (!response || gPSlotSelected[playerid] == kInventorySlot_InvalidID)
        return 1;

    new amount;

    if (sscanf(inputtext, "d", amount) || amount <= 0)
        return Notification_Show(playerid, eNotificationKind_Error, "QUANTIDADE INVALIDA");

    new slotID = gPSlotSelected[playerid];

    if (amount > gPInventoryItemsAmount[playerid][slotID])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM ESSA QUANTIDADE");

    UseSelectedItem(playerid, amount);

    return 1;
}

PUBLIC:Inventory_OnClickUse(playerid) {
    new slotID = gPSlotSelected[playerid];

    if (slotID == kInventorySlot_InvalidID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO SELECIONOU UM SLOT");

    if (gPInventoryItemsAmount[playerid][slotID] == 1)
        UseSelectedItem(playerid, 1);
    else
        DialogShow(playerid, Inventory_SetAmountToUse, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Quantidade", "Escreva a quantidade que você deseja usar.\nQuantidade disponível: %d", "Selecionar", "Cancelar", gPInventoryItemsAmount[playerid][slotID]);

    return 1;
}

DIALOG:Inventory_SendItem3(playerid, response, listitem, inputtext[]) {
    if (!response || gPSlotSelected[playerid] == kInventorySlot_InvalidID)
        return 1;

    new targetid = GetPVarInt(playerid, "TID");
    DeletePVar(playerid, "TID");

    CHECK_TARGET_ID(playerid, targetid);

    new amount = GetPVarInt(playerid, "TIDA");
    DeletePVar(playerid, "TIDA");

    new slotID = gPSlotSelected[playerid];

    if (Inventory_AddItem(targetid, gPInventoryItems[playerid][slotID], amount, true) == kInventorySlot_InvalidID)
        return Notification_Show(playerid, eNotificationKind_Error, "O INVENTARIO DO JOGADOR ESTA CHEIO");

    InventoryItemNotification_Show(playerid, gPInventoryItems[playerid][slotID], amount, 0xE5333399, "Enviado");
    InventoryItemNotification_Show(targetid, gPInventoryItems[playerid][slotID], amount, 0x0E73FE99, "Recebido");

    gPInventoryItemsAmount[playerid][slotID] -= amount;

    if (gPInventoryItemsAmount[playerid][slotID] < 1) {
        gPInventoryItems[playerid][slotID] = kItem_None;
        gPInventoryItemsAmount[playerid][slotID] = 0;
    }

    UpdateSlotTDs(playerid, slotID);

    return 1;
}

DIALOG:Inventory_SendItem2(playerid, response, listitem, inputtext[]) {
    if (!response || gPSlotSelected[playerid] == kInventorySlot_InvalidID)
        return 1;

    new targetid = GetPVarInt(playerid, "TID");
    CHECK_TARGET_ID(playerid, targetid);

    new amount;

    if (sscanf(inputtext, "d", amount) || amount <= 0)
        return Notification_Show(playerid, eNotificationKind_Error, "QUANTIDADE INVALIDA");

    new slotID = gPSlotSelected[playerid];

    if (amount > gPInventoryItemsAmount[playerid][slotID])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM ESSA QUANTIDADE");

    SetPVarInt(playerid, "TIDA", amount);
    DialogShow(playerid, Inventory_SendItem3, DIALOG_STYLE_MSGBOX, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Enviar", "Voce realmente quer enviar %d %s para o jogador %s?", "Enviar", "Cancelar", amount, Item_GetName(gPInventoryItems[playerid][slotID]), gPlayers[targetid][sPlayer_CharName]);

    return 1;
}

DIALOG:Inventory_SendItem1(playerid, response, listitem, inputtext[]) {
    if (!response || gPSlotSelected[playerid] == kInventorySlot_InvalidID)
        return 1;

    new targetid;

    if (sscanf(inputtext, "r", targetid))
        return Notification_Show(playerid, eNotificationKind_Error, "INPUT INVALIDO");

    CHECK_TARGET_ID(playerid, targetid);

    SetPVarInt(playerid, "TID", targetid);
    DialogShow(playerid, Inventory_SendItem2, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Enviar", "Escreva a quantidade que você deseja enviar.\nQuantidade disponível: %d", "Proximo", "Cancelar", gPInventoryItemsAmount[playerid][gPSlotSelected[playerid]]);

    return 1;
}

PUBLIC:Inventory_OnClickSend(playerid) {
    if (gPSlotSelected[playerid] == kInventorySlot_InvalidID)
        return 1;

    DialogShow(playerid, Inventory_SendItem1, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Enviar", "Digite o ID ou o nome da pessoa para quem você deseja enviar o item", "Proximo", "Cancelar");

    return 1;
}

DIALOG:Inventory_ConfirmItemDel(playerid, response, listitem, inputtext[]) {
    if (!response || gPSlotSelected[playerid] == kInventorySlot_InvalidID)
        return 1;

    new slotID = gPSlotSelected[playerid];

    InventoryItemNotification_Show(playerid, gPInventoryItems[playerid][slotID], gPInventoryItemsAmount[playerid][slotID], 0xE5333399, "Removido");
    InventorySlot_Set(playerid, slotID, kItem_None, 0);
    SelectSlot(playerid, kInventorySlot_InvalidID);

    return 1;
}

PUBLIC:Inventory_OnClickDelete(playerid) {
    if (gPSlotSelected[playerid] == kInventorySlot_InvalidID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO SELECIONOU UM SLOT");

    DialogShow(playerid, Inventory_ConfirmItemDel, DIALOG_STYLE_MSGBOX, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Excluir Item", "Você realmente deseja excluir o item?", "Confirmar", "Cancelar");

    return 1;
}

PUBLIC:Inventory_OnClickAdvance(playerid, bool:forward_) {
    new pageIndex = gPCurPageIndex[playerid];

    if (forward_) {
        ++pageIndex;

        if (pageIndex >= 3)
            pageIndex = 0;
    }
    else {
        --pageIndex;

        if (pageIndex < 0)
            pageIndex = 2;
    }

    ChangePage(playerid, pageIndex);
}

/// Updates the TextDraws of the specified slot.
static UpdateSlotTDs(playerid, slotID) {
    new slotPageIndex = slotID / kInventory_NumSlotsPerPage;

    if (gPCurPageIndex[playerid] != slotPageIndex)
        return;

    new item = gPInventoryItems[playerid][slotID];
    new offset = slotID % kInventory_NumSlotsPerPage;

    if (item != kItem_None) {
        new itemPreviewModel;
        new Float:itemPreviewRotX;
        new Float:itemPreviewRotY;
        new Float:itemPreviewRotZ;
        new Float:itemPreviewZoom;

        Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

        PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][44 + offset], itemPreviewModel);
        PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][44 + offset], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

        PlayerTextDrawSetString(playerid, gPTDs[playerid][64 + offset], "%s", Item_GetName(item));
        PlayerTextDrawSetString(playerid, gPTDs[playerid][84 + offset], "%dx", gPInventoryItemsAmount[playerid][slotID]);
    }
    else {
        PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][44 + offset], kModelNone);

        PlayerTextDrawSetString(playerid, gPTDs[playerid][64 + offset], "_");
        PlayerTextDrawSetString(playerid, gPTDs[playerid][84 + offset], "_");
    }

    if (Inventory_IsOpen(playerid)) {
        PlayerTextDrawHide(playerid, gPTDs[playerid][44 + offset]);
        PlayerTextDrawShow(playerid, gPTDs[playerid][44 + offset]);
    }
}

static UpdateSelectedSlotInfo(playerid, item, amount) {
    if (item == kItem_None)
        return;

    new itemPreviewModel;
    new Float:itemPreviewRotX;
    new Float:itemPreviewRotY;
    new Float:itemPreviewRotZ;
    new Float:itemPreviewZoom;

    Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][124], itemPreviewModel);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][124], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

    PlayerTextDrawSetString(playerid, gPTDs[playerid][119], Item_GetName(item));
    PlayerTextDrawSetString(playerid, gPTDs[playerid][121], "%dx", amount);

    PlayerTextDrawHide(playerid, gPTDs[playerid][124]);
    PlayerTextDrawShow(playerid, gPTDs[playerid][124]);
}

hook OnCancelDynamicTextDraw(playerid) {
    if (Inventory_IsOpen(playerid))
        Inventory_Close(playerid, false);

    return 1;
}

static CreateTDs(playerid) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, -23.000, 0.000, "_");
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

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 218.899, 131.000, "INVENTARIO");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][1], 0.209, 1.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 219.199, 142.199, "Bem vindo ao seu inventario :)");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][2], 0.128, 0.779);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 219.199, 153.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 176.899, 1.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 219.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 219.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 255.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 255.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 291.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 291.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 327.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 327.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][11], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 363.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][12], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][12], true);

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 363.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][13], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 219.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][14], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 219.998, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][15], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 255.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][16], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 255.998, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][17], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 291.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][18], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 291.998, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 327.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 327.998, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][21], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], true);

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 363.199, 206.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][22], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 363.998, 208.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][23], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 219.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][24], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 219.998, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][25], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 255.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][26], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][26], true);

    gPTDs[playerid][27] = CreatePlayerTextDraw(playerid, 255.998, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][27], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][27], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][27], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][27], true);

    gPTDs[playerid][28] = CreatePlayerTextDraw(playerid, 291.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][28], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][28], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][28], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][28], true);

    gPTDs[playerid][29] = CreatePlayerTextDraw(playerid, 291.998, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][29], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][29], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][29], true);

    gPTDs[playerid][30] = CreatePlayerTextDraw(playerid, 327.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][30], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][30], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][30], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][30], true);

    gPTDs[playerid][31] = CreatePlayerTextDraw(playerid, 327.998, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][31], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][31], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][31], true);

    gPTDs[playerid][32] = CreatePlayerTextDraw(playerid, 363.199, 253.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][32], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][32], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][32], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][32], true);

    gPTDs[playerid][33] = CreatePlayerTextDraw(playerid, 363.998, 255.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][33], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][33], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][33], true);

    gPTDs[playerid][34] = CreatePlayerTextDraw(playerid, 219.199, 300.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][34], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][34], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][34], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][34], true);

    gPTDs[playerid][35] = CreatePlayerTextDraw(playerid, 219.998, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][35], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][35], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][35], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][35], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][35], true);

    gPTDs[playerid][36] = CreatePlayerTextDraw(playerid, 255.199, 300.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][36], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][36], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][36], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][36], true);

    gPTDs[playerid][37] = CreatePlayerTextDraw(playerid, 255.998, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][37], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][37], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][37], true);

    gPTDs[playerid][38] = CreatePlayerTextDraw(playerid, 291.199, 300.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][38], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][38], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][38], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][38], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][38], true);

    gPTDs[playerid][39] = CreatePlayerTextDraw(playerid, 291.998, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][39], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][39], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][39], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][39], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][39], true);

    gPTDs[playerid][40] = CreatePlayerTextDraw(playerid, 327.199, 300.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][40], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][40], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][40], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][40], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][40], true);

    gPTDs[playerid][41] = CreatePlayerTextDraw(playerid, 327.998, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][41], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][41], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][41], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][41], true);

    gPTDs[playerid][42] = CreatePlayerTextDraw(playerid, 363.199, 300.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][42], 33.598, 43.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][42], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][42], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][42], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][42], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][42], true);

    gPTDs[playerid][43] = CreatePlayerTextDraw(playerid, 363.998, 302.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][43], 32.199, 41.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][43], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][43], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][43], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][43], true);

    gPTDs[playerid][44] = CreatePlayerTextDraw(playerid, 223.000, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][44], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][44], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][44], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][44], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][44], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][44], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][44], 0, 0);

    gPTDs[playerid][45] = CreatePlayerTextDraw(playerid, 258.700, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][45], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][45], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][45], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][45], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][45], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][45], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][45], 0, 0);

    gPTDs[playerid][46] = CreatePlayerTextDraw(playerid, 294.700, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][46], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][46], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][46], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][46], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][46], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][46], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][46], 0, 0);

    gPTDs[playerid][47] = CreatePlayerTextDraw(playerid, 330.899, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][47], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][47], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][47], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][47], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][47], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][47], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][47], 0, 0);

    gPTDs[playerid][48] = CreatePlayerTextDraw(playerid, 367.000, 169.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][48], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][48], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][48], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][48], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][48], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][48], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][48], 0, 0);

    gPTDs[playerid][49] = CreatePlayerTextDraw(playerid, 223.000, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][49], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][49], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][49], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][49], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][49], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][49], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][49], 0, 0);

    gPTDs[playerid][50] = CreatePlayerTextDraw(playerid, 258.700, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][50], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][50], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][50], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][50], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][50], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][50], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][50], 0, 0);

    gPTDs[playerid][51] = CreatePlayerTextDraw(playerid, 294.700, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][51], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][51], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][51], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][51], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][51], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][51], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][51], 0, 0);

    gPTDs[playerid][52] = CreatePlayerTextDraw(playerid, 330.899, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][52], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][52], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][52], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][52], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][52], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][52], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][52], 0, 0);

    gPTDs[playerid][53] = CreatePlayerTextDraw(playerid, 367.000, 216.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][53], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][53], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][53], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][53], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][53], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][53], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][53], 0, 0);

    gPTDs[playerid][54] = CreatePlayerTextDraw(playerid, 223.000, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][54], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][54], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][54], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][54], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][54], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][54], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][54], 0, 0);

    gPTDs[playerid][55] = CreatePlayerTextDraw(playerid, 258.700, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][55], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][55], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][55], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][55], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][55], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][55], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][55], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][55], 0, 0);

    gPTDs[playerid][56] = CreatePlayerTextDraw(playerid, 294.700, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][56], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][56], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][56], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][56], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][56], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][56], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][56], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][56], 0, 0);

    gPTDs[playerid][57] = CreatePlayerTextDraw(playerid, 330.899, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][57], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][57], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][57], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][57], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][57], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][57], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][57], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][57], 0, 0);

    gPTDs[playerid][58] = CreatePlayerTextDraw(playerid, 367.000, 264.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][58], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][58], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][58], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][58], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][58], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][58], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][58], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][58], 0, 0);

    gPTDs[playerid][59] = CreatePlayerTextDraw(playerid, 223.000, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][59], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][59], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][59], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][59], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][59], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][59], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][59], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][59], 0, 0);

    gPTDs[playerid][60] = CreatePlayerTextDraw(playerid, 258.700, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][60], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][60], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][60], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][60], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][60], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][60], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][60], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][60], 0, 0);

    gPTDs[playerid][61] = CreatePlayerTextDraw(playerid, 294.700, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][61], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][61], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][61], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][61], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][61], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][61], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][61], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][61], 0, 0);

    gPTDs[playerid][62] = CreatePlayerTextDraw(playerid, 330.899, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][62], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][62], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][62], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][62], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][62], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][62], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][62], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][62], 0, 0);

    gPTDs[playerid][63] = CreatePlayerTextDraw(playerid, 367.000, 310.398, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][63], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][63], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][63], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][63], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][63], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][63], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][63], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][63], 0, 0);

    gPTDs[playerid][64] = CreatePlayerTextDraw(playerid, 236.199, 192.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][64], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][64], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][64], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][64], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][64], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][64], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][64], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][64], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][64], true);

    gPTDs[playerid][65] = CreatePlayerTextDraw(playerid, 272.100, 192.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][65], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][65], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][65], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][65], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][65], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][65], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][65], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][65], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][65], true);

    gPTDs[playerid][66] = CreatePlayerTextDraw(playerid, 308.200, 192.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][66], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][66], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][66], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][66], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][66], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][66], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][66], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][66], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][66], true);

    gPTDs[playerid][67] = CreatePlayerTextDraw(playerid, 344.200, 192.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][67], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][67], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][67], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][67], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][67], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][67], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][67], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][67], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][67], true);

    gPTDs[playerid][68] = CreatePlayerTextDraw(playerid, 380.200, 192.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][68], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][68], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][68], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][68], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][68], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][68], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][68], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][68], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][68], true);

    gPTDs[playerid][69] = CreatePlayerTextDraw(playerid, 236.199, 239.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][69], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][69], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][69], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][69], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][69], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][69], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][69], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][69], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][69], true);

    gPTDs[playerid][70] = CreatePlayerTextDraw(playerid, 272.100, 239.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][70], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][70], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][70], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][70], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][70], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][70], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][70], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][70], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][70], true);

    gPTDs[playerid][71] = CreatePlayerTextDraw(playerid, 308.200, 239.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][71], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][71], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][71], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][71], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][71], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][71], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][71], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][71], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][71], true);

    gPTDs[playerid][72] = CreatePlayerTextDraw(playerid, 344.200, 239.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][72], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][72], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][72], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][72], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][72], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][72], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][72], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][72], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][72], true);

    gPTDs[playerid][73] = CreatePlayerTextDraw(playerid, 380.200, 239.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][73], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][73], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][73], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][73], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][73], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][73], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][73], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][73], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][73], true);

    gPTDs[playerid][74] = CreatePlayerTextDraw(playerid, 236.199, 286.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][74], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][74], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][74], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][74], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][74], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][74], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][74], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][74], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][74], true);

    gPTDs[playerid][75] = CreatePlayerTextDraw(playerid, 272.100, 286.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][75], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][75], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][75], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][75], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][75], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][75], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][75], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][75], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][75], true);

    gPTDs[playerid][76] = CreatePlayerTextDraw(playerid, 308.200, 286.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][76], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][76], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][76], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][76], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][76], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][76], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][76], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][76], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][76], true);

    gPTDs[playerid][77] = CreatePlayerTextDraw(playerid, 344.200, 286.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][77], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][77], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][77], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][77], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][77], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][77], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][77], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][77], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][77], true);

    gPTDs[playerid][78] = CreatePlayerTextDraw(playerid, 380.200, 286.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][78], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][78], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][78], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][78], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][78], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][78], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][78], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][78], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][78], true);

    gPTDs[playerid][79] = CreatePlayerTextDraw(playerid, 236.199, 333.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][79], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][79], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][79], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][79], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][79], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][79], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][79], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][79], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][79], true);

    gPTDs[playerid][80] = CreatePlayerTextDraw(playerid, 272.100, 333.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][80], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][80], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][80], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][80], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][80], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][80], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][80], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][80], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][80], true);

    gPTDs[playerid][81] = CreatePlayerTextDraw(playerid, 308.200, 333.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][81], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][81], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][81], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][81], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][81], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][81], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][81], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][81], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][81], true);

    gPTDs[playerid][82] = CreatePlayerTextDraw(playerid, 344.200, 333.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][82], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][82], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][82], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][82], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][82], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][82], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][82], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][82], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][82], true);

    gPTDs[playerid][83] = CreatePlayerTextDraw(playerid, 380.200, 333.600, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][83], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][83], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][83], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][83], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][83], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][83], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][83], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][83], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][83], true);

    gPTDs[playerid][84] = CreatePlayerTextDraw(playerid, 222.000, 163.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][84], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][84], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][84], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][84], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][84], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][84], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][84], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][84], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][84], true);

    gPTDs[playerid][85] = CreatePlayerTextDraw(playerid, 257.899, 163.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][85], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][85], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][85], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][85], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][85], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][85], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][85], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][85], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][85], true);

    gPTDs[playerid][86] = CreatePlayerTextDraw(playerid, 293.600, 163.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][86], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][86], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][86], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][86], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][86], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][86], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][86], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][86], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][86], true);

    gPTDs[playerid][87] = CreatePlayerTextDraw(playerid, 329.700, 163.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][87], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][87], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][87], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][87], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][87], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][87], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][87], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][87], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][87], true);

    gPTDs[playerid][88] = CreatePlayerTextDraw(playerid, 365.700, 163.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][88], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][88], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][88], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][88], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][88], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][88], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][88], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][88], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][88], true);

    gPTDs[playerid][89] = CreatePlayerTextDraw(playerid, 222.000, 210.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][89], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][89], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][89], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][89], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][89], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][89], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][89], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][89], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][89], true);

    gPTDs[playerid][90] = CreatePlayerTextDraw(playerid, 257.899, 210.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][90], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][90], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][90], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][90], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][90], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][90], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][90], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][90], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][90], true);

    gPTDs[playerid][91] = CreatePlayerTextDraw(playerid, 293.600, 210.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][91], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][91], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][91], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][91], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][91], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][91], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][91], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][91], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][91], true);

    gPTDs[playerid][92] = CreatePlayerTextDraw(playerid, 329.700, 210.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][92], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][92], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][92], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][92], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][92], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][92], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][92], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][92], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][92], true);

    gPTDs[playerid][93] = CreatePlayerTextDraw(playerid, 365.700, 210.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][93], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][93], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][93], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][93], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][93], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][93], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][93], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][93], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][93], true);

    gPTDs[playerid][94] = CreatePlayerTextDraw(playerid, 222.000, 257.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][94], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][94], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][94], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][94], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][94], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][94], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][94], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][94], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][94], true);

    gPTDs[playerid][95] = CreatePlayerTextDraw(playerid, 257.899, 257.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][95], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][95], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][95], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][95], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][95], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][95], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][95], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][95], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][95], true);

    gPTDs[playerid][96] = CreatePlayerTextDraw(playerid, 293.600, 257.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][96], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][96], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][96], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][96], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][96], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][96], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][96], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][96], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][96], true);

    gPTDs[playerid][97] = CreatePlayerTextDraw(playerid, 329.700, 257.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][97], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][97], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][97], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][97], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][97], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][97], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][97], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][97], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][97], true);

    gPTDs[playerid][98] = CreatePlayerTextDraw(playerid, 365.700, 257.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][98], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][98], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][98], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][98], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][98], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][98], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][98], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][98], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][98], true);

    gPTDs[playerid][99] = CreatePlayerTextDraw(playerid, 222.000, 304.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][99], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][99], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][99], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][99], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][99], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][99], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][99], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][99], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][99], true);

    gPTDs[playerid][100] = CreatePlayerTextDraw(playerid, 257.899, 304.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][100], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][100], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][100], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][100], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][100], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][100], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][100], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][100], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][100], true);

    gPTDs[playerid][101] = CreatePlayerTextDraw(playerid, 293.600, 304.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][101], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][101], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][101], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][101], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][101], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][101], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][101], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][101], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][101], true);

    gPTDs[playerid][102] = CreatePlayerTextDraw(playerid, 329.700, 304.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][102], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][102], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][102], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][102], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][102], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][102], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][102], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][102], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][102], true);

    gPTDs[playerid][103] = CreatePlayerTextDraw(playerid, 365.700, 304.000, "1x");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][103], 0.108, 0.670);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][103], 0.000, 30.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][103], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][103], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][103], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][103], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][103], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][103], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][103], true);

    gPTDs[playerid][104] = CreatePlayerTextDraw(playerid, -55.399, 138.699, "0/20");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][104], 0.159, 0.839);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][104], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][104], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][104], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][104], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][104], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][104], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][104], true);

    gPTDs[playerid][105] = CreatePlayerTextDraw(playerid, -83.899, 148.298, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][105], 28.200, 3.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][105], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][105], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][105], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][105], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][105], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][105], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][105], true);

    gPTDs[playerid][106] = CreatePlayerTextDraw(playerid, -83.899, 148.298, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][106], 6.800, 3.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][106], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][106], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][106], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][106], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][106], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][106], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][106], true);

    gPTDs[playerid][107] = CreatePlayerTextDraw(playerid, 314.799, 349.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][107], 23.000, 28.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][107], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][107], 421141401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][107], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][107], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][107], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][107], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][107], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][107], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][107], "Inventory_OnClickAdvance", "i", 1);

    gPTDs[playerid][108] = CreatePlayerTextDraw(playerid, 324.200, 358.498, ">");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][108], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][108], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][108], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][108], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][108], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][108], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][108], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][108], true);

    gPTDs[playerid][109] = CreatePlayerTextDraw(playerid, 301.399, 358.498, "1/3");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][109], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][109], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][109], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][109], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][109], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][109], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][109], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][109], true);

    gPTDs[playerid][110] = CreatePlayerTextDraw(playerid, 274.799, 349.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][110], 23.000, 28.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][110], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][110], 421141401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][110], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][110], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][110], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][110], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][110], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][110], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][110], "Inventory_OnClickAdvance", "i", 0);

    gPTDs[playerid][111] = CreatePlayerTextDraw(playerid, 283.399, 358.498, "<");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][111], 0.200, 1.159);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][111], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][111], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][111], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][111], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][111], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][111], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][111], true);

    gPTDs[playerid][112] = CreatePlayerTextDraw(playerid, 406.100, 121.599, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][112], 15.798, -13.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][112], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][112], -16761208);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][112], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][112], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][112], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][112], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][112], true);
	
	gPTDs[playerid][113] = CreatePlayerTextDraw(playerid, 402.898, 91.698, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][113], 22.700, 27.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][113], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][113], -16761089);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][113], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][113], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][113], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][113], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][113], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][113], false);
    //PlayerTextDrawSetClick(playerid, gPTDs[playerid][113], "Inventory_Close", "i", false);
    
    gPTDs[playerid][114] = CreatePlayerTextDraw(playerid, 363.200, 100.699, "Fechar inventario");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][114], 0.140, 0.970);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][114], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][114], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][114], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][114], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][114], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][114], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][114], true);

    gPTDs[playerid][115] = CreatePlayerTextDraw(playerid, 412.200, 100.300, "X");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][115], 0.180, 1.019);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][115], 422.000, 10.000); 
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][115], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][115], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][115], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][115], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][115], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][115], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][115], true);
	PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][115], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][115], "Inventory_Close", "i", false);

    /* ---------------------------------------------------------------- */
    /* ---------------------------------------------------------------- */
    /* ---------------------------------------------------------------- */

    gPTDs[playerid][116] = CreatePlayerTextDraw(playerid, 400.199, 159.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][116], 105.598, 49.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][116], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][116], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][116], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][116], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][116], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][116], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][116], true);

    gPTDs[playerid][117] = CreatePlayerTextDraw(playerid, 400.998, 161.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][117], 104.198, 47.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][117], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][117], 724315545);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][117], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][117], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][117], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][117], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][117], true);

    gPTDs[playerid][118] = CreatePlayerTextDraw(playerid, 405.200, 164.098, "Nome");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][118], 0.140, 0.920);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][118], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][118], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][118], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][118], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][118], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][118], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][118], true);

    gPTDs[playerid][119] = CreatePlayerTextDraw(playerid, 405.200, 172.899, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][119], 0.140, 0.920);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][119], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][119], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][119], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][119], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][119], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][119], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][119], true);

    gPTDs[playerid][120] = CreatePlayerTextDraw(playerid, 405.200, 185.098, "Unidades");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][120], 0.140, 0.920);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][120], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][120], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][120], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][120], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][120], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][120], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][120], true);

    gPTDs[playerid][121] = CreatePlayerTextDraw(playerid, 405.200, 193.899, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][121], 0.140, 0.920);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][121], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][121], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][121], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][121], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][121], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][121], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][121], true);

    gPTDs[playerid][122] = CreatePlayerTextDraw(playerid, 465.399, 193.300, "L");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][122], 0.219, 0.970);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][122], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][122], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][122], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][122], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][122], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][122], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][122], true);

    gPTDs[playerid][123] = CreatePlayerTextDraw(playerid, 498.901, 177.498, "L");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][123], -0.239, -1.039);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][123], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][123], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][123], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][123], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][123], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][123], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][123], true);

    gPTDs[playerid][124] = CreatePlayerTextDraw(playerid, 469.200, 171.699, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][124], 26.499, 25.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][124], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][124], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][124], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][124], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][124], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][124], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][124], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][124], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][124], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][124], 0, 0);

    gPTDs[playerid][125] = CreatePlayerTextDraw(playerid, 400.199, 211.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][125], 105.598, 21.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][125], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][125], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][125], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][125], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][125], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][125], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][125], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][125], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][125], "Inventory_OnClickUse");

    gPTDs[playerid][126] = CreatePlayerTextDraw(playerid, 452.799, 218.199, "Utilizar");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][126], 0.140, 0.920);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][126], 0.000, 102.199);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][126], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][126], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][126], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][126], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][126], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][126], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][126], true);

    gPTDs[playerid][127] = CreatePlayerTextDraw(playerid, 400.199, 235.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][127], 105.598, 21.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][127], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][127], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][127], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][127], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][127], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][127], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][127], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][127], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][127], "Inventory_OnClickSend");

    gPTDs[playerid][128] = CreatePlayerTextDraw(playerid, 452.799, 242.199, "Enviar");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][128], 0.140, 0.920);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][128], 0.000, 102.199);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][128], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][128], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][128], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][128], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][128], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][128], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][128], true);

    gPTDs[playerid][129] = CreatePlayerTextDraw(playerid, 400.199, 259.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][129], 105.598, 21.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][129], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][129], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][129], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][129], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][129], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][129], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][129], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][129], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][129], "Inventory_OnClickDelete");

    gPTDs[playerid][130] = CreatePlayerTextDraw(playerid, 452.799, 266.200, "Deletar");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][130], 0.140, 0.920);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][130], 0.000, 102.199);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][130], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][130], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][130], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][130], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][130], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][130], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][130], true);

    for (new i ; i < sizeof kSlotsSelectableIndices; ++i)
        PlayerTextDrawSetClick(playerid, gPTDs[playerid][kSlotsSelectableIndices[i]], "Inventory_OnClickSlot", "i", i);
}
