/*---------------------------------------------------------------------------------------------
 *  File: Organisation/Craft.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxProductsPerPage 6

static enum eProductCategory {
    eProductCategory_Weapons,
    eProductCategory_Drugs,
    eProductCategory_Misc,
}

// Necessary -> Nec

static enum sProduct {
    sProduct_Task,
    sProduct_Item,
    Seconds:sProduct_ProductionTime,
    sProduct_NecItems[5],
    sProduct_NecItemsAmount[5],
    sProduct_NecItemsCount,
    sProduct_NecMoney,
}

static gProducts[eProductCategory][16][sProduct];
static gNumProductsPerCategory[eProductCategory];
static gNumPagesPerCategory[eProductCategory];

static eProductCategory:gPCurrentCategory[MAX_PLAYERS];
static gPCurrentPage[MAX_PLAYERS];

/// Amount to manufacture.
/// DO NOT edit this variable if the player is manufacturing.
static gPAmountToManufacture[MAX_PLAYERS];

/// When the manufacturing will end.
static Timestamp:gPManufacturingEnd[MAX_PLAYERS];

static eProductCategory:gPManufacturingCategory[MAX_PLAYERS];
static gPManufacturingProductID[MAX_PLAYERS];

static eProductCategory:gPCurProductCategory[MAX_PLAYERS];
static gPCurProductID[MAX_PLAYERS];

static PlayerText:gPBackgroundTDs[MAX_PLAYERS][40];
static PlayerText:gPProductsTDs[MAX_PLAYERS][kMaxProductsPerPage][3];
static PlayerText:gPNecessaryItemsTDs[MAX_PLAYERS][5][3];

static GetDescriptionForTask(task_) {
    static const kDescriptions[][80 + 1] = {
        "TODO",
        "Instrumento utilizado para ataque ou defesa, projetado~n~para ferir ou eliminar.",
        "Componente essencial da arma, composto por projetil e~n~carga propulsora.",
        "Substancia ilegal utilizada para conseguir efeitos psicoativos.",
        "Equipamento de protecao corporal, utilizado para reduzir impactos."
    };

    switch (task_) {
        case kOrganisationTask_MfgWeapons:
            return kDescriptions[1];

        case kOrganisationTask_MfgAmmo:
            return kDescriptions[2];

        case kOrganisationTask_MfgDrugs:
            return kDescriptions[3];

        case kOrganisationTask_MfgBulletproof:
            return kDescriptions[4];
    }

    return kDescriptions[0];
}

hook OnGameModeInit() {
    /* -------------------------------- Armas & Munições -------------------------------- */

    gProducts[eProductCategory_Weapons][0][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][0][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_COLT45);
    gProducts[eProductCategory_Weapons][0][sProduct_ProductionTime] = Seconds:5;
    gProducts[eProductCategory_Weapons][0][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][0][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][0][sProduct_NecItemsAmount][0] = 7;
    gProducts[eProductCategory_Weapons][0][sProduct_NecItemsAmount][1] = 5;
    gProducts[eProductCategory_Weapons][0][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][0][sProduct_NecMoney] = 8_500;

    gProducts[eProductCategory_Weapons][1][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][1][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_SILENCED);
    gProducts[eProductCategory_Weapons][1][sProduct_ProductionTime] = Seconds:8;
    gProducts[eProductCategory_Weapons][1][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][1][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][1][sProduct_NecItemsAmount][0] = 10;
    gProducts[eProductCategory_Weapons][1][sProduct_NecItemsAmount][1] = 7;
    gProducts[eProductCategory_Weapons][1][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][1][sProduct_NecMoney] = 10_000;

    gProducts[eProductCategory_Weapons][2][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][2][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_DEAGLE);
    gProducts[eProductCategory_Weapons][2][sProduct_ProductionTime] = Seconds:7;
    gProducts[eProductCategory_Weapons][2][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][2][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][2][sProduct_NecItemsAmount][0] = 12;
    gProducts[eProductCategory_Weapons][2][sProduct_NecItemsAmount][1] = 5;
    gProducts[eProductCategory_Weapons][2][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][2][sProduct_NecMoney] = 10_000;

    gProducts[eProductCategory_Weapons][3][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][3][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_SHOTGUN);
    gProducts[eProductCategory_Weapons][3][sProduct_ProductionTime] = Seconds:10;
    gProducts[eProductCategory_Weapons][3][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][3][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][3][sProduct_NecItemsAmount][0] = 15;
    gProducts[eProductCategory_Weapons][3][sProduct_NecItemsAmount][1] = 8;
    gProducts[eProductCategory_Weapons][3][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][3][sProduct_NecMoney] = 15_000;

    gProducts[eProductCategory_Weapons][4][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][4][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_UZI);
    gProducts[eProductCategory_Weapons][4][sProduct_ProductionTime] = Seconds:8;
    gProducts[eProductCategory_Weapons][4][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][4][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][4][sProduct_NecItemsAmount][0] = 12;
    gProducts[eProductCategory_Weapons][4][sProduct_NecItemsAmount][1] = 6;
    gProducts[eProductCategory_Weapons][4][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][4][sProduct_NecMoney] = 12_000;

    gProducts[eProductCategory_Weapons][5][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][5][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_MP5);
    gProducts[eProductCategory_Weapons][5][sProduct_ProductionTime] = Seconds:10;
    gProducts[eProductCategory_Weapons][5][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][5][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][5][sProduct_NecItemsAmount][0] = 20;
    gProducts[eProductCategory_Weapons][5][sProduct_NecItemsAmount][1] = 10;
    gProducts[eProductCategory_Weapons][5][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][5][sProduct_NecMoney] = 18_000;

    gProducts[eProductCategory_Weapons][6][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][6][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_TEC9);
    gProducts[eProductCategory_Weapons][6][sProduct_ProductionTime] = Seconds:9;
    gProducts[eProductCategory_Weapons][6][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][6][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][6][sProduct_NecItemsAmount][0] = 13;
    gProducts[eProductCategory_Weapons][6][sProduct_NecItemsAmount][1] = 7;
    gProducts[eProductCategory_Weapons][6][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][6][sProduct_NecMoney] = 15_000;

    gProducts[eProductCategory_Weapons][7][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][7][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_AK47);
    gProducts[eProductCategory_Weapons][7][sProduct_ProductionTime] = Seconds:20;
    gProducts[eProductCategory_Weapons][7][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][7][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][7][sProduct_NecItemsAmount][0] = 25;
    gProducts[eProductCategory_Weapons][7][sProduct_NecItemsAmount][1] = 15;
    gProducts[eProductCategory_Weapons][7][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][7][sProduct_NecMoney] = 25_000;

    gProducts[eProductCategory_Weapons][8][sProduct_Task] = kOrganisationTask_MfgWeapons;
    gProducts[eProductCategory_Weapons][8][sProduct_Item] = Item_Create(eItemClassID_Weapon, _:WEAPON_M4);
    gProducts[eProductCategory_Weapons][8][sProduct_ProductionTime] = Seconds:25;
    gProducts[eProductCategory_Weapons][8][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Weapon);
    gProducts[eProductCategory_Weapons][8][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][8][sProduct_NecItemsAmount][0] = 30;
    gProducts[eProductCategory_Weapons][8][sProduct_NecItemsAmount][1] = 15;
    gProducts[eProductCategory_Weapons][8][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][8][sProduct_NecMoney] = 30_000;

    gProducts[eProductCategory_Weapons][9][sProduct_Task] = kOrganisationTask_MfgAmmo;
    gProducts[eProductCategory_Weapons][9][sProduct_Item] = Item_Create(eItemClassID_Ammo, kItemAmmo_AssaultRifle);
    gProducts[eProductCategory_Weapons][9][sProduct_ProductionTime] = Seconds:1;
    gProducts[eProductCategory_Weapons][9][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Powder);
    gProducts[eProductCategory_Weapons][9][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][9][sProduct_NecItemsAmount][0] = 4;
    gProducts[eProductCategory_Weapons][9][sProduct_NecItemsAmount][1] = 2;
    gProducts[eProductCategory_Weapons][9][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][9][sProduct_NecMoney] = 280;

    gProducts[eProductCategory_Weapons][10][sProduct_Task] = kOrganisationTask_MfgAmmo;
    gProducts[eProductCategory_Weapons][10][sProduct_Item] = Item_Create(eItemClassID_Ammo, kItemAmmo_Pistol);
    gProducts[eProductCategory_Weapons][10][sProduct_ProductionTime] = Seconds:1;
    gProducts[eProductCategory_Weapons][10][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Powder);
    gProducts[eProductCategory_Weapons][10][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][10][sProduct_NecItemsAmount][0] = 2;
    gProducts[eProductCategory_Weapons][10][sProduct_NecItemsAmount][1] = 1;
    gProducts[eProductCategory_Weapons][10][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][10][sProduct_NecMoney] = 180;

    gProducts[eProductCategory_Weapons][11][sProduct_Task] = kOrganisationTask_MfgAmmo;
    gProducts[eProductCategory_Weapons][11][sProduct_Item] = Item_Create(eItemClassID_Ammo, kItemAmmo_MachineGun);
    gProducts[eProductCategory_Weapons][11][sProduct_ProductionTime] = Seconds:1;
    gProducts[eProductCategory_Weapons][11][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Powder);
    gProducts[eProductCategory_Weapons][11][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][11][sProduct_NecItemsAmount][0] = 3;
    gProducts[eProductCategory_Weapons][11][sProduct_NecItemsAmount][1] = 2;
    gProducts[eProductCategory_Weapons][11][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][11][sProduct_NecMoney] = 200;

    gProducts[eProductCategory_Weapons][12][sProduct_Task] = kOrganisationTask_MfgAmmo;
    gProducts[eProductCategory_Weapons][12][sProduct_Item] = Item_Create(eItemClassID_Ammo, kItemAmmo_Shotgun);
    gProducts[eProductCategory_Weapons][12][sProduct_ProductionTime] = Seconds:2;
    gProducts[eProductCategory_Weapons][12][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Powder);
    gProducts[eProductCategory_Weapons][12][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Weapons][12][sProduct_NecItemsAmount][0] = 5;
    gProducts[eProductCategory_Weapons][12][sProduct_NecItemsAmount][1] = 3;
    gProducts[eProductCategory_Weapons][12][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Weapons][12][sProduct_NecMoney] = 220;

    gNumProductsPerCategory[eProductCategory_Weapons] = 13;

    /* -------------------------------- Drogas -------------------------------- */

    gProducts[eProductCategory_Drugs][0][sProduct_Task] = kOrganisationTask_MfgDrugs;
    gProducts[eProductCategory_Drugs][0][sProduct_Item] = Item_Create(eItemClassID_Drug, kItemDrug_Cocaine);
    gProducts[eProductCategory_Drugs][0][sProduct_ProductionTime] = Seconds:3;
    gProducts[eProductCategory_Drugs][0][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Alcohol);
    gProducts[eProductCategory_Drugs][0][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Coca);
    gProducts[eProductCategory_Drugs][0][sProduct_NecItems][2] = Item_Create(eItemClassID_Piece, kItemPiece_SulphuricAcid);
    gProducts[eProductCategory_Drugs][0][sProduct_NecItemsAmount][0] = 2;
    gProducts[eProductCategory_Drugs][0][sProduct_NecItemsAmount][1] = 5;
    gProducts[eProductCategory_Drugs][0][sProduct_NecItemsAmount][2] = 3;
    gProducts[eProductCategory_Drugs][0][sProduct_NecItemsCount] = 3;
    gProducts[eProductCategory_Drugs][0][sProduct_NecMoney] = 250;

    gProducts[eProductCategory_Drugs][1][sProduct_Task] = kOrganisationTask_MfgDrugs;
    gProducts[eProductCategory_Drugs][1][sProduct_Item] = Item_Create(eItemClassID_Drug, kItemDrug_LSD);
    gProducts[eProductCategory_Drugs][1][sProduct_ProductionTime] = Seconds:5;
    gProducts[eProductCategory_Drugs][1][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_SulphuricAcid);
    gProducts[eProductCategory_Drugs][1][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Fungi);
    gProducts[eProductCategory_Drugs][1][sProduct_NecItems][2] = Item_Create(eItemClassID_Piece, kItemPiece_Alcohol);
    gProducts[eProductCategory_Drugs][1][sProduct_NecItemsAmount][0] = 4;
    gProducts[eProductCategory_Drugs][1][sProduct_NecItemsAmount][1] = 5;
    gProducts[eProductCategory_Drugs][1][sProduct_NecItemsAmount][2] = 2;
    gProducts[eProductCategory_Drugs][1][sProduct_NecItemsCount] = 3;
    gProducts[eProductCategory_Drugs][1][sProduct_NecMoney] = 550;

    gNumProductsPerCategory[eProductCategory_Drugs] = 2;

    /* -------------------------------- Misc -------------------------------- */

    gProducts[eProductCategory_Misc][0][sProduct_Task] = kOrganisationTask_MfgBulletproof;
    gProducts[eProductCategory_Misc][0][sProduct_Item] = Item_Create(eItemClassID_Misc, kItemMisc_Armour);
    gProducts[eProductCategory_Misc][0][sProduct_ProductionTime] = Seconds:5;
    gProducts[eProductCategory_Misc][0][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Twaron);
    gProducts[eProductCategory_Misc][0][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_UHMWPE);
    gProducts[eProductCategory_Misc][0][sProduct_NecItemsAmount][0] = 10;
    gProducts[eProductCategory_Misc][0][sProduct_NecItemsAmount][1] = 5;
    gProducts[eProductCategory_Misc][0][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Misc][0][sProduct_NecMoney] = 4500;

    gProducts[eProductCategory_Misc][1][sProduct_Task] = kOrganisationTask_MfgLockpick;
    gProducts[eProductCategory_Misc][1][sProduct_Item] = Item_Create(eItemClassID_Misc, kItemMisc_Lockpick);
    gProducts[eProductCategory_Misc][1][sProduct_ProductionTime] = Seconds:8;
    gProducts[eProductCategory_Misc][1][sProduct_NecItems][0] = Item_Create(eItemClassID_Piece, kItemPiece_Metal);
    gProducts[eProductCategory_Misc][1][sProduct_NecItems][1] = Item_Create(eItemClassID_Piece, kItemPiece_Key);
    gProducts[eProductCategory_Misc][1][sProduct_NecItemsAmount][0] = 3;
    gProducts[eProductCategory_Misc][1][sProduct_NecItemsAmount][1] = 1;
    gProducts[eProductCategory_Misc][1][sProduct_NecItemsCount] = 2;
    gProducts[eProductCategory_Misc][1][sProduct_NecMoney] = 2500;

    gNumProductsPerCategory[eProductCategory_Misc] = 2;

    /* -------------------------------- ---- -------------------------------- */

    gNumPagesPerCategory[eProductCategory_Weapons] = (gNumProductsPerCategory[eProductCategory_Weapons] + kMaxProductsPerPage - 1) / kMaxProductsPerPage;
    gNumPagesPerCategory[eProductCategory_Drugs] = (gNumProductsPerCategory[eProductCategory_Drugs] + kMaxProductsPerPage - 1) / kMaxProductsPerPage;
    gNumPagesPerCategory[eProductCategory_Misc] = (gNumProductsPerCategory[eProductCategory_Misc] + kMaxProductsPerPage - 1) / kMaxProductsPerPage;

    return 1;
}

hook PlayerCharOnCreated(playerid, charDBID) {
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "INSERT INTO Manufacture (ID) VALUES (%d)", charDBID);
    mysql_tquery(gDBHandle, gQuery);

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    gPCurrentCategory[playerid] = eProductCategory_Weapons;
    gPCurrentPage[playerid] = 0;
    gPManufacturingEnd[playerid] = Timestamp:0;
    gPAmountToManufacture[playerid] = 1;
    gPCurProductCategory[playerid] = eProductCategory_Weapons;
    gPCurProductID[playerid] = 0;
    gPBackgroundTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    // These variables don't need to be initialised; we can know if the player is manufacturing by checking
    // if `gPManufacturingEnd` != 0.

    // gPManufacturingCategory[playerid] = 0;
    // gPManufacturingProductID[playerid] = 0;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT * FROM Manufacture WHERE ID=%d", gPlayers[playerid][sPlayer_CharDBID]);
    mysql_tquery(gDBHandle, gQuery, "Craft_OnPrevMfgDataLoaded", "i", playerid);

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPBackgroundTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        Craft_Close(playerid);

    if (gPManufacturingEnd[playerid] == Timestamp:0)
        return 1;

    new Timestamp:remTs = gPManufacturingEnd[playerid] - Now();

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "UPDATE Manufacture SET Active=1, Category=%d, ProductID=%d, Amount=%d, RemTs=%d WHERE ID=%d",
        _:gPManufacturingCategory[playerid],
        gPManufacturingProductID[playerid],
        gPAmountToManufacture[playerid],
        _:remTs,
        gPlayers[playerid][sPlayer_CharDBID]
    );

    mysql_tquery(gDBHandle, gQuery);

    return 1;
}

Craft_Open(playerid) {
    // `Craft_Close` destroys all TDs but does not set all them to `INVALID_PLAYER_TEXT_DRAW`.

    if (gPManufacturingEnd[playerid])
        return 0;

    PlayerHud_Hide(playerid);

    for (new i; i < kMaxProductsPerPage; ++i)
        gPProductsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    for (new i; i < sizeof gPNecessaryItemsTDs[]; ++i)
        gPNecessaryItemsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    CreateBackgrundTDs(playerid);

    for (new i; i < sizeof gPBackgroundTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPBackgroundTDs[playerid][i]);

    gPCurrentCategory[playerid] = eProductCategory_Weapons;
    gPCurrentPage[playerid] = 0;
    gPCurProductCategory[playerid] = eProductCategory_Weapons;
    gPCurProductID[playerid] = 0;
    gPAmountToManufacture[playerid] = 1;

    ShowProducts(playerid);
    SetCentralProduct(playerid, eProductCategory_Weapons, 0);

    PlayerTextDrawSetString(
        playerid,
        gPBackgroundTDs[playerid][24],
        "%d-%d",
        gPCurrentPage[playerid] + 1,
        gNumPagesPerCategory[eProductCategory_Weapons]
    );

    SelectTextDraw(playerid, COLOUR_WINS);

    return 1;
}

PUBLIC:Craft_Close(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPBackgroundTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPBackgroundTDs[playerid][i]);

    for (new i; i < kMaxProductsPerPage; ++i) {
        if (gPProductsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPProductsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPProductsTDs[playerid][i][j]);
    }

    for (new i; i < sizeof gPNecessaryItemsTDs[]; ++i) {
        if (gPNecessaryItemsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPNecessaryItemsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPNecessaryItemsTDs[playerid][i][j]);
    }

    gPBackgroundTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    PlayerHud_Show(playerid);
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (gPBackgroundTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        Craft_Close(playerid);

    return 1;
}

static SetAmountToManufacture(playerid, amount, bool:updateNecItemsTDs) {
    new eProductCategory:category = gPCurProductCategory[playerid];
    new productID = gPCurProductID[playerid];

    static time[16];
    TimeFormat(Timestamp:(gProducts[category][productID][sProduct_ProductionTime] * Seconds:amount), "%H:%M:%S", time);

    PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][30], time);
    PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][32], FormatNumberWithDots(gProducts[category][productID][sProduct_NecMoney] * amount));
    PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][34], "Quantidade: %d", amount);

    gPAmountToManufacture[playerid] = amount;

    if (!updateNecItemsTDs)
        return;

    new necessaryItemsCount = gProducts[category][productID][sProduct_NecItemsCount];

    for (new i; i < necessaryItemsCount; ++i) {
        PlayerTextDrawSetString(
            playerid,
            gPNecessaryItemsTDs[playerid][i][2],
            "%dx",
            gProducts[category][productID][sProduct_NecItemsAmount][i] * amount
        );
    }
}

static SetCentralProduct(playerid, eProductCategory:category, productID) {
    gPCurProductCategory[playerid] = category;
    gPCurProductID[playerid] = productID;

    PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][25], Item_GetName(gProducts[category][productID][sProduct_Item]));
    PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][26], GetDescriptionForTask(gProducts[category][productID][sProduct_Task]));

    new itemPreviewModel;
    new Float:itemPreviewRotX;
    new Float:itemPreviewRotY;
    new Float:itemPreviewRotZ;
    new Float:itemPreviewZoom;

    Item_GetPreview(gProducts[category][productID][sProduct_Item], itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);
    
    PlayerTextDrawHide(playerid, gPBackgroundTDs[playerid][27]);
    PlayerTextDrawSetPreviewModel(playerid, gPBackgroundTDs[playerid][27], itemPreviewModel);
    PlayerTextDrawSetPreviewRot(playerid, gPBackgroundTDs[playerid][27], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);
    PlayerTextDrawShow(playerid, gPBackgroundTDs[playerid][27]);

    static time[16];
    TimeFormat(Timestamp:gProducts[category][productID][sProduct_ProductionTime], "%H:%M:%S", time);

    PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][30], time);
    PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][32], FormatNumberWithDots(gProducts[category][productID][sProduct_NecMoney]));

    for (new i; i < sizeof gPNecessaryItemsTDs[]; ++i) {
        if (gPNecessaryItemsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPNecessaryItemsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPNecessaryItemsTDs[playerid][i][j]);

        gPNecessaryItemsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }

    new necessaryItemsCount = gProducts[category][productID][sProduct_NecItemsCount];

    for (new i; i < necessaryItemsCount; ++i) {
        CreateNecessaryItemTDs(playerid, i, gProducts[category][productID][sProduct_NecItems][i], gProducts[category][productID][sProduct_NecItemsAmount][i]);

        for (new j; j < sizeof gPNecessaryItemsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPNecessaryItemsTDs[playerid][i][j]);
    }

    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][36], "Craft_OnClickManufacture", "ii", _:category, productID);
}

static ShowProducts(playerid) {
    // Destroy previous TDs.
    for (new i; i < kMaxProductsPerPage; ++i) {
        if (gPProductsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPProductsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPProductsTDs[playerid][i][j]);

        gPProductsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }

    new eProductCategory:category = gPCurrentCategory[playerid];

    new it = gPCurrentPage[playerid] * kMaxProductsPerPage;
    new end = it + kMaxProductsPerPage;

    if (end >= gNumProductsPerCategory[category])
        end = gNumProductsPerCategory[category];

    for (new i; it != end; ++i, ++it) {
        CreateProductTDs(playerid, i, category, it);

        for (new j; j < sizeof gPProductsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPProductsTDs[playerid][i][j]);
    }
}

static RestoreMoneyAndItemsToPlayer(playerid) {
    new eProductCategory:category = gPManufacturingCategory[playerid];
    new productID = gPManufacturingProductID[playerid];
    new necessaryItemsCount = gProducts[category][productID][sProduct_NecItemsCount];

    for (new i; i < necessaryItemsCount; ++i) {
        Inventory_AddItem(
            playerid,
            gProducts[category][productID][sProduct_NecItems][i],
            gProducts[category][productID][sProduct_NecItemsAmount][i]
        );
    }

    GivePlayerMoney(playerid, gProducts[category][productID][sProduct_NecMoney]);
}

PUBLIC:ManufactureItemProgress(playerid, percent) {
    new orgID = gPlayers[playerid][sPlayer_OrgID];

    // Safety check: maybe the player was dismissed while manufacturing.
    if (orgID == kOrganisation_InvalidID) {
        RestoreMoneyAndItemsToPlayer(playerid);

        gPManufacturingEnd[playerid] = Timestamp:0;

        return 0;
    }

    if (GetPlayerDistanceFromPoint(
        playerid,
        gOrganisations[orgID][sOrganisation_TableLocation][0],
        gOrganisations[orgID][sOrganisation_TableLocation][1],
        gOrganisations[orgID][sOrganisation_TableLocation][2]) > 25.0)
    {
        ClearAnimations(playerid);
        RestoreMoneyAndItemsToPlayer(playerid);
        gPManufacturingEnd[playerid] = Timestamp:0;
        Notification_Show(playerid, eNotificationKind_Error, "FABRICACAO CANCELADA PORQUE VOCE ESTA MUITO LONGE");
        return 0;
    }

    if (percent < 100)
        return 1;

    ClearAnimations(playerid);

    new eProductCategory:category = gPManufacturingCategory[playerid];
    new productID = gPManufacturingProductID[playerid];
    new item = gProducts[category][productID][sProduct_Item];

    if (Inventory_AddItem(playerid, item, gPAmountToManufacture[playerid]) == kInventorySlot_InvalidID) {
        Notification_Show(playerid, eNotificationKind_Error, "O ITEM FABRICADO NAO PODE SER ADICIONADO AO INVENTARIO PORQUE ESTA CHEIO");
        return 0;
    }

    gPManufacturingEnd[playerid] = Timestamp:0;
    // gPManufacturingCategory[playerid] = -1;
    // gPManufacturingProductID[playerid] = -1;

    Notification_Show(playerid, eNotificationKind_Success, "ITEM FABRICADO ADICIONADO AO INVENTARIO");

    return 1;
}

/// Gets the inventory slots of the necessary items to manufacture specific product.
/// Returns false if the player does not have the necessary items to manufacture.
static bool:GetInventorySlotOfNecItems(playerid, inventorySlots[], eProductCategory:category, productID) {
    new necessaryItemsCount = gProducts[category][productID][sProduct_NecItemsCount];
    new bool:hasTheItem = false;

    for (new i; i < necessaryItemsCount; ++i) {
        for (new j; j < kInventory_NumSlots; ++j) {
            if (gPInventoryItems[playerid][j] != gProducts[category][productID][sProduct_NecItems][i])
                continue;

            hasTheItem = true;
            inventorySlots[i] = j;

            break;
        }

        if (!hasTheItem)
            return false;

        hasTheItem = false;
    }

    return true;
}

PUBLIC:Craft_OnPrevMfgDataLoaded(playerid) {
    new isActive;
    cache_get_value_name_int(0, "Active", isActive);

    if (!isActive)
        return;

    new Timestamp:remTs;

    cache_get_value_name_int(0, "Category", _:gPManufacturingCategory[playerid]);
    cache_get_value_name_int(0, "ProductID", gPManufacturingProductID[playerid]);
    cache_get_value_name_int(0, "Amount", gPAmountToManufacture[playerid]);
    cache_get_value_name_int(0, "RemTs", _:remTs);

    GenericProgressBar_Create(playerid, "Fabricando...", _:remTs * 1000, __addressof(ManufactureItemProgress));

    gPManufacturingEnd[playerid] = Now() + remTs;

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "UPDATE Manufacture SET Active=0 WHERE ID=%d",
        gPlayers[playerid][sPlayer_CharDBID]
    );

    mysql_tquery(gDBHandle, gQuery);
}

PUBLIC:Craft_OnClickProduct(playerid, eProductCategory:category, productID) {
    if (!gPManufacturingEnd[playerid])
        SetAmountToManufacture(playerid, 1, false);

    SetCentralProduct(playerid, category, productID);

    return 1;
}

PUBLIC:Craft_OnClickManufacture(playerid, eProductCategory:category, productID) {
    new orgID = gPlayers[playerid][sPlayer_OrgID];

    // Safety check: maybe the player was dismissed.
    if (orgID == kOrganisation_InvalidID) {
        Craft_Close(playerid);
        return 1;
    }

    if (!(gOrganisations[orgID][sOrganisation_Tasks] & gProducts[category][productID][sProduct_Task]))
        return Notification_Show(playerid, eNotificationKind_Error, "SUA ORGANIZACAO NAO FABRICA ESSE TIPO DE ITEM");

    if (gPManufacturingEnd[playerid])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE JA ESTA FABRICANDO UM ITEM");

    new amountToMfg = gPAmountToManufacture[playerid];

    if (gPlayers[playerid][sPlayer_Money] < gProducts[category][productID][sProduct_NecMoney] * amountToMfg)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DINHEIRO SUFICIENTE");

    static inventorySlots[5];

    if (!GetInventorySlotOfNecItems(playerid, inventorySlots, category, productID))
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM TODOS OS ITENS NECESSARIOS");

    {
        // Remove the necessary money and items from the player.

        new necessaryItemsCount = gProducts[category][productID][sProduct_NecItemsCount];
        new invSlotID;

        for (new i; i < necessaryItemsCount; ++i) {
            invSlotID = inventorySlots[i];

            if (gPInventoryItemsAmount[playerid][invSlotID] < gProducts[category][productID][sProduct_NecItemsAmount][i] * amountToMfg)
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM TODOS OS ITENS NECESSARIOS");

            InventorySlot_Give(
                playerid,
                invSlotID,
                -(gProducts[category][productID][sProduct_NecItemsAmount][i] * amountToMfg)
            );
        }

        GivePlayerMoney(playerid, -(gProducts[category][productID][sProduct_NecMoney] * amountToMfg));
    }

    new Seconds:seconds = gProducts[category][productID][sProduct_ProductionTime] * Seconds:amountToMfg;

    Craft_Close(playerid);
    GenericProgressBar_Create(playerid, "Fabricando...", _:seconds * 1000, __addressof(ManufactureItemProgress));

    ApplyAnimation(playerid, "INT_HOUSE", "wash_up", 4.1, true, false, false, false, 0);

    gPManufacturingEnd[playerid] = Now() + seconds;
    gPManufacturingCategory[playerid] = category;
    gPManufacturingProductID[playerid] = productID;

    return 1;
}

PUBLIC:Craft_OnClickAdvPage(playerid, bool:forward_) {
    new eProductCategory:category = gPCurrentCategory[playerid];
    new newPage = gPCurrentPage[playerid];

    if (forward_) {
        newPage += 1;

        if (newPage >= gNumPagesPerCategory[category])
            newPage = 0;
    }
    else {
        newPage -= 1;

        if (newPage < 0)
            newPage = gNumPagesPerCategory[category] - 1;
    }

    gPCurrentPage[playerid] = newPage;

    PlayerTextDrawSetString(
        playerid,
        gPBackgroundTDs[playerid][24],
        "%d-%d",
        newPage + 1,
        gNumPagesPerCategory[category]
    );

    ShowProducts(playerid);
}

PUBLIC:Craft_OnClickCategory(playerid, eProductCategory:category) {
    gPCurrentCategory[playerid] = category;
    gPCurrentPage[playerid] = 0;

    PlayerTextDrawSetString(
        playerid,
        gPBackgroundTDs[playerid][24],
        "1-%d",
        gNumPagesPerCategory[category]
    );

    ShowProducts(playerid);
}

DIALOG:Craft_SelectAmountToMfg(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new amount;

    if (sscanf(inputtext, "i", amount) || amount < 1 /* || amount > 25 */)
        return Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO OU MUITO GRANDE");

    SetAmountToManufacture(playerid, amount, true);

    return 1;
}

PUBLIC:Craft_OnClickAmount(playerid) {
    DialogShow(playerid, Craft_SelectAmountToMfg, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Fabricar", "Escreva a quantidade que você deseja fabricar:", "Confirmar", "Cancelar");
}

static CreateProductTDs(playerid, slotID, eProductCategory:category, productID) {
    new itemPreviewModel;
    new Float:itemPreviewRotX;
    new Float:itemPreviewRotY;
    new Float:itemPreviewRotZ;
    new Float:itemPreviewZoom;

    Item_GetPreview(gProducts[category][productID][sProduct_Item], itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

    gPProductsTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, 185.699, 181.900 + 21.7 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPProductsTDs[playerid][slotID][0], 103.400, 20.700);
    PlayerTextDrawAlignment(playerid, gPProductsTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPProductsTDs[playerid][slotID][0], 101257215);
    PlayerTextDrawSetShadow(playerid, gPProductsTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPProductsTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPProductsTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPProductsTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPProductsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetSelectable(playerid, gPProductsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetClick(playerid, gPProductsTDs[playerid][slotID][0], "Craft_OnClickProduct", "ii", _:category, productID);

    gPProductsTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, 187.199, 183.400 + 21.7 * slotID, "_");
    PlayerTextDrawTextSize(playerid, gPProductsTDs[playerid][slotID][1], 15.300, 18.200);
    PlayerTextDrawAlignment(playerid, gPProductsTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPProductsTDs[playerid][slotID][1], -1);
    PlayerTextDrawSetShadow(playerid, gPProductsTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPProductsTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPProductsTDs[playerid][slotID][1], 85);
    PlayerTextDrawFont(playerid, gPProductsTDs[playerid][slotID][1], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPProductsTDs[playerid][slotID][1], false);
    PlayerTextDrawSetPreviewModel(playerid, gPProductsTDs[playerid][slotID][1], itemPreviewModel);
    PlayerTextDrawSetPreviewRot(playerid, gPProductsTDs[playerid][slotID][1], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPProductsTDs[playerid][slotID][1], 0, 0);

    gPProductsTDs[playerid][slotID][2] = CreatePlayerTextDraw(playerid, 208.200, 188.099 + 21.7 * slotID, Item_GetName(gProducts[category][productID][sProduct_Item]));
    PlayerTextDrawLetterSize(playerid, gPProductsTDs[playerid][slotID][2], 0.150, 0.840);
    PlayerTextDrawAlignment(playerid, gPProductsTDs[playerid][slotID][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPProductsTDs[playerid][slotID][2], -1);
    PlayerTextDrawSetShadow(playerid, gPProductsTDs[playerid][slotID][2], 0);
    PlayerTextDrawSetOutline(playerid, gPProductsTDs[playerid][slotID][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPProductsTDs[playerid][slotID][2], 150);
    PlayerTextDrawFont(playerid, gPProductsTDs[playerid][slotID][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPProductsTDs[playerid][slotID][2], true);
}

static CreateNecessaryItemTDs(playerid, slotID, item, amount) {
    new itemPreviewModel;
    new Float:itemPreviewRotX;
    new Float:itemPreviewRotY;
    new Float:itemPreviewRotZ;
    new Float:itemPreviewZoom;

    Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

    gPNecessaryItemsTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, 305.499 + 28.8 * slotID, 274.200, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPNecessaryItemsTDs[playerid][slotID][0], 27.800, 28.200);
    PlayerTextDrawAlignment(playerid, gPNecessaryItemsTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPNecessaryItemsTDs[playerid][slotID][0], 101257215);
    PlayerTextDrawSetShadow(playerid, gPNecessaryItemsTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPNecessaryItemsTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPNecessaryItemsTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPNecessaryItemsTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPNecessaryItemsTDs[playerid][slotID][0], true);

    gPNecessaryItemsTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, 311.999 + 28.8 * slotID, 279.099, "_");
    PlayerTextDrawTextSize(playerid, gPNecessaryItemsTDs[playerid][slotID][1], 15.400, 18.500);
    PlayerTextDrawAlignment(playerid, gPNecessaryItemsTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPNecessaryItemsTDs[playerid][slotID][1], -1);
    PlayerTextDrawSetShadow(playerid, gPNecessaryItemsTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPNecessaryItemsTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPNecessaryItemsTDs[playerid][slotID][1], 0);
    PlayerTextDrawFont(playerid, gPNecessaryItemsTDs[playerid][slotID][1], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPNecessaryItemsTDs[playerid][slotID][1], false);
    PlayerTextDrawSetPreviewModel(playerid, gPNecessaryItemsTDs[playerid][slotID][1], itemPreviewModel);
    PlayerTextDrawSetPreviewRot(playerid, gPNecessaryItemsTDs[playerid][slotID][1], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPNecessaryItemsTDs[playerid][slotID][1], 0, 0);

    gPNecessaryItemsTDs[playerid][slotID][2] = CreatePlayerTextDraw(playerid, 330.600 + 28.8 * slotID, 292.800, "%dx", amount);
    PlayerTextDrawLetterSize(playerid, gPNecessaryItemsTDs[playerid][slotID][2], 0.109, 0.710);
    PlayerTextDrawAlignment(playerid, gPNecessaryItemsTDs[playerid][slotID][2], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPNecessaryItemsTDs[playerid][slotID][2], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPNecessaryItemsTDs[playerid][slotID][2], 0);
    PlayerTextDrawSetOutline(playerid, gPNecessaryItemsTDs[playerid][slotID][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPNecessaryItemsTDs[playerid][slotID][2], 150);
    PlayerTextDrawFont(playerid, gPNecessaryItemsTDs[playerid][slotID][2], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, gPNecessaryItemsTDs[playerid][slotID][2], true);
}

#undef kMaxProductsPerPage

static CreateBackgrundTDs(playerid) {
    gPBackgroundTDs[playerid][0] = CreatePlayerTextDraw(playerid, 183.699, 128.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][0], 272.000, 212.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][0], 118298623);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][0], true);

    gPBackgroundTDs[playerid][1] = CreatePlayerTextDraw(playerid, 175.000, 118.199, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][1], 18.599, 23.399);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][1], 118298623);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][1], true);

    gPBackgroundTDs[playerid][2] = CreatePlayerTextDraw(playerid, 446.200, 118.199, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][2], 18.599, 23.399);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][2], 118298623);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][2], true);

    gPBackgroundTDs[playerid][3] = CreatePlayerTextDraw(playerid, 175.000, 327.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][3], 18.599, 23.399);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][3], 118298623);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][3], true);

    gPBackgroundTDs[playerid][4] = CreatePlayerTextDraw(playerid, 446.200, 327.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][4], 18.599, 23.399);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][4], 118298623);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][4], true);

    gPBackgroundTDs[playerid][5] = CreatePlayerTextDraw(playerid, 183.699, 122.099, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][5], 272.000, 224.599);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][5], 118298623);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][5], true);

    gPBackgroundTDs[playerid][6] = CreatePlayerTextDraw(playerid, 178.100, 128.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][6], 283.599, 212.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][6], 118298623);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][6], true);

    gPBackgroundTDs[playerid][7] = CreatePlayerTextDraw(playerid, 175.000, 118.199, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][7], 18.599, 23.399);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][7], 168893951);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][7], true);

    gPBackgroundTDs[playerid][8] = CreatePlayerTextDraw(playerid, 175.000, 327.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][8], 18.599, 23.399);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][8], 168893951);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][8], true);

    gPBackgroundTDs[playerid][9] = CreatePlayerTextDraw(playerid, 183.699, 122.099, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][9], 112.099, 224.599);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][9], 168893951);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][9], true);

    gPBackgroundTDs[playerid][10] = CreatePlayerTextDraw(playerid, 178.100, 128.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][10], 103.599, 212.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][10], 168893951);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][10], true);

    gPBackgroundTDs[playerid][11] = CreatePlayerTextDraw(playerid, 185.499, 131.399, "Bancada");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][11], 0.300, 1.250);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][11], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][11], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][11], false);

    gPBackgroundTDs[playerid][12] = CreatePlayerTextDraw(playerid, 185.499, 145.299, "Bem-vindo a mesa de craft aqui, voce podera criar~n~suas armas, drogas, etc.");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][12], 0.119, 0.750);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][12], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][12], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][12], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][12], true);

    gPBackgroundTDs[playerid][13] = CreatePlayerTextDraw(playerid, 185.699, 165.700, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][13], 33.400, 11.199);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][13], 320614655);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][13], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][13], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][13], "Craft_OnClickCategory", "i", eProductCategory_Weapons);

    gPBackgroundTDs[playerid][14] = CreatePlayerTextDraw(playerid, 202.499, 167.299, "ARMAS");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][14], 0.140, 0.780);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][14], -0.300, 25.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][14], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][14], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][14], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][14], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][14], true);

    gPBackgroundTDs[playerid][15] = CreatePlayerTextDraw(playerid, 220.699, 165.700, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][15], 33.400, 11.199);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][15], 320614655);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][15], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][15], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][15], "Craft_OnClickCategory", "i", eProductCategory_Drugs);

    gPBackgroundTDs[playerid][16] = CreatePlayerTextDraw(playerid, 237.499, 167.299, "DROGAS");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][16], 0.140, 0.780);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][16], -0.300, 25.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][16], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][16], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][16], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][16], true);

    gPBackgroundTDs[playerid][17] = CreatePlayerTextDraw(playerid, 255.699, 165.700, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][17], 33.400, 11.199);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][17], 320614655);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][17], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][17], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][17], "Craft_OnClickCategory", "i", _:eProductCategory_Misc);

    gPBackgroundTDs[playerid][18] = CreatePlayerTextDraw(playerid, 272.499, 167.299, "EXTRAS");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][18], 0.140, 0.780);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][18], -0.300, 25.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][18], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][18], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][18], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][18], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][18], true);

    gPBackgroundTDs[playerid][19] = CreatePlayerTextDraw(playerid, 185.699, 322.300, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][19], 103.400, 15.200);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][19], 101257215);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][19], true);

    gPBackgroundTDs[playerid][20] = CreatePlayerTextDraw(playerid, 187.100, 323.700, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][20], 12.199, 12.700);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][20], 320614655);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][20], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][20], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][20], "Craft_OnClickAdvPage", "i", false);

    gPBackgroundTDs[playerid][21] = CreatePlayerTextDraw(playerid, 191.100, 326.000, "<");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][21], 0.150, 0.840);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][21], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][21], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][21], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][21], true);

    gPBackgroundTDs[playerid][22] = CreatePlayerTextDraw(playerid, 275.600, 323.700, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][22], 12.199, 12.700);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][22], 320614655);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][22], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][22], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][22], "Craft_OnClickAdvPage", "i", true);

    gPBackgroundTDs[playerid][23] = CreatePlayerTextDraw(playerid, 280.200, 326.000, ">");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][23], 0.150, 0.840);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][23], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][23], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][23], true);

    gPBackgroundTDs[playerid][24] = CreatePlayerTextDraw(playerid, 237.400, 326.300, "1-?");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][24], 0.150, 0.840);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][24], 0.000, 102.099);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][24], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][24], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][24], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][24], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][24], true);

    gPBackgroundTDs[playerid][25] = CreatePlayerTextDraw(playerid, 305.300, 131.899, "_");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][25], 0.230, 1.250);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][25], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][25], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][25], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][25], true);

    gPBackgroundTDs[playerid][26] = CreatePlayerTextDraw(playerid, 305.800, 143.699, "_");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][26], 0.140, 0.850);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][26], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][26], true);

    gPBackgroundTDs[playerid][27] = CreatePlayerTextDraw(playerid, 348.598, 157.899, "_");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][27], 53.400, 54.200);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][27], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][27], 0);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][27], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][27], false);
    PlayerTextDrawSetPreviewModel(playerid, gPBackgroundTDs[playerid][27], 1578);
    PlayerTextDrawSetPreviewRot(playerid, gPBackgroundTDs[playerid][27], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPBackgroundTDs[playerid][27], 0, 0);

    gPBackgroundTDs[playerid][28] = CreatePlayerTextDraw(playerid, 305.499, 210.200, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][28], 143.300, 28.100);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][28], 101257215);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][28], true);

    gPBackgroundTDs[playerid][29] = CreatePlayerTextDraw(playerid, 310.700, 215.400, "TEMPO NECESSARIO:");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][29], 0.129, 0.710);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][29], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][29], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][29], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][29], true);

    gPBackgroundTDs[playerid][30] = CreatePlayerTextDraw(playerid, 441.800, 215.400, "_");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][30], 0.129, 0.710);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][30], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][30], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][30], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][30], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][30], true);

    gPBackgroundTDs[playerid][31] = CreatePlayerTextDraw(playerid, 310.700, 225.400, "DINHEIRO NECESSARIO:");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][31], 0.129, 0.710);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][31], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][31], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][31], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][31], true);

    gPBackgroundTDs[playerid][32] = CreatePlayerTextDraw(playerid, 441.800, 225.400, "_");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][32], 0.129, 0.710);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][32], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][32], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][32], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][32], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][32], true);

    gPBackgroundTDs[playerid][33] = CreatePlayerTextDraw(playerid, 305.499, 241.099, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][33], 143.300, 17.200);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][33], 101257215);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][33], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][33], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][33], "Craft_OnClickAmount");

    gPBackgroundTDs[playerid][34] = CreatePlayerTextDraw(playerid, 376.799, 245.700, "Quantidade: 1");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][34], 0.140, 0.810);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][34], 0.000, 134.999);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][34], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][34], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][34], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][34], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][34], true);

    gPBackgroundTDs[playerid][35] = CreatePlayerTextDraw(playerid, 305.599, 262.800, "ITENS NECESSARIO:");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][35], 0.129, 0.710);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][35], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][35], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][35], true);

    gPBackgroundTDs[playerid][36] = CreatePlayerTextDraw(playerid, 305.499, 312.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][36], 143.300, 22.900);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][36], 472134399);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][36], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][36], true);

    gPBackgroundTDs[playerid][37] = CreatePlayerTextDraw(playerid, 376.799, 319.700, "FABRICAR");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][37], 0.140, 0.810);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][37], 0.000, 134.999);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][37], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][37], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][37], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][37], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][37], true);

    gPBackgroundTDs[playerid][38] = CreatePlayerTextDraw(playerid, 439.500, 123.999, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][38], 19.299, 23.199);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][38], 101257215);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][38], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][38], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][38], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][38], "Craft_Close");

    gPBackgroundTDs[playerid][39] = CreatePlayerTextDraw(playerid, 449.099, 132.200, "X");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][39], 0.129, 0.680);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][39], 0.000, 134.999);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][39], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][39], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][39], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][39], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][39], true);
}
