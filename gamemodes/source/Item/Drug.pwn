/*---------------------------------------------------------------------------------------------
 *  File: Item/Drug.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static const kModels[] = {
    1575,
    1579,
    823
};

static const kNames[][] = {
    "Cocaina",
    "LSD",
    "Maconha"
};

static const kDrunkLevel[] = {
    100 * 10, // Cocaina é cerca de 5 a 10 vezes mais potente que a maconha.
    100 * 10 * 300, // LSD é cerca de 300 vezes mais potente que a cocaína.
    100,
};

ItemDrug_Use(playerid, itemID, amount, callerID, callerData) {
    #pragma unused callerID
    #pragma unused callerData

    SetPlayerDrunkLevel(
        playerid,
        GetPlayerDrunkLevel(playerid) + kDrunkLevel[itemID] * amount
    );

    return amount;
}

ItemDrug_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = kModels[itemID];
    rx = 0.0;
    ry = 0.0;
    rz = 0.0;
    zoom = 1.0;
}

ItemDrug_GetObjModel(itemID) {
    return kModels[itemID];
}

ItemDrug_GetName(itemID, name[], maxLength) {
    strcopy(name, kNames[itemID], maxLength);
}

#if !defined FINAL

// guil2k7: `CMD:dardroga` = `pc_cmd_dardroga` entra em conflito com `Y3A_OnCodeInit`.
//          Talvez hash collision?

CMD:dardrug(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid;
    new drugID;
    new amount;

    if (sscanf(params, "rdd", targetid, drugID, amount))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /DARDROGA [NOME/ID DO JOGADOR] [ID] [QUANTIDADE]");

    if (drugID < 0 || drugID >= sizeof kModels)
        return Notification_Show(playerid, eNotificationKind_Error, "ID INVALIDO");

    return TryToAddItemToInventory(playerid, targetid, eItemClassID_Drug, drugID, amount);
}
#endif
