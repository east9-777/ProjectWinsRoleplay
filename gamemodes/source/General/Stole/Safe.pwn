/*---------------------------------------------------------------------------------------------
 *  File: General/Stole/Safe.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static enum sSafeMoney {
    sSafeMoney_Model,
    sSafeMoney_BrokenModel,
    sSafeMoney_Money,
    sSafeMoney_ExtraRandomMoneyMax,
    sSafeMoney_TextLabel,
    sSafeMoney_Object,
    sSafeMoney_MoneyRem,
    sSafeMoney_RepairTimer,
}

static gSafes[16][sSafeMoney];
static gSafesCount;

#if !defined FINAL
static gPEditingsafeID[MAX_PLAYERS];
#endif

PUBLIC:SafeMoney_Repair(safeID) {
    UpdateDynamic3DTextLabelText(
        gSafes[safeID][sSafeMoney_TextLabel],
        COLOUR_WHITE,
        "Pressione {909090}[Y]{FFFFFF} com a dinamite na mão para explodir o cofre"
    );

    new Float:x, Float:y, Float:z;
    new Float:rx, Float:ry, Float:rz;

    GetDynamicObjectPos(gSafes[safeID][sSafeMoney_Object], x, y, z);
    GetDynamicObjectRot(gSafes[safeID][sSafeMoney_Object], rx, ry, rz);

    DestroyDynamicObject(gSafes[safeID][sSafeMoney_Object]);
    gSafes[safeID][sSafeMoney_Object] = CreateDynamicObject(gSafes[safeID][sSafeMoney_Model], x, y, z, rx, ry, rz, .worldid = 0);

    gSafes[safeID][sSafeMoney_MoneyRem] = gSafes[safeID][sSafeMoney_Money] + random(gSafes[safeID][sSafeMoney_ExtraRandomMoneyMax]);
    gSafes[safeID][sSafeMoney_RepairTimer] = 0;
}

static SafeMoney_ExploteDynamite(playerid, percent, safeID) {
    #pragma unused playerid

    if (percent < 100)
        return 1;

    new Float:x, Float:y, Float:z;
    new Float:rx, Float:ry, Float:rz;

    GetDynamicObjectPos(gSafes[safeID][sSafeMoney_Object], x, y, z);
    GetDynamicObjectRot(gSafes[safeID][sSafeMoney_Object], rx, ry, rz);

    DestroyDynamicObject(gSafes[safeID][sSafeMoney_Object]);
    gSafes[safeID][sSafeMoney_Object] = CreateDynamicObject(gSafes[safeID][sSafeMoney_BrokenModel], x, y, z, rx, ry, rz, .worldid = 0);

    CreateExplosion(x, y, z, 11, 5.0);

    format(gHugeBuffer, kHugeBufferLength, "Pressione {909090}[Y]{FFFFFF} para roubar o dinheiro\n{00FF00}R$ %s", FormatNumberWithDots(gSafes[safeID][sSafeMoney_MoneyRem]));
    UpdateDynamic3DTextLabelText(gSafes[safeID][sSafeMoney_TextLabel], COLOUR_WHITE, gHugeBuffer);

    gSafes[safeID][sSafeMoney_RepairTimer] = SetPreciseTimer("SafeMoney_Repair", 3600000, false, "i", safeID);

    Stole_AddMoneyBag(playerid, 600_000);
    Stole_BlockPlayer(playerid, 600_000);

    return 0;
}

PUBLIC:SafeMoney_PlantDynamite(playerid, safeID) {
    new Float:x, Float:y, Float:z;
    Streamer_GetItemPos(STREAMER_TYPE_3D_TEXT_LABEL, gSafes[safeID][sSafeMoney_TextLabel], x, y, z);

    Notification_ShowInRange(x, y, z, 5.0, eNotificationKind_Info, "FOI COLOCADA DINAMITE NAS PROXIMIDADES, PROCURE UM LUGAR PARA SE ABRIGAR");
    GenericProgressBar_Create(playerid, "Explodindo cofre...", 10000, __addressof(SafeMoney_ExploteDynamite), safeID);
}

PUBLIC:SafeMoney_Get(playerid, safeID, money) {
    format(gHugeBuffer, kHugeBufferLength, "Pressione {909090}[Y]{FFFFFF} para roubar o dinheiro\n{00FF00}R$ %s", FormatNumberWithDots(gSafes[safeID][sSafeMoney_MoneyRem]));
    UpdateDynamic3DTextLabelText(gSafes[safeID][sSafeMoney_TextLabel], COLOUR_WHITE, gHugeBuffer);

    if (Inventory_AddItem(playerid, Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney), money) == kInventorySlot_InvalidID) {
        GivePlayerMoney(playerid, money);
        Notification_Show(playerid, eNotificationKind_Error, "NAO FOI POSSIVEL ADICIONAR O DINHEIRO NO INVENTARIO");
    }

    gPIsStealing[playerid] = false;
}

static InteractWithTheBox(playerid, safeID) {
    if (gSafes[safeID][sSafeMoney_RepairTimer]) {
        if (gSafes[safeID][sSafeMoney_MoneyRem] == 0)
            return 1;

        new money = RandomEx(gSafes[safeID][sSafeMoney_Money] / 8, gSafes[safeID][sSafeMoney_Money] / 4);

        if (money > gSafes[safeID][sSafeMoney_MoneyRem])
            money = gSafes[safeID][sSafeMoney_MoneyRem];

        gSafes[safeID][sSafeMoney_MoneyRem] -= money;

        ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.1, false, false, false, false, 0);
        SetPreciseTimer("SafeMoney_Get", 2500, false, "iii", playerid, safeID, money);

        gPIsStealing[playerid] = true;
    }
    else {
        if (gPUnblockStealingTimer[playerid])
            return Notification_Show(playerid, eNotificationKind_Info, "VOCE ROUBOU RECENTEMENTE, AGUARDE UM TEMPO PARA ROUBAR NOVAMENTE");

        CarryItem_Use(playerid, 1);

        ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.1, false, false, false, false, 0);
        SetPreciseTimer("SafeMoney_PlantDynamite", 2500, false, "ii", playerid, safeID);
    }

    return 1;
}

#if !defined FINAL
static EditBox(playerid, safeID) {
    if (gSafes[safeID][sSafeMoney_RepairTimer]) {
        DeletePreciseTimer(gSafes[safeID][sSafeMoney_RepairTimer]);
        SafeMoney_Repair(safeID);
    }

    EditDynamicObject(playerid, gSafes[safeID][sSafeMoney_Object]);
    gPEditingsafeID[playerid] = safeID;

    return 1;
}
#endif

static CorpRepairSafeProgress(playerid, percent, safeID) {
    if (percent < 100)
        return 1;

    ClearAnimations(playerid);
    SafeMoney_Repair(safeID);
    GivePlayerMoney(playerid, RandomEx(gSafes[safeID][sSafeMoney_Money] / 10, gSafes[safeID][sSafeMoney_Money] / 6));
    Notification_Show(playerid, eNotificationKind_Success, "COFRE REPARADO");

    return 0;
}

static CorpRepairSafe(playerid, safeID) {
    ApplyAnimation(playerid, "BOMBER", "BOM_Plant_2Idle", 4.1, true, false, false, false, 0);   
    GenericProgressBar_Create(playerid, "Reparando cofre...", 25_000, __addressof(CorpRepairSafeProgress), safeID);
    Notification_Show(playerid, eNotificationKind_Info, "REPARANDO COFRE...");
}

static OnPlayerApproachIntbl(playerid, vehicleid, safeID) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    if (orgID == kOrganisation_InvalidID || OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind])) {
        if (gPCarryItem[playerid] == kItem_None) {
            if (gSafes[safeID][sSafeMoney_RepairTimer] && !gPIsStealing[playerid])
                Interactable_AddToMenu(playerid, true, "Roubar dinheiro", __addressof(InteractWithTheBox), safeID);
        }
        else if (gPCarryItem[playerid] == Item_Create(eItemClassID_Misc, kItemMisc_Dynamite)) {
            Interactable_AddToMenu(playerid, true, "Usar dinamite", __addressof(InteractWithTheBox), safeID);
        }
    }
    else if (gSafes[safeID][sSafeMoney_RepairTimer]) {
        if (Organisation_IsLevelAllowedToDo(orgID, gPlayers[playerid][sPlayer_OrgLevel], kOrganisationLevelFlag_RepairSafe)) {
            Interactable_AddToMenu(playerid, true, "Reparar cofre", __addressof(CorpRepairSafe), safeID);
        }
    }

    #if !defined FINAL
    if (gPlayers[playerid][sPlayer_AdminLevel] == kAdminLevel_CEO && gPlayers[playerid][sPlayer_IsInAdminMode])
        Interactable_AddToMenu(playerid, true, "Editar cofre", __addressof(EditBox), safeID);
    #endif
}

SafeMoney_Create(model, brokenModel, money, maxExtraRandomMoney, Float:x, Float:y, Float:z, Float:rz) {
    new index = gSafesCount++;

    gSafes[index][sSafeMoney_Model] = model;
    gSafes[index][sSafeMoney_BrokenModel] = brokenModel;
    gSafes[index][sSafeMoney_Money] = money;
    gSafes[index][sSafeMoney_ExtraRandomMoneyMax] = maxExtraRandomMoney;

    gSafes[index][sSafeMoney_TextLabel] = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} com a dinamite na mão para explodir o cofre",
        COLOUR_WHITE, x, y, z, 10.0, .worldid = 0
    );

    gSafes[index][sSafeMoney_Object] = CreateDynamicObject(model, x, y, z, 0.0, 0.0, rz, .worldid = 0);
    gSafes[index][sSafeMoney_MoneyRem] = money + random(maxExtraRandomMoney);
    gSafes[index][sSafeMoney_RepairTimer] = 0;

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gSafes[index][sSafeMoney_TextLabel], index);

    return index;
}

hook OnGameModeInit() {
    // 24/7.
    SafeMoney_Create(19324, 2943, 10_000, 5_872, 1732.186889, -1742.879272, 13.165811, 0.0);
    SafeMoney_Create(19324, 2943, 10_000, 9_594, 2071.212646, -1867.443481, 13.169139, -90.0);
    SafeMoney_Create(19324, 2943, 10_000, 10_658, 1951.193969, -1979.538940, 13.163967, -90.0);
    SafeMoney_Create(19324, 2943, 10_000, 13_163, 616.932312, -1505.827270, 14.635740, -90.0);
    SafeMoney_Create(19324, 2943, 10_000, 14_013, 329.081939, -1819.155395, 3.897192, 0.0);
    SafeMoney_Create(19324, 2943, 10_000, 12_040, 227.439468, -1430.895996, 12.910178, -135.0);
    SafeMoney_Create(19324, 2943, 10_000, 10_484, 1327.015747, -1130.376708, 23.455205, -180.0);

    // Binco.
    SafeMoney_Create(2332, 1829, 12_000, 15_000, 1290.0, -1878.48, 13.0, 90.0);

    return 1;
}

#if !defined FINAL
hook OnPlayerConnect(playerid) {
    gPEditingsafeID[playerid] = -1;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    gPEditingsafeID[playerid] = -1;

    return 1;
}

hook OnPlayerEditDynamicObject(playerid, objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz) {
    if (gPEditingsafeID[playerid] == -1 || response != EDIT_RESPONSE_FINAL)
        return 1;

    new safeID = gPEditingsafeID[playerid];
    gPEditingsafeID[playerid] = -1;

    DestroyDynamic3DTextLabel(gSafes[safeID][sSafeMoney_TextLabel]);
    DestroyDynamicObject(gSafes[safeID][sSafeMoney_Object]);

    gSafes[safeID][sSafeMoney_TextLabel] = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} com a dinamite na mão para explodir o cofre",
        COLOUR_WHITE, x, y, z, 10.0, .worldid = 0
    );

    gSafes[safeID][sSafeMoney_Object] = CreateDynamicObject(gSafes[safeID][sSafeMoney_Model], x, y, z, 0.0, 0.0, rz, .worldid = 0);
    gSafes[safeID][sSafeMoney_MoneyRem] = gSafes[safeID][sSafeMoney_Money] + random(gSafes[safeID][sSafeMoney_ExtraRandomMoneyMax]);
    gSafes[safeID][sSafeMoney_RepairTimer] = 0;

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gSafes[safeID][sSafeMoney_TextLabel], safeID);

    printf("EDIT %d | SafeMoney_Create(%d, %d, %d, %d, %.2f, %.2f, %.2f, %.2f)", safeID, gSafes[safeID][sSafeMoney_Model], gSafes[safeID][sSafeMoney_BrokenModel], gSafes[safeID][sSafeMoney_Money], gSafes[safeID][sSafeMoney_ExtraRandomMoneyMax], x, y, z, rz);

    return 1;
}

CMD:criartmpsafe(playerid, params[]) {
    new model;
    new brokenModel;

    if (sscanf(params, "ii", model, brokenModel))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /CRIARTMPSAFE [MODELO] [MODELO QUEBRADO]");

    new Float:x, Float:y, Float:z, Float:r;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, r);

    SafeMoney_Create(model, brokenModel, 10_000, 15_000, x, y, z, r);

    printf("SafeMoney_Create(%d, %d, 10_000, 15_000, %.2f, %.2f, %.2f, %.2f)", model, brokenModel, 10_000, 15_000, x, y, z, r);

    return 1;
}
#endif
