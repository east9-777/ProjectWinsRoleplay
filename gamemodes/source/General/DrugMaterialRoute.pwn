/*---------------------------------------------------------------------------------------------
 *  File: General/DrugMaterialRoute.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kNumPoints 20

static const Float:kPoints[kNumPoints][4] = {
    { 1460.4568,   1098.7865,   10.42,   164.7288 },
    { 2803.2488,   891.7516,    10.35,   186.6385 },
    { 2395.6909,   2759.7595,   10.42,   3.0086 },
    { -1564.3479,  2706.0776,   55.44,   93.4155 },
    { -23.8220,    1348.4628,   8.77,    198.4868 },
    { -1675.5604,  434.8095,    6.78,    135.4543 },
    { -2541.1445,  -613.0351,   132.31,  88.2264 },
    { -2082.3894,  -2512.6504,  30.23,   60.2490 },
    { -2199.9233,  -2339.0791,  30.23,   270.2512 },
    { -88.5799,    -1595.5491,  2.21,    121.0957 },
    { 1729.0549,   -2069.1841,  13.11,   357.6680 },
    { 2771.0806,   -2380.1633,  13.23,   272.3833 },
    { 2509.1609,   -965.0179,   81.91,   5.1396 },
    { 2354.8760,   -651.7762,   127.65,  47.1751 },
    { 2331.6917,   10.4271,     26.08,   182.7688 },
    { 1488.3717,   360.3264,    19.0,    255.6381 },
    { 1336.8236,   398.7828,    19.15,   161.1620 },
    { 306.7604,    48.0503,     2.39,    169.6067 },
    { 40.1628,     -248.3963,   1.39,    127.9069 },
    { -2509.0200,  2369.9346,   4.58,    4.0434 }
};

static enum eRouteGoal {
    eRouteGoal_None,
    eRouteGoal_Cocaine,
    eRouteGoal_LSD,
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

    if (gPRouteGoal[playerid] == eRouteGoal_Cocaine) {
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Alcohol), RandomEx(1, 5));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_SulphuricAcid), RandomEx(3, 10));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Coca), RandomEx(3, 8));
    }
    else if (gPRouteGoal[playerid] == eRouteGoal_LSD) {
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Alcohol), RandomEx(1, 5));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_SulphuricAcid), RandomEx(3, 10));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Fungi), RandomEx(3, 8));
    }

    Inventory_AddItem(playerid, Item_Create(eItemClassID_Misc, kItemMisc_DirtyMoney), RandomEx(250, 1500));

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
        24,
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
        kPoints[newPoint][2] - 1.0,
        2.5,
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

DIALOG:DrugMatRoute_SelGoal(playerid, response, listitem, inputtext[]) {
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
            gPRouteGoal[playerid] = eRouteGoal_Cocaine;

        case 1:
            gPRouteGoal[playerid] = eRouteGoal_LSD;
    }

    gPCurPoint[playerid] = 0;

    gPMapIcon[playerid] = CreateDynamicMapIcon(
        kPoints[0][0],
        kPoints[0][1],
        kPoints[0][2],
        24,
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
        kPoints[0][2] - 1.0,
        2.5,
        0,
        0,
        playerid,
        75.0
    );

    return Notification_Show(playerid, eNotificationKind_Success, "O PRIMEIRO LOCAL DA ROTA FOI MARCADO NO MAPA");
}

DIALOG:DrugMatRoute_ConfirmRouteCancel(playerid, response, listitem, inputtext[]) {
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
    static const kDialogBody[] =                        \
        " \tRota\tXP Ganho\tNivel Necessario\n"         \
        "[1]\t{0086FF}Cocaina\t{B1B1B1}+2\t{B1B1B1}1\n" \
        "[2]\t{0086FF}LSD\t{B1B1B1}+2\t{B1B1B1}1"
    ;

    return DialogShow(playerid, DrugMatRoute_SelGoal, DIALOG_STYLE_TABLIST_HEADERS, 2, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Rota de Drogas", kDialogBody, "Confirmar", "Cancelar");
}

static OnPlayerRequestRouteCancel(playerid) {
    DialogShow(playerid, DrugMatRoute_ConfirmRouteCancel, DIALOG_STYLE_MSGBOX, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Rota de Drogas", "Você realmente deseja cancelar a rota?", "Confirmar", "Cancelar");
}

static OnPlayerApproachDealer(playerid) {
    if (gPRouteGoal[playerid] != eRouteGoal_None)
        Interactable_AddToMenu(playerid, true, "Cancelar rota", __addressof(OnPlayerRequestRouteCancel), 0);
    else
        Interactable_AddToMenu(playerid, true, "Selecionar rota", __addressof(OnPlayerRequestRoute), 0);
}

hook OnGameModeInit(playerid) {
    gActor = CreateDynamicActor(29, 2660.0, 719.55, 14.70, 90.0);
    ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);

    new intblLabel = CreateDynamic3DTextLabel(
        "Rota de Drogas\n{FFFFFF}Pressione {909090}[Y]{FFFFFF} para interagir",
        COLOUR_WINS,
        2660.0, 719.55, 14.70,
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
        gActor = CreateDynamicActor(28, 2660.0, 719.55, 14.70, 90.0);
        ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);
    }
    else if (hour == 8) {
        DestroyDynamicActor(gActor);
        gActor = CreateDynamicActor(29, 2660.0, 719.55, 14.70, 90.0);
        ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);
    }

    return 1;
}

#undef kNumPoints
