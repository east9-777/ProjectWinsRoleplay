/*---------------------------------------------------------------------------------------------
 *  File: General/WpnMaterialRoute.pwn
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
    { 1652.5475,   732.4603,    10.5703,   1.9588   },
    { 1330.0586,   1085.9608,   10.5703,   4.8640   },
    { 2364.6821,   2568.3708,   10.5703,   186.2146 },
    { -155.0762,   2765.1348,   62.3609,   146.1573 },
    { -731.8512,   2755.5925,   46.9766,   184.3822 },
    { -830.2582,   1552.6326,   26.8672,   273.4286 },
    { -137.2276,   1163.3569,   19.5,      2.1355   },
    { -101.4442,   1368.2795,   10.0234,   285.8082 },
    { -2046.8394,  148.9498,    28.5859,   2.6921   },
    { -2140.8794,  -271.8765,   35.0765,   2.1356   },
    { -2513.4722,  -661.5830,   139.0703,  92.6345  },
    { -1851.3665,  -1625.3733,  21.6831,   183.8256 },
    { -2071.1160,  -2248.3093,  31.4827,   145.3836 },
    { -1551.4531,  -2724.1191,  48.2886,   150.5011 },
    { -277.8005,   -2154.2698,  28.2969,   118.2353 },
    { 1694.9982,   -2011.5881,  13.8727,   273.2114 },
    { 2078.5291,   -2084.4695,  13.2969,   176.1291 },
    { 2451.1824,   -957.3502,   79.8129,   180.0384 },
    { 2318.3838,   -53.3217,    26.2266,   92.1729  },
    { 2865.2300,   892.1699,    10.5078,   181.2193 }
};

static enum eRouteGoal {
    eRouteGoal_None,
    eRouteGoal_Weapon,
    eRouteGoal_Ammo,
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

    if (gPRouteGoal[playerid] == eRouteGoal_Weapon) {
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Weapon), RandomEx(5, 20));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Metal), RandomEx(3, 10));
    }
    else if (gPRouteGoal[playerid] == eRouteGoal_Ammo) {
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Powder), RandomEx(5, 25));
        Inventory_AddItem(playerid, Item_Create(eItemClassID_Piece, kItemPiece_Metal), RandomEx(5, 20));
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
        18,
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

DIALOG:WpnMatRoute_SelGoal(playerid, response, listitem, inputtext[]) {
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
            gPRouteGoal[playerid] = eRouteGoal_Weapon;

        case 1:
            gPRouteGoal[playerid] = eRouteGoal_Ammo;
    }

    gPCurPoint[playerid] = 0;

    gPMapIcon[playerid] = CreateDynamicMapIcon(
        kPoints[0][0],
        kPoints[0][1],
        kPoints[0][2],
        18,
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

DIALOG:WpnMatRoute_ConfirmRouteCancel(playerid, response, listitem, inputtext[]) {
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
        "[1]\t{0086FF}Armas\t{B1B1B1}+2\t{B1B1B1}1\n"   \
        "[2]\t{0086FF}Munições\t{B1B1B1}+2\t{B1B1B1}1"
    ;

    return DialogShow(playerid, WpnMatRoute_SelGoal, DIALOG_STYLE_TABLIST_HEADERS, 2, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Rota de Armas e Munições", kDialogBody, "Confirmar", "Cancelar");
}

static OnPlayerRequestRouteCancel(playerid) {
    DialogShow(playerid, WpnMatRoute_ConfirmRouteCancel, DIALOG_STYLE_MSGBOX, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Rota de Armas e Munições", "Você realmente deseja cancelar a rota?", "Confirmar", "Cancelar");
}

static OnPlayerApproachDealer(playerid) {
    if (gPRouteGoal[playerid] != eRouteGoal_None)
        Interactable_AddToMenu(playerid, true, "Cancelar rota", __addressof(OnPlayerRequestRouteCancel), 0);
    else
        Interactable_AddToMenu(playerid, true, "Selecionar rota", __addressof(OnPlayerRequestRoute), 0);
}

hook OnGameModeInit(playerid) {
    gActor = CreateDynamicActor(206, 870.2, -25.0, 64.0, 160.0);
    ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);

    new intblLabel = CreateDynamic3DTextLabel(
        "Rota de Armas e Munições\n{FFFFFF}Pressione {909090}[Y]{FFFFFF} para interagir",
        COLOUR_WINS,
        870.2, -25.7, 64.0,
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
        gActor = CreateDynamicActor(184, 870.2, -25.0, 64.0, 160.0);
        ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);
    }
    else if (hour == 8) {
        DestroyDynamicActor(gActor);
        gActor = CreateDynamicActor(206, 870.2, -25.0, 64.0, 160.0);
        ApplyDynamicActorAnimation(gActor, "SHOP", "Smoke_RYD", 4.1, false, false, false, true, 0);
    }

    return 1;
}

#undef kNumPoints
