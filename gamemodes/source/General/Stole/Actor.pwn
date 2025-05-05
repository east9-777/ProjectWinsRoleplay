/*---------------------------------------------------------------------------------------------
 *  File: General/Stole/Actor.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static enum sActorAssault {
    sActorAssault_ActorID,
    sActorAssault_TextLabel,
    sActorAssault_Money,
    sActorAssault_ExtraRandomMoneyMax,
    sActorAssault_Active,
    sActorAssault_Percent,
}

static gInstances[16][sActorAssault];
static gInstancesCount;
static gPClosestInstance[MAX_PLAYERS];
static gPLastInteractionTime[MAX_PLAYERS];

ActorAssault_Create(model, money, maxExtraRandomMoney, Float:x, Float:y, Float:z, Float:rz) {
    new index = gInstancesCount++;

    gInstances[index][sActorAssault_ActorID] = CreateDynamicActor(model, x, y, z, rz);
    gInstances[index][sActorAssault_TextLabel] = CreateDynamic3DTextLabel(
        "NPC\n{909090}Aponte uma {FFFFFF}ARMA{909090} para iniciar o roubo",
        COLOUR_WINS, x, y, z + 1.0, 10.0
    );

    gInstances[index][sActorAssault_Money] = money;
    gInstances[index][sActorAssault_ExtraRandomMoneyMax] = maxExtraRandomMoney;
    gInstances[index][sActorAssault_Active] = true;
    gInstances[index][sActorAssault_Percent] = 0;

    Streamer_SetIntData(
        STREAMER_TYPE_ACTOR,
        gInstances[index][sActorAssault_ActorID],
        E_STREAMER_CUSTOM(0),
        2110025980
    );

    Streamer_SetIntData(
        STREAMER_TYPE_ACTOR,
        gInstances[index][sActorAssault_ActorID],
        E_STREAMER_CUSTOM(1),
        index
    );

    return index;
}

PUBLIC:ActorAssault_SetActive(instanceID) {
    ClearDynamicActorAnimations(gInstances[instanceID][sActorAssault_ActorID]);

    gInstances[instanceID][sActorAssault_Active] = true;
    gInstances[instanceID][sActorAssault_Percent] = 0;
}

static ActorAssault_Progress(playerid, percent, instanceID) {
    if (GetPlayerTargetDynamicActor(playerid) != gInstances[instanceID][sActorAssault_ActorID]) {
        gInstances[instanceID][sActorAssault_Percent] = 0;
        gPIsStealing[playerid] = false;

        ClearDynamicActorAnimations(gInstances[instanceID][sActorAssault_ActorID]);
        Stole_RemoveMoneyBag(playerid);

        Notification_Show(playerid, eNotificationKind_Info, "ROUBO CANCELADO");

        return 0;
    }

    if (percent < 100) {
        if (gInstances[instanceID][sActorAssault_Percent] < 30 && percent >= 30)
            ApplyDynamicActorAnimation(gInstances[instanceID][sActorAssault_ActorID], "SHOP", "SHP_Rob_GiveCash", 4.1, true, false, false, true, 0);
    
        gInstances[instanceID][sActorAssault_Percent] = percent;

        return 1;
    }

    Notification_Show(playerid, eNotificationKind_Success, "ROUBO CONCLDBIDO");

    new money = gInstances[instanceID][sActorAssault_Money] + random(gInstances[instanceID][sActorAssault_ExtraRandomMoneyMax]);

    if (Inventory_AddItem(playerid, Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney), money) == kInventorySlot_InvalidID) {
        GivePlayerMoney(playerid, money);
        Notification_Show(playerid, eNotificationKind_Error, "NAO FOI POSSIVEL ADICIONAR O DINHEIRO NO INVENTARIO");
    }

    // ClearDynamicActorAnimations(gInstances[instanceID][sActorAssault_ActorID]);
    ApplyDynamicActorAnimation(gInstances[instanceID][sActorAssault_ActorID], "PED", "DUCK_cower", 4.1, false, false, false, true, 0);

    Stole_BlockPlayer(playerid, 600_000);

    gInstances[instanceID][sActorAssault_Active] = false;
    SetPreciseTimer("ActorAssault_SetActive", 1800000, false, "i", instanceID);

    return 0;
}

hook OnGameModeInit() {
    ActorAssault_Create(23, 5_000, 5_872, 1741.686889, -1744.48, 13.165811, 90.0);
    ActorAssault_Create(7, 5_000, 9_594, 2069.577148, -1876.890136, 13.560637, 0.0);
    ActorAssault_Create(13, 5_000, 10_658, 1949.588012, -1988.979736, 13.818545, 360.0);
    ActorAssault_Create(60, 5_000, 13_163, 615.376098, -1515.273559, 15.292947, 0.0);
    ActorAssault_Create(123, 5_000, 14_013, 338.581939, -1820.76, 3.897192, 90.0);
    ActorAssault_Create(195, 5_000, 12_040, 219.486892, -1436.230834, 13.562601, 315.0);
    ActorAssault_Create(206, 5_000, 10_484, 1317.598022, -1128.777099, 23.846702, 270.0);

    return 1;
}

hook OnPlayerConnect(playerid) {
    gPClosestInstance[playerid] = -1;
    gPLastInteractionTime[playerid] = 0;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    gPClosestInstance[playerid] = -1;

    return 1;
}

hook OnPlayerUpdate(playerid) {
    if (gPClosestInstance[playerid] == -1 || gPIsStealing[playerid])
        return 1;

    new instanceID = gPClosestInstance[playerid];

    if (GetPlayerTargetDynamicActor(playerid) == gInstances[instanceID][sActorAssault_ActorID]) {
        if (!(18 < GetPlayerWeapon(playerid) < 39))
            return 1;

        new Float:x, Float:y, Float:z;
        GetDynamicActorPos(gInstances[instanceID][sActorAssault_ActorID], x, y, z);

        if (GetPlayerDistanceFromPoint(playerid, x, y, z) > 3.0)
            return 1;

        new now = GetTickCount();

        if (2500 > now - gPLastInteractionTime[playerid])
            return 1;

        gPLastInteractionTime[playerid] = GetTickCount();

        if (gPUnblockStealingTimer[playerid])
            return Notification_Show(playerid, eNotificationKind_Info, "VOCE ROUBOU RECENTEMENTE, AGUARDE UM TEMPO PARA ROUBAR NOVAMENTE");

        if (!gInstances[instanceID][sActorAssault_Active])
            return Notification_Show(playerid, eNotificationKind_Info, "ESTE LOCAL FOI ROUBADO RECENTEMENTE, TENTE MAIS TARDE");

        if (gInstances[instanceID][sActorAssault_Percent] != 0)
            return Notification_Show(playerid, eNotificationKind_Info, "UMA PESSOA JA ESTA ROUBANDO...");

        ApplyDynamicActorAnimation(gInstances[instanceID][sActorAssault_ActorID], "SHOP", "SHP_Rob_React", 4.1, false, false, false, true, 0);

        gPIsStealing[playerid] = true;

        Stole_AddMoneyBag(playerid, 600_000 + 10_000);

        GenericProgressBar_Create(playerid, "Roubando...", 10000, __addressof(ActorAssault_Progress), instanceID);
        Notification_Show(playerid, eNotificationKind_Info, "ROUBANDO...");
    }

    return 1;
}

hook OnDynamicActorStreamIn(actorid, playerid) {
    if (Streamer_GetIntData(STREAMER_TYPE_ACTOR, actorid, E_STREAMER_CUSTOM(0)) != 2110025980)
        return 1;

    gPClosestInstance[playerid] = Streamer_GetIntData(STREAMER_TYPE_ACTOR, actorid, E_STREAMER_CUSTOM(1));

    return 1;
}

hook OnDynamicActorStreamOut(actorid, playerid) {
    if (gPClosestInstance[playerid] == -1)
        return 1;

    if (actorid == gInstances[gPClosestInstance[playerid]][sActorAssault_ActorID])
        gPClosestInstance[playerid] = -1;

    return 1;
}
