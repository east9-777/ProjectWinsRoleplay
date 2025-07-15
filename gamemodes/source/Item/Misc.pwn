/*---------------------------------------------------------------------------------------------
 *  File: Item/Misc.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static const kModels[] = {
    1654, // Dynamite
    1212, // Money
    1212, // Dirty Money
    370, // JetPack
    2684, // Drug Route Map
    2195, // Marijuana Bud
    2711, // Lockpick
    19515 // Colete
};

static const kNames[][] = {
    "Dinamite",
    "Dinehiro",
    "Dinehiro Sujo",
    "JetPack",
    "Lista",
    "Broto de Maconha",
    "Lockpick",
    "Colete"
};

static gPLastMoneyLaunder[MAX_PLAYERS];

hook OnGameModeInit() {
    CreateDynamicActor(111, 2570.0, -1025.0, 70.0, 184.0);
    CreateDynamic3DTextLabel("NPC\n{FFFFFF}Pressione {909090}Usar{FFFFFF} no Dinheiro Sujo para lava-lo", COLOUR_WINS, 2570.0, -1025.0, 70.75, 25.0);

    return 1;
}

hook OnPlayerLoginDisconnect(playerid) {
    gPLastMoneyLaunder[playerid] = 0;

    return 1;
}

static LaunderMoney(playerid, percent, slotID) {
    if (percent < 100)
        return 1;

    new amount = GetPVarInt(playerid, "LdrMyA");
    DeletePVar(playerid, "LdrMyA");

    if (gPInventoryItems[playerid][slotID] != Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney))
        return 0;

    InventorySlot_Give(playerid, slotID, -amount);
    GivePlayerMoney(playerid, amount * 30 / 100);

    gPLastMoneyLaunder[playerid] = gettime();
    Notification_Show(playerid, eNotificationKind_Success, "DINHEIRO LAVADO. 30%% FICOU COM O RESPONSAVEL");

    return 0;
}

ItemMisc_Use(playerid, itemID, amount, callerID, callerData) {
    switch (itemID) {
        case kItemMisc_Dynamite: {
            CarryItem_Set(playerid, callerData, amount);
            Inventory_Close(playerid, false);
            return 0;
        }

        case kItemMisc_Money: {
            GivePlayerMoney(playerid, amount);
            return amount;
        }

        case kItemMisc_DirtyMoney: {
            if (!IsPlayerInRangeOfPoint(playerid, 3.0, 2570.0, -1025.0, 70.0)) {
                Notification_Show(playerid, eNotificationKind_Error, "VOCE PRECISA LAVAR O DINHEIRO PRIMEIRO.");
                return 0;
            }

            if (gPLastMoneyLaunder[playerid] + 300 > gettime()) {
                Notification_Show(playerid, eNotificationKind_Error, "AGUARDE UM TEMPO PARA PODER LAVAR MAIS DINHEIRO");
                return 0;
            }

            if (amount < 1500) {
                Notification_Show(playerid, eNotificationKind_Error, "O VALOR MINIMO PARA LAVAR E R$ 1.500");
                return 0;
            }

            if (callerID == 1)
                Inventory_Close(playerid, false);

            SetPVarInt(playerid, "LdrMyA", amount);
            GenericProgressBar_Create(playerid, "Lavando dinheiro...", 10000, __addressof(LaunderMoney), callerData);

            return 0;
        }

        case kItemMisc_JetPack: {
            SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USEJETPACK);

            if (callerID == 1)
                Inventory_Close(playerid, false);

            return 0;
        }

        case kItemMisc_Map: {
            Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PODE USAR ESTE ITEM DIRETAMENTE");
            return 0;
        }

        case kItemMisc_MarijuanaBud: {
            if (amount > 5) {
                Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PODE PLANTAR MAIS DE 5 BROTOS DE UMA VEZ");
                return 0;
            }

            MarijuanaBud_Plant(playerid, amount);

            if (callerID == 1)
                Inventory_Close(playerid, false);

            return amount;
        }

        case kItemMisc_Lockpick: {
            Notification_Show(playerid, eNotificationKind_Error, "TODO");
            return 0;
        }

        case kItemMisc_Armour: {
            SetPlayerArmour(playerid, 100.0);
            return 1;
        }
    }

    return 0;
}

ItemMisc_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = kModels[itemID];
    rx = 0.0;
    ry = 0.0;
    rz = 0.0;
    zoom = 1.0;
}

ItemMisc_GetObjModel(itemID) {
    return kModels[itemID];
}

ItemMisc_GetName(itemID, name[], maxLength) {
    strcopy(name, kNames[itemID], maxLength);
}

#if !defined FINAL
CMD:darmisc(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid;
    new miscID;
    new amount;

    if (sscanf(params, "rdd", targetid, miscID, amount))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /DARMISC [NOME/ID DO JOGADOR] [ID] [QUANTIDADE]");

    if (miscID < 0 || miscID >= sizeof kModels)
        return Notification_Show(playerid, eNotificationKind_Error, "ID INVALIDO");

    return TryToAddItemToInventory(playerid, targetid, eItemClassID_Misc, miscID, amount);
}
#endif
