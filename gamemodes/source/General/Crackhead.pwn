/*---------------------------------------------------------------------------------------------
 *  File: General/Crackhead.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxCrackheads 16

static enum sCrackhead {
    sCrackhead_Counter,
    sCrackhead_Actor,
    sCrackhead_TextLabel,
}

static gCrackheads[kMaxCrackheads][sCrackhead];
static Pool:gCrackheadsPool<kMaxCrackheads>;

hook OnGameModeInit() {
    Pool_Init(gCrackheadsPool);

    Crackhead_Create(18, 2479.95, -1692.63, 13.52, 270.68);
    Crackhead_Create(12, 2483.20, -1702.07, 13.52, 98.64);
    Crackhead_Create(22, 2478.74, -1705.89, 13.53, 260.57);
    Crackhead_Create(7, 2483.03, -1715.09, 13.54, 89.95);

    return 1;
}

static SellDrugsProgress(playerid, percent, crackheadID) {
    if (percent < 100)
        return 1;

    ClearAnimations(playerid);
    // ClearDynamicActorAnimations(gCrackheads[crackheadID][sCrackhead_Actor]);

    if (random(10) < 3)
        return Notification_Show(playerid, eNotificationKind_Info, "O CRACUDO RECUSOU COMPRAR SUAS DROGAS");

    new cocaine = random(5);
    new lsd = random(5);
    new marijuana = random(5);

    new cocaineSlotID = kInventorySlot_InvalidID;
    new lsdSlotID = kInventorySlot_InvalidID;
    new marijuanaSlotID = kInventorySlot_InvalidID;

    if (cocaine != 0)
        cocaineSlotID = Inventory_FindItemSlot(playerid, Item_Create(eItemClassID_Drug, kItemDrug_Cocaine));

    if (lsd != 0)
        lsdSlotID = Inventory_FindItemSlot(playerid, Item_Create(eItemClassID_Drug, kItemDrug_LSD));

    if (marijuana != 0)
        marijuanaSlotID = Inventory_FindItemSlot(playerid, Item_Create(eItemClassID_Drug, kItemDrug_Marijuana));

    if (cocaineSlotID != kInventorySlot_InvalidID) {
        if (gPInventoryItemsAmount[playerid][cocaineSlotID] < cocaine)
            cocaine = gPInventoryItemsAmount[playerid][cocaineSlotID];

        InventorySlot_Give(playerid, cocaineSlotID, -cocaine);

        Inventory_AddItem(
            playerid,
            Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney),
            cocaine * (225 + RandomEx(50, 100))
        );
    }

    if (lsdSlotID != kInventorySlot_InvalidID) {
        if (gPInventoryItemsAmount[playerid][lsdSlotID] < lsd)
            lsd = gPInventoryItemsAmount[playerid][lsdSlotID];

        InventorySlot_Give(playerid, lsdSlotID, -lsd);

        Inventory_AddItem(
            playerid,
            Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney),
            lsd * (550 + RandomEx(75, 150))
        );
    }

    if (marijuanaSlotID != kInventorySlot_InvalidID) {
        if (gPInventoryItemsAmount[playerid][marijuanaSlotID] < marijuana)
            marijuana = gPInventoryItemsAmount[playerid][marijuanaSlotID];

        InventorySlot_Give(playerid, marijuanaSlotID, -marijuana);

        Inventory_AddItem(
            playerid,
            Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney),
            marijuana * (150 + RandomEx(50, 200))
        );
    }

    if (gCrackheads[crackheadID][sCrackhead_Counter] == 3)
        ApplyDynamicActorAnimation(gCrackheads[crackheadID][sCrackhead_Actor], "CRACK", "crckdeth1", 4.1, false, false, false, true, 0);
    else
        ApplyDynamicActorAnimation(gCrackheads[crackheadID][sCrackhead_Actor], "CRACK", "crckidle1", 4.1, true, false, false, false, 0);

    return 0;
}

static OnPlayerTrySellDrugs(playerid, crackheadID) {
    if (gCrackheads[crackheadID][sCrackhead_Counter] == 3)
        return Notification_Show(playerid, eNotificationKind_Error, "AGUARDE UM POUCO PARA VENDER NOVAMENTE AO CRACUDO");

    if (!Inventory_HasItemClass(playerid, eItemClassID_Drug))
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DROGAS PARA VENDER");

    gCrackheads[crackheadID][sCrackhead_Counter] += 1;

    if (gCrackheads[crackheadID][sCrackhead_Counter] == 3)
        SetPreciseTimer("Crackhead_Restore", 1000 * 60 * 10, false, "i", crackheadID);

    ApplyAnimation(playerid, "DEALER", "DEALER_DEAL", 4.1, true, false, false, false, 0);
    ApplyDynamicActorAnimation(gCrackheads[crackheadID][sCrackhead_Actor], "GANGS", "DRUGS_BUY", 4.1, true, false, false, false, 0);

    GenericProgressBar_Create(playerid, "O cracudo esta escolhendo...", 5000, __addressof(SellDrugsProgress), crackheadID);

    return 1;
}

static OnPlayerApproachCrackhead(playerid, vehicleid, crackheadID) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    Interactable_AddToMenu(playerid, true, "Vender drogas", __addressof(OnPlayerTrySellDrugs), crackheadID);
}

Crackhead_Create(modelID, Float:x, Float:y, Float:z, Float:rz) {
    new crackheadID = Pool_Alloc(gCrackheadsPool);

    if (crackheadID == POOL_INVALID_VAL)
        return -1;

    gCrackheads[crackheadID][sCrackhead_Counter] = 0;
    gCrackheads[crackheadID][sCrackhead_Actor] = CreateDynamicActor(modelID, x, y, z, rz);
    gCrackheads[crackheadID][sCrackhead_TextLabel] = CreateDynamic3DTextLabel(
        "Cracudo\n{FFFFFF}Pressione {909090}[Y]{FFFFFF} para vender",
        COLOUR_WINS,
        x, y, z,
        15.0,
        .worldid = 0
    );

    Interactable_Register(
        __addressof(OnPlayerApproachCrackhead),
        STREAMER_TYPE_3D_TEXT_LABEL, gCrackheads[crackheadID][sCrackhead_TextLabel],
        crackheadID
    );

    ApplyDynamicActorAnimation(gCrackheads[crackheadID][sCrackhead_Actor], "CRACK", "crckidle1", 4.1, true, false, false, false, 0);

    return crackheadID;
}

stock Crackhead_Destroy(crackheadID) {
    Pool_Dealloc(gCrackheadsPool, crackheadID);

    DestroyDynamicActor(gCrackheads[crackheadID][sCrackhead_Actor]);
    DestroyDynamic3DTextLabel(gCrackheads[crackheadID][sCrackhead_TextLabel]);
}

PUBLIC:Crackhead_Restore(crackheadID) {
    // ClearDynamicActorAnimations(gCrackheads[crackheadID][sCrackhead_Actor]);

    gCrackheads[crackheadID][sCrackhead_Counter] = 0;
    ApplyDynamicActorAnimation(gCrackheads[crackheadID][sCrackhead_Actor], "CRACK", "crckidle1", 4.1, true, false, false, false, 0);
}

#if !defined FINAL
CMD:cracudo(playerid, params[]) {
    new Float:x, Float:y, Float:z;
    new Float:rz;
    new modelID;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, rz);

    if (sscanf(params, "i", modelID))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /cracudo [Skin ID]");

    Crackhead_Create(modelID, x, y, z, rz);
    printf("Crackhead_Create(%d, %.2f, %.2f, %.2f, %.2f);", modelID, x, y, z, rz);

    return 1;
}

CMD:delcracudo(playerid, params[]) {
    new crackheadID;

    if (sscanf(params, "i", crackheadID))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /delcracudo [Cracudo ID]");

    Crackhead_Destroy(crackheadID);
    printf("Crackhead_Destroy(%d);", crackheadID);

    return 1;
}
#endif
