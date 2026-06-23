/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kNumPoints 20

static const Float:kPoints[kNumPoints][4] = {
    { -2789.9893, -379.9264,  7.2670,   181.7759 },
    { -2477.3777, -197.7093,  25.6384,  181.6537 },
    { -2098.7769, -278.1952,  35.3415,  184.8165 },
    { -1911.2676, 307.4380,   41.0680,  2.0406 },
    { -2293.8154, 2288.7666,  5.0055,   271.4739 },
    { -1450.4866, 2624.2815,  55.8571,  273.5235 },
    { -283.2293,  2686.8945,  62.7087,  182.8618 },
    { 1490.7955,  2681.0220,  10.8415,  0.5203 },
    { 2313.4229,  2813.6516,  10.8415,  0.0859 },
    { 2793.1929,  2016.2189,  10.8240,  2.3527 },
    { 1702.1603,  672.9695,   10.8415,  183.2962 },
    { 1409.0183,  295.1937,   19.5759,  68.8390 },
    { 650.1659,   -509.4082,  16.3571,  181.1244 },
    { 1131.0570,  -1199.5946, 32.0487,  271.2567 },
    { 812.3809,   -1277.4104, 13.6237,  91.0870 },
    { -263.9263,  -2184.9692, 29.0332,  207.1595 },
    { -9.6571,    -2487.2507, 36.6696,  207.2817 },
    { -2034.9547, -2330.9871, 30.6462,  228.7831 },
    { -2187.3481, -2322.1299, 30.6462,  322.9471 },
    { -2529.6802, -623.7903,  132.7812, 87.1776 }
};

static enum eRouteGoal {
    eRouteGoal_None,
    eRouteGoal_Lockpick,
    eRouteGoal_Armour,
}

static gActor;
static gPCheckpoint[MAX_PLAYERS];
static gPMapIcon[MAX_PLAYERS];
static gPCurPoint[MAX_PLAYERS];
static eRouteGoal:gPRouteGoal[MAX_PLAYERS];

static GetMaterialProgress(playerid, percent) {
    if (percent < 100)
        return 1;

    ClearAnimations(playerid);

    if (gPRouteGoal[playerid] == eRouteGoal_Lockpick) {
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Key), RandomEx(1, 5));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Metal), RandomEx(3, 10));
    }
    else if (gPRouteGoal[playerid] == eRouteGoal_Armour) {
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Twaron), RandomEx(5, 10));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_UHMWPE), RandomEx(5, 10));
    }

    Inventory_AddItem(playerid, Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney), RandomEx(250, 1250));

    new newPoint = gPCurPoint[playerid] + 1;

    if (newPoint >= kNumPoints) {
        newPoint = 0;
        gPCurPoint[playerid] = 0;
    }
    else {
        gPCurPoint[playerid] = newPoint;
    }

    gPMapIcon[playerid] = CreateDynamicMapIcon(
        kPoints[newPoint][0],
        kPoints[newPoint][1],
        kPoints[newPoint][2],
        27,
        COLOUR_WHITE,
        0,
        0,
        playerid,
        -1.0,
        MAPICON_GLOBAL
    );

    gPCheckpoint[playerid] = CreateDynamicCP(
        kPoints[newPoint][0],
        kPoints[newPoint][1],
        kPoints[newPoint][2] - 1.5,
        3.5,
        0,
        0,
        playerid,
        75.0
    );

    Player_GiveXP(playerid, 2);

    return Notification_Show(playerid, eNotificationKind_Success, "MATERIAIS COLETADOS");
}

hook OnPlayerEnterDynamicCP(playerid, checkpointid) {
    if (checkpointid != gPCheckpoint[playerid])
        return 1;

    DestroyDynamicMapIcon(gPMapIcon[playerid]);
    DestroyDynamicCP(gPCheckpoint[playerid]);

    ApplyAnimation(playerid, "BOMBER", "BOM_Plant_Loop", 4.1, true, false, false, false, 0);
    GenericProgressBar_Create(playerid, "Coletando materiais...", 5000, __addressof(GetMaterialProgress));

    return 1;
}

DIALOG:LpckArmourRoute_SelGoal(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    if (gPlayers[playerid][sPlayer_XP] < kCharacter_XPPerLevel * 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM O NIVEL NECESSARIO PARA FAZER ESSA ROTA");

    new slotID = Inventory_FindItemSlot(playerid, Item_Create(eItemClassID_Misc, kItemMisc_Map));

    if (slotID == kInventorySlot_InvalidID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE PRECISA DE UMA LISTA PARA PODER FAZER A ROTA");

    InventorySlot_Give(playerid, slotID, -1);

    switch (listitem) {
        case 0:
            gPRouteGoal[playerid] = eRouteGoal_Lockpick;

        case 1:
            gPRouteGoal[playerid] = eRouteGoal_Armour;
    }

    gPCurPoint[playerid] = 0;

    gPMapIcon[playerid] = CreateDynamicMapIcon(
        kPoints[0][0],
        kPoints[0][1],
        kPoints[0][2],
        27,
        COLOUR_WHITE,
        0,
        0,
        playerid,
        -1.0,
        MAPICON_GLOBAL
    );

    gPCheckpoint[playerid] = CreateDynamicCP(
        kPoints[0][0],
        kPoints[0][1],
        kPoints[0][2] - 1.5,
        3.5,
        0,
        0,
        playerid,
        75.0
    );

    return Notification_Show(playerid, eNotificationKind_Success, "O PRIMEIRO LOCAL DA ROTA FOI MARCADO NO MAPA");
}

DIALOG:LpckArmourRoute_ConfirmRouteCancel(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    DestroyDynamicMapIcon(gPMapIcon[playerid]);
    DestroyDynamicCP(gPCheckpoint[playerid]);

    gPCheckpoint[playerid] = INVALID_STREAMER_ID;
    gPCurPoint[playerid] = 0;
    gPRouteGoal[playerid] = eRouteGoal_None;

    return 1;
}

static OnPlayerRequestRoute(playerid) {
    static const kDialogBody[] =                            \
        " \tRota\tXP Ganho\tNivel Necessario\n"             \
        "[1]\t{0086FF}Lockpick\t{B1B1B1}+2\t{B1B1B1}1\n"    \
        "[2]\t{0086FF}Colete\t{B1B1B1}+2\t{B1B1B1}1"
    ;

    return DialogShow(playerid, LpckArmourRoute_SelGoal, DIALOG_STYLE_TABLIST_HEADERS, 2, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Rota de Lockpick e Colete", kDialogBody, "Confirmar", "Cancelar");
}

static OnPlayerRequestRouteCancel(playerid) {
    DialogShow(playerid, LpckArmourRoute_ConfirmRouteCancel, DIALOG_STYLE_MSGBOX, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Rota de Lockpick e Colete", "Você realmente deseja cancelar a rota?", "Confirmar", "Cancelar");
}

static OnPlayerApproachDealer(playerid) {
    if (gPRouteGoal[playerid] != eRouteGoal_None)
        Interactable_AddToMenu(playerid, true, "Cancelar rota", __addressof(OnPlayerRequestRouteCancel), 0);
    else
        Interactable_AddToMenu(playerid, true, "Selecionar rota", __addressof(OnPlayerRequestRoute), 0);
}
CMD:irrota(playerid) {
    SetPlayerPos(playerid, -2543.0, 220.6, 11.0);
    return 1;
}
hook OnGameModeInit(playerid) {
    gActor = CreateDynamicActor(206, -2543.0, 220.6, 11.0, 242.0);
    ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);

    new intblLabel = CreateDynamic3DTextLabel(
        "Rota de Lockpick e Colete\n{FFFFFF}Pressione {909090}[Y]{FFFFFF} para interagir",
        COLOUR_WINS,
        -2543.0, 220.6, 11.0,
        15.0,
        .worldid = 0
    );

    Interactable_Register(__addressof(OnPlayerApproachDealer), STREAMER_TYPE_3D_TEXT_LABEL, intblLabel, 0);

    return 1;
}

hook OnPlayerConnect(playerid) {
    gPCheckpoint[playerid] = INVALID_STREAMER_ID;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPRouteGoal[playerid] != eRouteGoal_None) {
        DestroyDynamicMapIcon(gPMapIcon[playerid]);
        DestroyDynamicCP(gPCheckpoint[playerid]);

        gPMapIcon[playerid] = INVALID_STREAMER_ID;
        gPCheckpoint[playerid] = INVALID_STREAMER_ID;
        gPCurPoint[playerid] = 0;
        gPRouteGoal[playerid] = eRouteGoal_None;
    }

    return 1;
}

hook OnChangeHour(now, hour) {
    if (hour == 20) {
        DestroyDynamicActor(gActor);
        gActor = CreateDynamicActor(184, -2543.0, 220.6, 11.0, 242.0);
        ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);
    }
    else if (hour == 8) {
        DestroyDynamicActor(gActor);
        gActor = CreateDynamicActor(206, -2543.0, 220.6, 11.0, 242.0);
        ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);
    }

    return 1;
}

#undef kNumPoints
