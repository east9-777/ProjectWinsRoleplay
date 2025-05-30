/*---------------------------------------------------------------------------------------------
 *  File: Player/Weapon.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gPDamageLabel[MAX_PLAYERS];
static gPDamageID[MAX_PLAYERS];
static Float:gPDamageAcc[MAX_PLAYERS];
static Timestamp:gPDamageTs[MAX_PLAYERS];
static bool:gPHasAssaultRifleOnBack[MAX_PLAYERS];

PUBLIC:PlayerWeapon_Process() {
    new Timestamp:now = Now();

    foreach (new playerid : Player) {
        if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
            continue;

        // Damge Label.
        if (gPDamageID[playerid] != INVALID_PLAYER_ID) {
            if (now - gPDamageTs[playerid] >= Timestamp:2) {
                gPDamageID[playerid] = INVALID_PLAYER_ID;
                gPDamageAcc[playerid] = 0.0;

                UpdateDynamic3DTextLabelText(gPDamageLabel[playerid], COLOUR_WHITE, "");
            }
        }
    }
}

hook OnGameModeInit(playerid) {
    SetPreciseTimer("PlayerWeapon_Process", 2500, true);

    return 1;
}

hook OnPlayerLogin(playerid) {
    gPDamageLabel[playerid] = INVALID_STREAMER_ID;

    return 1;
}

hook OnPlayerLoginDisconnect(playerid) {
    if (gPDamageLabel[playerid] != INVALID_STREAMER_ID)
        DestroyDynamic3DTextLabel(gPDamageLabel[playerid]);

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    gPDamageID[playerid] = INVALID_PLAYER_ID;
    // gPDamageAcc[playerid] = 0.0;
    // gPHasAssaultRifleOnBack[playerid] = false;

    if (gPDamageLabel[playerid] == INVALID_STREAMER_ID) {
        gPDamageLabel[playerid] = CreateDynamic3DTextLabel(
            "", COLOUR_WHITE, 0.0, 0.0, -0.5, 100.0, .playerid = playerid, .testlos = true);
    }

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPHasAssaultRifleOnBack[playerid]) {
        RemovePlayerAttachedObject(playerid, 8);
        gPHasAssaultRifleOnBack[playerid] = false;
    }

    if (gPDamageID[playerid] != INVALID_PLAYER_ID)
        UpdateDynamic3DTextLabelText(gPDamageLabel[playerid], COLOUR_WHITE, "");

    return 1;
}

hook OnPlayerUpdate(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    new weaponID = GetPlayerWeapon(playerid);

    if (kWeaponsSlot[weaponID] != WEAPON_SLOT_ASSAULT_RIFLE) {
        if (!gPHasAssaultRifleOnBack[playerid]) {
            new WEAPON:assaultRifleWeapon;
            new assaultRifleAmmo;

            GetPlayerWeaponData(playerid, WEAPON_SLOT_ASSAULT_RIFLE, assaultRifleWeapon, assaultRifleAmmo);

            if (assaultRifleAmmo > 0) {
                SetPlayerAttachedObject(playerid, 8, kWeaponsModel[assaultRifleWeapon], 1, 0.2, -0.125, -0.1, 0.0, 25.0, -180.00, 1.0, 1.0, 1.0);
                gPHasAssaultRifleOnBack[playerid] = true;
            }
        }
    }
    else if (gPHasAssaultRifleOnBack[playerid]) {
        RemovePlayerAttachedObject(playerid, 8);
        gPHasAssaultRifleOnBack[playerid] = false;
    }

    return 1;
}

hook OnPlayerGiveDamage(playerid, damagedid, Float:amount, WEAPON:weapon, bodyPart) {
    if (bodyPart == 9) {
        amount = 50.0;

        new Float:health;
        GetPlayerHealth(damagedid, health);

        if (health < 51.0)
            SetPlayerHealth(damagedid, 0.0);
        else
            SetPlayerHealth(damagedid, health - 50.0);
    }

    if (gPDamageID[playerid] != damagedid) {
        gPDamageID[playerid] = damagedid;
        gPDamageAcc[playerid] = amount;
        gPDamageTs[playerid] = Now();

        Streamer_SetIntData(STREAMER_TYPE_3D_TEXT_LABEL, gPDamageLabel[playerid], E_STREAMER_ATTACHED_PLAYER, damagedid);   

        format(gHugeBuffer, kHugeBufferLength, "+%.0f", amount);
        UpdateDynamic3DTextLabelText(gPDamageLabel[playerid], 0x55BA48FF, gHugeBuffer);

        Streamer_Update(playerid);
    }
    else {
        gPDamageAcc[playerid] += amount;
        gPDamageTs[playerid] = Now();

        format(gHugeBuffer, kHugeBufferLength, "+%.0f", gPDamageAcc[playerid]);

        if (gPDamageAcc[playerid] < 33.0)
            UpdateDynamic3DTextLabelText(gPDamageLabel[playerid], 0x55BA48FF, gHugeBuffer);
        else if (gPDamageAcc[playerid] < 66.0)
            UpdateDynamic3DTextLabelText(gPDamageLabel[playerid], 0xFBAA39FF, gHugeBuffer);
        else
            UpdateDynamic3DTextLabelText(gPDamageLabel[playerid], 0xD33737FF, gHugeBuffer);
    }

    return 1;
}

CMD:guardararma(playerid) {
    new weaponID = GetPlayerWeapon(playerid);

    if (weaponID == 0)
        return 1;

    // Safety check.
    if (weaponID < 0 || weaponID >= sizeof kWeaponsSlot)
        return 1;

    new ammo = GetPlayerAmmo(playerid);
    new ammoID = -1;

    switch (kWeaponsSlot[weaponID]) {
        case WEAPON_SLOT_PISTOL:
            ammoID = kItemAmmo_Pistol;

        case WEAPON_SLOT_SHOTGUN:
            ammoID = kItemAmmo_Shotgun;

        case WEAPON_SLOT_MACHINE_GUN:
            ammoID = kItemAmmo_MachineGun;

        case WEAPON_SLOT_ASSAULT_RIFLE:
            ammoID = kItemAmmo_AssaultRifle;

        case WEAPON_SLOT_LONG_RIFLE:
            ammoID = kItemAmmo_AssaultRifle;
    }

    Inventory_AddItem(playerid, Item_Create(eItemClassID_Weapon, weaponID), 1);

    if (ammoID != -1 && ammo > 1)
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Ammo, ammoID), ammo - 1);

    RemovePlayerWeapon(playerid, weaponID);

    return 1;
}
