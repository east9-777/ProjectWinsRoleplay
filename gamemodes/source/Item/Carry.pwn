/*---------------------------------------------------------------------------------------------
 *  File: Item/Carry.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

// TODO: Remove inventory dependency.

static gPItemAccSlot[MAX_PLAYERS];
static gPInventorySlot[MAX_PLAYERS];

hook OnPlayerCharLoaded(playerid) {
    gPItemAccSlot[playerid] = -1;
    gPInventorySlot[playerid] = kInventorySlot_InvalidID;
    gPCarryItem[playerid] = kItem_None;
    gPCarryAmount[playerid] = 0;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPCarryItem[playerid] != kItem_None)
        CarryItem_Remove(playerid);

    return 1;
}

CarryItem_Remove(playerid) {
    Interactable_RemoveFromMenu(playerid, __addressof(CarryItem_Remove));

    gPInventorySlot[playerid] = kInventorySlot_InvalidID;
    gPCarryItem[playerid] = kItem_None;
    gPCarryAmount[playerid] = 0;

    if (gPItemAccSlot[playerid] != -1) {
        PlayerAccesory_ReleaseSlot(playerid, gPItemAccSlot[playerid]);
        gPItemAccSlot[playerid] = -1;
    }

    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
}

CarryItem_Use(playerid, amount) {
    new slotID = gPInventorySlot[playerid];

    if (gPInventoryItems[playerid][slotID] != gPCarryItem[playerid])
        return 0;

    InventorySlot_Give(playerid, slotID, -amount);
    CarryItem_Remove(playerid);

    return 1;
}

CarryItem_Set(playerid, slotID, amount) {
    assert gPCarryItem[playerid] == kItem_None;

    new item = gPInventoryItems[playerid][slotID];
    new objModel = Item_GetObjectModel(item);

    gPInventorySlot[playerid] = slotID;
    gPCarryItem[playerid] = item;
    gPCarryAmount[playerid] = amount;

    format(gHugeBuffer, kHugeBufferLength, "Guardar %s", Item_GetName(item));
    Interactable_AddToMenu(playerid, false, gHugeBuffer, __addressof(CarryItem_Remove), 0);

    gPItemAccSlot[playerid] = PlayerAccesory_GetFreeSlot(playerid);

    if (gPItemAccSlot[playerid] != -1)
        SetPlayerAttachedObject(playerid, gPItemAccSlot[playerid], objModel, 1, 0.02, 0.54, -0.04, -6.3, 7.40, -161.0, 1.2, 1.2, 1.2);

    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_CARRY);
}
