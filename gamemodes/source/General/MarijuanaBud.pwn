/*---------------------------------------------------------------------------------------------
 *  File: General/MarijuanaBud.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxMarijuanaBuds 128

static enum sMarijuanaBud {
    MarijuanaBud_OwnerDBID,
    MarijuanaBud_Progress,
    Timestamp:MarijuanaBud_CreatedAt,
    MarijuanaBud_Amount,
    MarijuanaBud_Object,
    MarijuanaBud_TextLabel,
}

static gMarijuanaBuds[kMaxMarijuanaBuds][sMarijuanaBud];
static Pool:gMarijuanaBudsPool<kMaxMarijuanaBuds>;

static CollectMarijuana(playerid, marijuanaBudID) {
    if (gPlayers[playerid][sPlayer_CharDBID] != gMarijuanaBuds[marijuanaBudID][MarijuanaBud_OwnerDBID])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO E O DONO DESSE BROTO");

    new progress = gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Progress] / gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Amount];

    if (progress < 51)
        return Notification_Show(playerid, eNotificationKind_Error, "O BROTO DE MACONHA AINDA NAO ATINGIU PELO MENOS 51%%");

    new amount;

    for (new i; i < gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Amount]; ++i) {
        if (progress < 75)
            amount += RandomEx(25, 75);
        else if (progress < 100)
            amount += RandomEx(100, 150);
        else
            amount += RandomEx(175, 225);
    }

    Inventory_AddItem(playerid, Item_Create(eItemClassID_Drug, kItemDrug_Marijuana), amount);
    MarijuanaBud_Destroy(marijuanaBudID);

    return 1;
}

static OnPlayerApproachBud(playerid, vehicleid, marijuanaBudID) {
    static buf[32];

    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    format(buf, sizeof buf, "Coletar maconha ID: %d", marijuanaBudID);
    Interactable_AddToMenu(playerid, true, buf, __addressof(CollectMarijuana), marijuanaBudID);
}

static PlantBudProgress(playerid, percent, amount) {
    if (percent < 100)
        return 1;

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    MarijuanaBud_Create(
        gPlayers[playerid][sPlayer_CharDBID],
        amount,
        x, y, z - 0.8,
        GetPlayerVirtualWorld(playerid),
        GetPlayerInterior(playerid)
    );

    ClearAnimations(playerid);
    Streamer_Update(playerid);

    return Notification_Show(playerid, eNotificationKind_Success, "BROTO DE MACONHA PLANTADO");
}

PUBLIC:MarijuanaBuds_Update() {
    new Timestamp:now = Now();

    new Float:x, Float:y, Float:z;
    new world;
    new interior;

    p1foreach (new marijuanaBudID : gMarijuanaBudsPool) {
        new progress =
            gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Progress] / gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Amount];

        if (progress == 101) {
            if (now >= gMarijuanaBuds[marijuanaBudID][MarijuanaBud_CreatedAt] + Hours:12)
                MarijuanaBud_Destroy(marijuanaBudID);

            continue;
        }

        gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Progress] += 1;

        if (progress == 51) {
            GetDynamicObjectPos(gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Object], x, y, z);

            world = Streamer_GetIntData(STREAMER_TYPE_OBJECT, gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Object], E_STREAMER_WORLD_ID);
            interior = Streamer_GetIntData(STREAMER_TYPE_OBJECT, gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Object], E_STREAMER_INTERIOR_ID);

            DestroyDynamicObject(gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Object]);

            gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Object] = CreateDynamicObject(
                2195,
                x, y, z + 0.4,
                0.0, 0.0, 0.0,
                world,
                interior
            );
        }

        format(
            gHugeBuffer, kHugeBufferLength,
            "Broto de Maconha %dx {909090}ID: %d\n{FFFFFF}%d%%",
            gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Amount],
            marijuanaBudID,
            progress
        );

        UpdateDynamic3DTextLabelText(gMarijuanaBuds[marijuanaBudID][MarijuanaBud_TextLabel], 0x738D76FF, gHugeBuffer);
    }
}

MarijuanaBud_Create(ownerDBID, amount, Float:x, Float:y, Float:z, world = 0, interior = 0) {
    new marijuanaBudID = Pool_Alloc(gMarijuanaBudsPool);

    if (marijuanaBudID == POOL_INVALID_VAL)
        return -1;

    gMarijuanaBuds[marijuanaBudID][MarijuanaBud_OwnerDBID] = ownerDBID;
    gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Progress] = 0;
    gMarijuanaBuds[marijuanaBudID][MarijuanaBud_CreatedAt] = Now();
    gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Amount] = amount;

    gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Object] = CreateDynamicObject(
        2203,
        x, y, z,
        0.0, 0.0, 0.0,
        world,
        interior
    );

    format(gHugeBuffer, kHugeBufferLength, "Broto de Maconha %dx {909090}ID: %d\n{FFFFFF}0%%", amount, marijuanaBudID);

    gMarijuanaBuds[marijuanaBudID][MarijuanaBud_TextLabel] = CreateDynamic3DTextLabel(
        gHugeBuffer,
        0x738D76FF,
        x, y, z + 0.5,
        5.0,
        .worldid = world,
        .interiorid = interior
    );

    Interactable_Register(
        __addressof(OnPlayerApproachBud),
        STREAMER_TYPE_3D_TEXT_LABEL, gMarijuanaBuds[marijuanaBudID][MarijuanaBud_TextLabel],
        marijuanaBudID
    );

    return marijuanaBudID;
}

MarijuanaBud_Destroy(marijuanaBudID) {
    Pool_Dealloc(gMarijuanaBudsPool, marijuanaBudID);

    DestroyDynamicObject(gMarijuanaBuds[marijuanaBudID][MarijuanaBud_Object]);
    DestroyDynamic3DTextLabel(gMarijuanaBuds[marijuanaBudID][MarijuanaBud_TextLabel]);
}

MarijuanaBud_Plant(playerid, amount) {
    ApplyAnimation(playerid, "BOMBER", "BOM_Plant_Loop", 4.1, true, false, false, false, 0);
    GenericProgressBar_Create(playerid, "Plantando maconha...", 5000 * amount, __addressof(PlantBudProgress), amount);
}

hook OnGameModeInit() {
    Pool_Init(gMarijuanaBudsPool);

    #if defined FINAL
        SetPreciseTimer("MarijuanaBuds_Update", 1000 * 60 * 25 / 100, true);
    #else
        SetPreciseTimer("MarijuanaBuds_Update", 1000 * 60 * 3 / 100, true);
    #endif

    return 1;
}
