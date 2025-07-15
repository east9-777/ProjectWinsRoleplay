/*---------------------------------------------------------------------------------------------
 *  File: Item/Weapon.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

ItemWeapon_Use(playerid, itemID, amount, callerID, callerData) {
    #pragma unused callerID
    #pragma unused callerData

    if (amount > 1) {
        Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PODE EQUIPAR MAIS DE UMA ARMA");
        return 0;
    }

    new WEAPON_SLOT:weaponSlot = kWeaponsSlot[itemID];
    new WEAPON:curWeapon;
    new curAmmo;

    GetPlayerWeaponData(playerid, weaponSlot, curWeapon, curAmmo);

    if (curAmmo > 0) {
        if (itemID == curWeapon) {
            Notification_Show(playerid, eNotificationKind_Error, "VOCE JA TEM ESSA ARMA EQUIPADA");
            return 0;
        }

        GivePlayerWeapon(playerid, itemID, 0);
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Weapon, curWeapon), 1);
        Notification_Show(playerid, eNotificationKind_Info, "A ARMA ANTERIOR FOI GUARDADA");
    }
    else {
        GivePlayerWeapon(playerid, itemID, 1);
    }

    return 1;
}

ItemWeapon_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = kWeaponsModel[itemID];
    rx = 0.0;
    ry = 0.0;
    rz = 0.0;
    zoom = 1.0;
}

ItemWeapon_GetObjModel(itemID) {
    return kWeaponsModel[itemID];
}

ItemWeapon_GetName(itemID, name[], maxLength) {
    strcopy(name, kWeaponsName[itemID], maxLength);
}

#if !defined FINAL
CMD:dararma(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid;
    new weaponID;
    new ammo;

    if (sscanf(params, "rK<weapon>(-1)d", targetid, weaponID, ammo))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /DARARMA [NOME/ID DO JOGADOR] [ARMA] [MUNICAO]");

    if (weaponID == -1)
        return Notification_Show(playerid, eNotificationKind_Error, "ARMA INVALIDA");

    return TryToAddItemToInventory(playerid, targetid, eItemClassID_Weapon, weaponID, ammo);
}
#endif
