/*---------------------------------------------------------------------------------------------
 *  File: Item/Skin.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

ItemSkin_Use(playerid, itemID, amount, callerID, callerData) {
    #pragma unused amount

    if (callerID != 1) {
        Notification_Show(playerid, eNotificationKind_Error, "A SKIN SO PODE SER ALTERADA SE VIER DO INVENTARIO");
        return 0;
    }

    new currentSkinID = gPlayers[playerid][sPlayer_Skin];

    if (gPInventoryItemsAmount[playerid][callerData] > 1) {
        if (Inventory_AddItem(playerid, Item_Create(eItemClassID_Skin, currentSkinID), 1) == kInventorySlot_InvalidID) {
            Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PODE TROCAR DE ROUPA SE NAO TIVER ESPACO PARA GUARDAR AS ROUPAS ATUAIS");
            return 0;
        }

        SetPlayerSkin(playerid, itemID);

        return 1;
    }

    SetPlayerSkin(playerid, itemID);
    InventorySlot_Set(playerid, callerData, Item_Create(eItemClassID_Skin, currentSkinID), 1);

    return 0;
}

ItemSkin_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = itemID;
    rx = 0.0;
    ry = 0.0;
    rz = 0.0;
    zoom = 1.0;
}

ItemSkin_GetObjModel(itemID) {
    #pragma unused itemID

    return 1275;
}

ItemSkin_GetName(itemID, name[], maxLength) {
    format(name, maxLength, "Skin ID: %d", itemID);
}

#if !defined FINAL
CMD:darskin(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid;
    new skinID;

    if (sscanf(params, "rd", targetid, skinID))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /DARSKIN [NOME/ID DO JOGADOR] [SKIN]");

    if (skinID < 0 || skinID > 311)
        return Notification_Show(playerid, eNotificationKind_Error, "ID DE SKIN INVALIDO");

    return TryToAddItemToInventory(playerid, targetid, eItemClassID_Skin, skinID, 1);
}
#endif
