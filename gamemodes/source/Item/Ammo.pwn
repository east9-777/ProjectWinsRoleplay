/*---------------------------------------------------------------------------------------------
 *  File: Item/Ammo.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static const kModels[] = {
    19995,
    354,
    19995,
    2061,
    2061
};

static const kNames[][] = {
    "Municao de Pistola",
    "Municao de Espingarda",
    "Municao de Metralhadora",
    "Municao de Fuzil de Assalto",
    "Municao de Rifle Longo"
};

ItemAmmo_Use(playerid, itemID, amount, callerID, callerData) {
    #pragma unused callerID
    #pragma unused callerData

    static const kAmmoWeaponSlot[] = {
        2,
        3,
        4,
        5,
        6
    };

    new WEAPON:weapon;
    new ammo;

    GetPlayerWeaponData(playerid, kAmmoWeaponSlot[itemID], weapon, ammo);

    if (ammo == 0) {
        Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM UMA ARMA QUE POSSA LIDAR COM ESSE TIPO DE MUNICAO");
        return 0;
    }

    SetPlayerAmmo(playerid, weapon, ammo + amount);

    return amount;
}

ItemAmmo_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = kModels[itemID];
    rx = 0.0;
    ry = 0.0;
    rz = 0.0;
    zoom = 1.0;
}

ItemAmmo_GetObjModel(itemID) {
    return kModels[itemID];
}

ItemAmmo_GetName(itemID, name[], maxLength) {
    strcopy(name, kNames[itemID], maxLength);
}
