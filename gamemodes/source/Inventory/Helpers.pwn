/*---------------------------------------------------------------------------------------------
 *  File: Inventory/Helpers.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

stock TryToAddItemToInventory(playerid, targetid, eItemClassID:itemClassID, itemID, amount) {
    if (!IsPlayerConnected(targetid))
        return Notification_Show(playerid, eNotificationKind_Error, "JOGADOR NAO CONECTADO");

    if (Inventory_AddItem(targetid, Item_Create(itemClassID, itemID), amount) == kInventorySlot_InvalidID)
        return Notification_Show(playerid, eNotificationKind_Error, "O INVENTARIO DO JOGADOR ESTA CHEIO");

    return Notification_Show(playerid, eNotificationKind_Success, "ITEM ADICIONADO AO INVENTARIO DO JOGADOR");
}
