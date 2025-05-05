/*---------------------------------------------------------------------------------------------
 *  File: General/Dealership.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxSlotsPerPage 6

static enum {
    kVehicleCategory_Cars,
    kVehicleCategory_Motobikes,
    kVehicleCategory_Helicopters,
}

static const kVehicleCategoryName[][12 + 1] = {
    "Automoveis",
    "Motocicletas",
    "Helicopteros"
};

static enum sProductData {
    sProductData_Model,
    sProductData_PriceMoney,
    sProductData_PriceDiamonds,
    sProductData_Category,
    sProductData_MaxFuel
}

static const kProducts[][sProductData] = {
    {602, 25_000, 5, kVehicleCategory_Cars, 70},
    {496, 32_000, 5, kVehicleCategory_Cars, 60},
    {401, 22_000, 5, kVehicleCategory_Cars, 60},
    {589, 47_000, 5, kVehicleCategory_Cars, 75},
    {419, 19_000, 5, kVehicleCategory_Cars, 50},
    {587, 35_000, 5, kVehicleCategory_Cars, 50},
    {526, 23_000, 5, kVehicleCategory_Cars, 55},
    {545, 50_000, 10, kVehicleCategory_Cars, 75},
    {410, 21_000, 5, kVehicleCategory_Cars, 50},
    {445, 36_000, 5, kVehicleCategory_Cars, 55},
    {507, 43_000, 5, kVehicleCategory_Cars, 65},
    {466, 17_000, 5, kVehicleCategory_Cars, 40},
    {492, 15_000, 5, kVehicleCategory_Cars, 40},
    {551, 19_000, 5, kVehicleCategory_Cars, 45},
    {426, 60_000, 10, kVehicleCategory_Cars, 75},
    {547, 47_000, 5, kVehicleCategory_Cars, 65},
    {405, 50_000, 5, kVehicleCategory_Cars, 65},
    {580, 13_000, 5, kVehicleCategory_Cars, 40},
    {409, 0, 10, kVehicleCategory_Cars, 100}, // Preço "Só por moeda" foi traduzido como 0
    {421, 10_000, 5, kVehicleCategory_Cars, 40},
    {422, 24_000, 5, kVehicleCategory_Cars, 45},
    {482, 19_000, 5, kVehicleCategory_Cars, 55},
    {579, 60_000, 5, kVehicleCategory_Cars, 70},
    {400, 75_000, 5, kVehicleCategory_Cars, 80},
    {489, 33_000, 5, kVehicleCategory_Cars, 65},
    {575, 21_000, 5, kVehicleCategory_Cars, 50},
    {567, 0, 15, kVehicleCategory_Cars, 100}, // "Só por diamantes" traduzido como 0 no preço
    {535, 0, 15, kVehicleCategory_Cars, 100}, // "Só por diamantes" traduzido como 0 no preço
    {412, 33_000, 5, kVehicleCategory_Cars, 70},
    {402, 135_000, 10, kVehicleCategory_Cars, 90},
    {542, 29_000, 7, kVehicleCategory_Cars, 90},
    {603, 165_000, 12, kVehicleCategory_Cars, 90},
    {475, 35_000, 7, kVehicleCategory_Cars, 90},
    {429, 185_000, 12, kVehicleCategory_Cars, 95},
    {541, 210_000, 20, kVehicleCategory_Cars, 100},
    {415, 310_000, 25, kVehicleCategory_Cars, 100},
    {480, 195_000, 10, kVehicleCategory_Cars, 100},
    {562, 170_000, 7, kVehicleCategory_Cars, 100},
    {565, 222_000, 7, kVehicleCategory_Cars, 100},
    {434, 0, 15, kVehicleCategory_Cars, 100}, // "Só por diamantes" traduzido como 0 no preço
    {494, 0, 20, kVehicleCategory_Cars, 100}, // "Só por diamantes" traduzido como 0 no preço
    {411, 1_500_000, 35, kVehicleCategory_Cars, 100},
    {559, 350_000, 12, kVehicleCategory_Cars, 100},
    {561, 88_000, 5, kVehicleCategory_Cars, 100},
    {560, 950_000, 10, kVehicleCategory_Cars, 100},
    {506, 950_000, 15, kVehicleCategory_Cars, 100}, // Preço corrigido para 950.000
    {451, 0, 20, kVehicleCategory_Cars, 100}, // "Só por diamantes" traduzido como 0 no preço
    {558, 115_000, 7, kVehicleCategory_Cars, 90},
    {555, 77_000, 5, kVehicleCategory_Cars, 85},
    {477, 1_100_000, 20, kVehicleCategory_Cars, 100},
    {581, 44_000, 5, kVehicleCategory_Motobikes, 60},
    {462, 7_000, 1, kVehicleCategory_Motobikes, 30},
    {521, 115_000, 7, kVehicleCategory_Motobikes, 75},
    {463, 0, 5, kVehicleCategory_Motobikes, 100}, // "Só por diamantes" traduzido como 0 no preço
    {522, 800_000, 10, kVehicleCategory_Motobikes, 100},
    {461, 95_000, 5, kVehicleCategory_Motobikes, 80}, // Preço corrigido para 95.000
    {468, 32_000, 5, kVehicleCategory_Motobikes, 80},
    {586, 0, 5, kVehicleCategory_Motobikes, 100}, // "Só por diamantes" traduzido como 0 no preço
    {487, 2_500_000, 30, kVehicleCategory_Helicopters, 100}
};

static PlayerText:gPMainTDs[MAX_PLAYERS][56];
static PlayerText:gPSlotsTDs[MAX_PLAYERS][kMaxSlotsPerPage][6];
static gPListElementOffset[MAX_PLAYERS];
static bool:gPCanAdvancePage[MAX_PLAYERS];
static gPVehicleSelected[MAX_PLAYERS];
static gPVehicleColour[MAX_PLAYERS];

static const kPagesCount = (sizeof kProducts + kMaxSlotsPerPage - 1) / kMaxSlotsPerPage;

hook OnCancelDynamicTextDraw(playerid) {
    if (!gPlayers[playerid][sPlayer_IsLogged] || gPMainTDs[playerid][0] == INVALID_PLAYER_TEXT_DRAW)
        return 1;

    Dealership_Close(playerid);

    return 1;
}

hook OnPlayerLogin(playerid) {
    for (new i; i < kMaxSlotsPerPage; ++i)
        gPSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    gPMainTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

Dealership_Open(playerid) {
    CreateTDs(playerid);

    for (new i; i < kMaxSlotsPerPage; ++i)
        gPSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    gPListElementOffset[playerid] = 0;
    gPCanAdvancePage[playerid] = true;

    for (new i; i < sizeof gPMainTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPMainTDs[playerid][i]);

    RenderPage(playerid);
    Dealership_SelectSlot(playerid, 0);

    SelectTextDraw(playerid, 0x0E73FE99);
}

PUBLIC:Dealership_Close(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < kMaxSlotsPerPage; ++i) {
        if (gPSlotsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPSlotsTDs[playerid][i][j]);

        gPSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }

    for (new i; i < sizeof gPMainTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPMainTDs[playerid][i]);

    gPMainTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
}

static RenderPage(playerid) {
    new offset = gPListElementOffset[playerid];
    new count = sizeof kProducts - offset;

    if (count > kMaxSlotsPerPage)
        count = kMaxSlotsPerPage;

    for (new i; i < count; ++i) {
        CreateSlotTDs(playerid, i, offset + i, kProducts[offset + i]);

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][i][j]);
    }

    for (new i = count; i < kMaxSlotsPerPage; ++i) {
        if (gPSlotsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPSlotsTDs[playerid][i][j]);

        gPSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }
}

PUBLIC:Dealership_SelectSlot(playerid, index) {
    gPVehicleSelected[playerid] = index;

    // Set the default colour as white.
    gPVehicleColour[playerid] = 1 | (1 << 16);

    new model = kProducts[index][sProductData_Model];
    new maxFuel = kProducts[index][sProductData_MaxFuel];
    new vel = kVehiclesVelocity[model - 400];

    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][25], kVehiclesName[model - 400]);
    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][30], "%d KMs/h", vel);
    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][34], "%d L", maxFuel);
    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][53], "D$ %d", kProducts[index][sProductData_PriceDiamonds]);

    if (kProducts[index][sProductData_PriceMoney] == 0)
        PlayerTextDrawSetString(playerid, gPMainTDs[playerid][52], "Diamantes");
    else
        PlayerTextDrawSetString(playerid, gPMainTDs[playerid][52], "R$ %s", FormatNumberWithDots(kProducts[index][sProductData_PriceMoney]));

    PlayerTextDrawHide(playerid, gPMainTDs[playerid][29]);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][29], 78.5 * vel / 221, 3.2);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][29]);

    PlayerTextDrawHide(playerid, gPMainTDs[playerid][33]);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][33], 78.5 * maxFuel / 221, 3.2);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][33]);

    PlayerTextDrawHide(playerid, gPMainTDs[playerid][24]);
    PlayerTextDrawSetPreviewModel(playerid, gPMainTDs[playerid][24], model);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPMainTDs[playerid][24], 1, 1);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][24]);
}

PUBLIC:Dealership_SetVehicleCol(playerid, colour1, colour2) {
    PlayerTextDrawHide(playerid, gPMainTDs[playerid][24]);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPMainTDs[playerid][24], colour1, colour2);
    PlayerTextDrawShow(playerid, gPMainTDs[playerid][24]);

    gPVehicleColour[playerid] = colour1 | (colour2 << 16);
}

PUBLIC:Dealership_AdvancePage(playerid, toNext) {
    if (!gPCanAdvancePage[playerid])
        return;

    if (toNext) {
        if (gPListElementOffset[playerid] + kMaxSlotsPerPage < sizeof kProducts)
            gPListElementOffset[playerid] += kMaxSlotsPerPage;
    }
    else {
        if (gPListElementOffset[playerid] - kMaxSlotsPerPage >= 0)
            gPListElementOffset[playerid] -= kMaxSlotsPerPage;
    }

    new page = gPListElementOffset[playerid] / kMaxSlotsPerPage;
    PlayerTextDrawSetPos(playerid, gPMainTDs[playerid][19], 159.199, 185.1 + page * 182.1 / kPagesCount);

    RenderPage(playerid);
}

DIALOG:Dealership_SearchVehicle(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    if (inputtext[0] == EOS) {
        gPListElementOffset[playerid] = 0;
        gPCanAdvancePage[playerid] = true;

        RenderPage(playerid);
        PlayerTextDrawSetString(playerid, gPMainTDs[playerid][13], "Pesquisar veiculo...");

        return 1;
    }

    gPListElementOffset[playerid] = 0;
    gPCanAdvancePage[playerid] = false;
    PlayerTextDrawSetPos(playerid, gPMainTDs[playerid][19], 159.199, 185.1);

    new count;
    new model;

    if (!sscanf(inputtext, "d", model)) {
        for (new i; i < sizeof kProducts; ++i) {
            if (kProducts[i][sProductData_Model] != model)
                continue;

            CreateSlotTDs(playerid, count++, i, kProducts[i]);
            break;
        }
    }
    else {
        for (new i; i < sizeof kProducts; ++i) {
            if (JaroWinkler_CalcDistance(kVehiclesName[kProducts[i][sProductData_Model] - 400], inputtext) > 0.5)
                continue;

            CreateSlotTDs(playerid, count++, i, kProducts[i]);

            if (count >= kMaxSlotsPerPage)
                break;
        }
    }

    for (new i = count; i < kMaxSlotsPerPage; ++i) {
        if (gPSlotsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPSlotsTDs[playerid][i][j]);

        gPSlotsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }

    PlayerTextDrawSetString(playerid, gPMainTDs[playerid][13], inputtext);

    return 1;
}

PUBLIC:Dealership_SearchVehicle(playerid) {
    DialogShow(playerid, Dealership_SearchVehicle, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Pesquisar", "Digite o nome ou ID do veiculo que você deseja pesquisar:", "Pesquisar", "Fechar");
}

static OnVehicleLoaded(playerid, vehicleid) {
    if (vehicleid == INVALID_VEHICLE_ID) {
        // Notification_Show(playerid, eNotificationKind_Error, "NAO FOI POSSIVEL CARREGAR O VEICULO");
        return;
    }

    gVehicles[vehicleid][sVehicle_OwnerID] = playerid;
    gPlayers[playerid][sPlayer_VehiclesSpawnedCount] += 1;

    SetVehicleParamsForPlayer(vehicleid, playerid, false, true);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    DisableRemoteVehicleCollsTime(playerid, 30_000);
    Notification_Show(playerid, eNotificationKind_Info, "COLISAO COM OUTROS VEICULOS DESATIVADA POR 30 SEGUNDOS");
}

static OnVehicleCreated(vehicleDBID, playerid) {
    static tmp;
    new Float:x, Float:y, Float:z;

    if (tmp == 0) {
        tmp = 1;

        x = 1343.0;
        y = -1790.0;
        z = 18.95;
    }
    else {
        tmp = 0;

        x = 1350.0;
        y = -1790.0;
        z = 18.95;
    }

    gPlayers[playerid][sPlayer_VehicleCount] += 1;
    Vehicle_LoadFromDB(__addressof(OnVehicleLoaded), playerid, vehicleDBID, x, y, z, 360.0);
}

DIALOG:Dealership_PaymentMethod(playerid, response, listitem, const inputtext[]) {
    if (!response)
        return 1;

    new productIdx = gPVehicleSelected[playerid];

    if (listitem == 1) {
        if (gPlayers[playerid][sPlayer_Money] < kProducts[productIdx][sProductData_PriceMoney])
            return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DINEHIRO SUFICIENTE");
    
        GivePlayerMoney(playerid, -kProducts[productIdx][sProductData_PriceMoney]);
    }
    else {
        if (gPlayers[playerid][sPlayer_Diamonds] < kProducts[productIdx][sProductData_PriceDiamonds])
            return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DIAMANTES SUFICIENTE");

        Player_GiveDiamonds(playerid, -kProducts[productIdx][sProductData_PriceDiamonds]);
    }

    new colour1 = gPVehicleColour[playerid] & 0xFFFF;
    new colour2 = (gPVehicleColour[playerid] >> 16) & 0xFFFF;

    Vehicle_CreateOnlyInDB(
        __addressof(OnVehicleCreated),
        playerid,
        gPlayers[playerid][sPlayer_CharDBID],
        kProducts[productIdx][sProductData_Model],
        kProducts[productIdx][sProductData_MaxFuel],
        colour1, colour2
    );

    Dealership_Close(playerid);
    Notification_Show(playerid, eNotificationKind_Success, "VEICULO COMPRADO. PARABENS!");

    return 1;
}

PUBLIC:Dealership_BuyVehicle(playerid) {
    if (gPlayers[playerid][sPlayer_VehicleCount] >= kPlayer_MaxPersonalVehs)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE ATINGIU O LIMITE DE VEICULOS PARA JOGADORES NAO VIP");

    new productIdx = gPVehicleSelected[playerid];

    if (kProducts[productIdx][sProductData_PriceMoney] < 1)
        return calldialog::Dealership_PaymentMethod(playerid, 1, 0, "");

    DialogShow(playerid, Dealership_PaymentMethod, DIALOG_STYLE_LIST, 2, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Metodo de pagamento", "Diamantes\nDinheiro", "Confirmar", "Fechar");

    return 1;
}

static OnPlayerApproachIntbl(playerid, vehicleid) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    Interactable_AddToMenu(playerid, true, "Concessionaria", __addressof(Dealership_Open), 0);
}

static CreateSlotTDs(playerid, slotID, productIdx, const data[sProductData]) {
    assert slotID < kMaxSlotsPerPage;

    if (gPSlotsTDs[playerid][slotID][0] != INVALID_PLAYER_TEXT_DRAW) {
        PlayerTextDrawSetString(playerid, gPSlotsTDs[playerid][slotID][2], kVehiclesName[data[sProductData_Model] - 400]);
        PlayerTextDrawSetString(playerid, gPSlotsTDs[playerid][slotID][3], "Categoria: %s", kVehicleCategoryName[data[sProductData_Category]]);
        PlayerTextDrawSetString(playerid, gPSlotsTDs[playerid][slotID][5], "D$ %d", data[sProductData_PriceDiamonds]);

        if (data[sProductData_PriceMoney] == 0)
            PlayerTextDrawSetString(playerid, gPSlotsTDs[playerid][slotID][4], "Diamantes");
        else
            PlayerTextDrawSetString(playerid, gPSlotsTDs[playerid][slotID][4], "R$ %s", FormatNumberWithDots(data[sProductData_PriceMoney]));

        PlayerTextDrawSetClick(playerid, gPSlotsTDs[playerid][slotID][0], "Dealership_SelectSlot", "i", productIdx);

        return;
    }

    gPSlotsTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, 169.499, 185.100 + slotID * 30.0, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPSlotsTDs[playerid][slotID][0], 90.300, 28.299);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][0], 724315647);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetSelectable(playerid, gPSlotsTDs[playerid][slotID][0], true);
    PlayerTextDrawSetClick(playerid, gPSlotsTDs[playerid][slotID][0], "Dealership_SelectSlot", "i", productIdx);

    gPSlotsTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, 170.299, 186.200 + slotID * 30.0, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPSlotsTDs[playerid][slotID][1], 88.700, 26.099);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][1], 421141503);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][1], 255);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][1], true);

    gPSlotsTDs[playerid][slotID][2] = CreatePlayerTextDraw(playerid, 174.499, 190.600 + slotID * 30.0, kVehiclesName[data[sProductData_Model] - 400]);
    PlayerTextDrawLetterSize(playerid, gPSlotsTDs[playerid][slotID][2], 0.170, 0.970);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][2], -1);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][2], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][2], 150);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][2], true);

    gPSlotsTDs[playerid][slotID][3] = CreatePlayerTextDraw(playerid, 174.499, 199.300 + slotID * 30.0, "Categoria: %s", kVehicleCategoryName[data[sProductData_Category]]);
    PlayerTextDrawLetterSize(playerid, gPSlotsTDs[playerid][slotID][3], 0.119, 0.770);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][3], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][3], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][3], 150);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][3], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][3], true);

    if (data[sProductData_PriceMoney] == 0)
        gPSlotsTDs[playerid][slotID][4] = CreatePlayerTextDraw(playerid, 253.099, 191.600 + slotID * 30.0, "Diamantes");
    else
        gPSlotsTDs[playerid][slotID][4] = CreatePlayerTextDraw(playerid, 253.099, 191.600 + slotID * 30.0, "R$ %s", FormatNumberWithDots(data[sProductData_PriceMoney]));

    PlayerTextDrawLetterSize(playerid, gPSlotsTDs[playerid][slotID][4], 0.129, 0.830);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][4], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][4], -1);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][4], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][4], 150);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][4], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][4], true);

    gPSlotsTDs[playerid][slotID][5] = CreatePlayerTextDraw(playerid, 253.099, 199.500 + slotID * 30.0, "D$ %d", data[sProductData_PriceDiamonds]);
    PlayerTextDrawLetterSize(playerid, gPSlotsTDs[playerid][slotID][5], 0.129, 0.830);
    PlayerTextDrawAlignment(playerid, gPSlotsTDs[playerid][slotID][5], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][5], 242482943);
    PlayerTextDrawSetShadow(playerid, gPSlotsTDs[playerid][slotID][5], 0);
    PlayerTextDrawSetOutline(playerid, gPSlotsTDs[playerid][slotID][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPSlotsTDs[playerid][slotID][5], 150);
    PlayerTextDrawFont(playerid, gPSlotsTDs[playerid][slotID][5], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPSlotsTDs[playerid][slotID][5], true);
}

static CreateTDs(playerid) {
    gPMainTDs[playerid][0] = CreatePlayerTextDraw(playerid, -12.000, -10.000, "_");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][0], 0.300, 56.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][0], -1);
    PlayerTextDrawUseBox(playerid, gPMainTDs[playerid][0], true);
    PlayerTextDrawBoxColour(playerid, gPMainTDs[playerid][0], 454761407);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][0], 1);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][0], true);

    gPMainTDs[playerid][1] = CreatePlayerTextDraw(playerid, 154.700, 128.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][1], 317.700, 242.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][1], 252711423);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][1], true);

    gPMainTDs[playerid][2] = CreatePlayerTextDraw(playerid, 144.699, 116.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][2], 21.800, 26.300);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][2], 252711423);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][2], true);

    gPMainTDs[playerid][3] = CreatePlayerTextDraw(playerid, 461.199, 116.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][3], 21.800, 26.300);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][3], 252711423);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][3], true);

    gPMainTDs[playerid][4] = CreatePlayerTextDraw(playerid, 144.699, 356.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][4], 21.800, 26.300);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][4], 252711423);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][4], true);

    gPMainTDs[playerid][5] = CreatePlayerTextDraw(playerid, 461.199, 356.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][5], 21.800, 26.300);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][5], 252711423);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][5], true);

    gPMainTDs[playerid][6] = CreatePlayerTextDraw(playerid, 154.700, 120.399, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][6], 317.700, 257.598);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][6], 252711423);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][6], true);

    gPMainTDs[playerid][7] = CreatePlayerTextDraw(playerid, 148.400, 128.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][7], 331.000, 240.899);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][7], 252711423);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][7], true);

    gPMainTDs[playerid][8] = CreatePlayerTextDraw(playerid, 159.599, 130.000, "CONCESSIONARIA");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][8], 0.280, 1.440);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][8], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][8], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][8], true);

    gPMainTDs[playerid][9] = CreatePlayerTextDraw(playerid, 159.599, 143.000, "WINS ROLEPLAY");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][9], 0.160, 0.780);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][9], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][9], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][9], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][9], true);

    gPMainTDs[playerid][10] = CreatePlayerTextDraw(playerid, 165.899, 159.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][10], 295.899, 16.799);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][10], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][10], true);

    gPMainTDs[playerid][11] = CreatePlayerTextDraw(playerid, 154.100, 154.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][11], 23.999, 25.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][11], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][11], true);

    gPMainTDs[playerid][12] = CreatePlayerTextDraw(playerid, 447.900, 154.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][12], 23.999, 25.599);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][12], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][12], true);

    gPMainTDs[playerid][13] = CreatePlayerTextDraw(playerid, 167.200, 163.400, "Pesquisar veiculo...");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][13], 0.140, 0.810);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][13], 310.500, 7.099);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][13], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][13], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][13], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][13], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][13], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][13], "Dealership_SearchVehicle");

    gPMainTDs[playerid][14] = CreatePlayerTextDraw(playerid, 453.800, 161.799, "O");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][14], 0.210, 0.870);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][14], 310.500, 7.099);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][14], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][14], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][14], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][14], true);

    gPMainTDs[playerid][15] = CreatePlayerTextDraw(playerid, 453.300, 166.400, "/");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][15], 0.240, 0.550);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][15], 310.500, 7.099);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][15], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][15], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][15], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][15], true);

    gPMainTDs[playerid][16] = CreatePlayerTextDraw(playerid, 455.800, 123.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][16], 19.800, 23.100);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][16], 454761471);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][16], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][16], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][16], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][16], "Dealership_Close");

    gPMainTDs[playerid][17] = CreatePlayerTextDraw(playerid, 465.700, 131.900, "X");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][17], 0.170, 0.720);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][17], 310.500, 7.099);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][17], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][17], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][17], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][17], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][17], true);

    gPMainTDs[playerid][18] = CreatePlayerTextDraw(playerid, 159.199, 185.100, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][18], 4.299, 182.100);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][18], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][18], true);

    gPMainTDs[playerid][19] = CreatePlayerTextDraw(playerid, 159.199, 185.100, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][19], 4.299, 182.100 / kPagesCount);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][19], 724315647);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][19], true);

    gPMainTDs[playerid][20] = CreatePlayerTextDraw(playerid, 260.700, 181.900, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][20], 15.700, 18.800);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][20], 724315647);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][20], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][20], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][20], "Dealership_AdvancePage", "i", 0);

    gPMainTDs[playerid][21] = CreatePlayerTextDraw(playerid, 266.200, 193.800, "V");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][21], 0.200, -0.579);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][21], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][21], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][21], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][21], true);

    gPMainTDs[playerid][22] = CreatePlayerTextDraw(playerid, 260.700, 350.900, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][22], 15.700, 18.800);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][22], 724315647);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][22], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][22], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][22], "Dealership_AdvancePage", "i", 1);

    gPMainTDs[playerid][23] = CreatePlayerTextDraw(playerid, 266.200, 357.900, "V");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][23], 0.200, 0.569);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][23], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][23], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][23], true);

    gPMainTDs[playerid][24] = CreatePlayerTextDraw(playerid, 248.600, 181.300, "_");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][24], 138.999, 164.900);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][24], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][24], 0);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][24], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][24], false);
    PlayerTextDrawSetPreviewModel(playerid, gPMainTDs[playerid][24], kModelNone);
    PlayerTextDrawSetPreviewRot(playerid, gPMainTDs[playerid][24], 0.000, 0.000, 50.299, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPMainTDs[playerid][24], 1, 0);

    gPMainTDs[playerid][25] = CreatePlayerTextDraw(playerid, 389.599, 193.000, "_");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][25], 0.280, 1.440);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][25], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][25], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][25], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][25], true);

    gPMainTDs[playerid][26] = CreatePlayerTextDraw(playerid, 389.599, 207.799, "Informacoes");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][26], 0.129, 0.850);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][26], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][26], true);

    gPMainTDs[playerid][27] = CreatePlayerTextDraw(playerid, 389.599, 221.899, "Velocidade:");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][27], 0.129, 0.770);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][27], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][27], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][27], true);

    gPMainTDs[playerid][28] = CreatePlayerTextDraw(playerid, 389.499, 232.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][28], 78.499, 3.199);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][28], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][28], true);

    gPMainTDs[playerid][29] = CreatePlayerTextDraw(playerid, 389.499, 232.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][29], 40.399, 3.199);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][29], 242482943);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][29], true);

    gPMainTDs[playerid][30] = CreatePlayerTextDraw(playerid, 466.900, 221.899, "_");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][30], 0.129, 0.770);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][30], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][30], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][30], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][30], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][30], true);

    gPMainTDs[playerid][31] = CreatePlayerTextDraw(playerid, 389.599, 241.899, "Combustivel:");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][31], 0.129, 0.770);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][31], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][31], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][31], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][31], true);

    gPMainTDs[playerid][32] = CreatePlayerTextDraw(playerid, 389.499, 252.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][32], 78.499, 3.199);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][32], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][32], true);

    gPMainTDs[playerid][33] = CreatePlayerTextDraw(playerid, 389.499, 252.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][33], 40.399, 3.199);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][33], 242482943);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][33], true);

    gPMainTDs[playerid][34] = CreatePlayerTextDraw(playerid, 466.900, 241.899, "_");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][34], 0.129, 0.770);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][34], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][34], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][34], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][34], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][34], true);

    gPMainTDs[playerid][35] = CreatePlayerTextDraw(playerid, 389.599, 260.899, "Cores:");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][35], 0.129, 0.850);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][35], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][35], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][35], true);

    gPMainTDs[playerid][36] = CreatePlayerTextDraw(playerid, 385.900, 268.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][36], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][36], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][36], true);

    gPMainTDs[playerid][37] = CreatePlayerTextDraw(playerid, 390.000, 273.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][37], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][37], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][37], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][37], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][37], "Dealership_SetVehicleCol", "ii", 1, 1);

    gPMainTDs[playerid][38] = CreatePlayerTextDraw(playerid, 401.900, 268.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][38], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][38], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][38], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][38], true);

    gPMainTDs[playerid][39] = CreatePlayerTextDraw(playerid, 406.000, 273.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][39], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][39], 852308735);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][39], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][39], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][39], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][39], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][39], "Dealership_SetVehicleCol", "ii", 128, 128);

    gPMainTDs[playerid][40] = CreatePlayerTextDraw(playerid, 418.900, 268.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][40], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][40], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][40], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][40], true);

    gPMainTDs[playerid][41] = CreatePlayerTextDraw(playerid, 423.000, 273.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][41], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][41], -16776961);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][41], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][41], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][41], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][41], "Dealership_SetVehicleCol", "ii", 3, 3);

    gPMainTDs[playerid][42] = CreatePlayerTextDraw(playerid, 435.900, 268.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][42], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][42], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][42], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][42], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][42], true);

    gPMainTDs[playerid][43] = CreatePlayerTextDraw(playerid, 440.000, 273.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][43], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][43], -2686721);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][43], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][43], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][43], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][43], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][43], "Dealership_SetVehicleCol", "ii", 6, 6);

    gPMainTDs[playerid][44] = CreatePlayerTextDraw(playerid, 452.900, 268.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][44], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][44], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][44], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][44], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][44], true);

    gPMainTDs[playerid][45] = CreatePlayerTextDraw(playerid, 457.000, 273.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][45], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][45], 512819199);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][45], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][45], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][45], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][45], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][45], "Dealership_SetVehicleCol", "ii", 2, 2);

    gPMainTDs[playerid][46] = CreatePlayerTextDraw(playerid, 385.900, 288.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][46], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][46], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][46], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][46], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][46], true);

    gPMainTDs[playerid][47] = CreatePlayerTextDraw(playerid, 390.000, 293.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][47], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][47], 255);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][47], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][47], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][47], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][47], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][47], "Dealership_SetVehicleCol", "ii", 0, 0);

    gPMainTDs[playerid][48] = CreatePlayerTextDraw(playerid, 401.900, 288.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][48], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][48], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][48], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][48], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][48], true);

    gPMainTDs[playerid][49] = CreatePlayerTextDraw(playerid, 406.000, 293.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][49], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][49], 2070474495);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][49], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][49], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][49], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][49], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][49], "Dealership_SetVehicleCol", "ii", 167, 167);

    gPMainTDs[playerid][50] = CreatePlayerTextDraw(playerid, 418.900, 288.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][50], 20.200, 24.600);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][50], 421141503);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][50], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][50], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][50], true);

    gPMainTDs[playerid][51] = CreatePlayerTextDraw(playerid, 423.000, 293.500, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][51], 11.999, 14.500);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][51], -9849601);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][51], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][51], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][51], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][51], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][51], "Dealership_SetVehicleCol", "ii", 232, 232);

    gPMainTDs[playerid][52] = CreatePlayerTextDraw(playerid, 389.599, 316.199, "R$ 15.000,00");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][52], 0.170, 0.870);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][52], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][52], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][52], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][52], true);

    gPMainTDs[playerid][53] = CreatePlayerTextDraw(playerid, 389.599, 325.399, "D$ 10");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][53], 0.170, 0.870);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][53], 242482943);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][53], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][53], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][53], true);

    gPMainTDs[playerid][54] = CreatePlayerTextDraw(playerid, 389.499, 344.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][54], 78.099, 20.499);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][54], 242482943);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][54], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][54], 255);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][54], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][54], true);
    PlayerTextDrawSetSelectable(playerid, gPMainTDs[playerid][54], true);
    PlayerTextDrawSetClick(playerid, gPMainTDs[playerid][54], "Dealership_BuyVehicle");

    gPMainTDs[playerid][55] = CreatePlayerTextDraw(playerid, 428.600, 350.799, "ADQUIRIR");
    PlayerTextDrawLetterSize(playerid, gPMainTDs[playerid][55], 0.140, 0.750);
    PlayerTextDrawTextSize(playerid, gPMainTDs[playerid][55], -2.099, 68.099);
    PlayerTextDrawAlignment(playerid, gPMainTDs[playerid][55], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPMainTDs[playerid][55], -1);
    PlayerTextDrawSetShadow(playerid, gPMainTDs[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, gPMainTDs[playerid][55], 0);
    PlayerTextDrawBackgroundColour(playerid, gPMainTDs[playerid][55], 150);
    PlayerTextDrawFont(playerid, gPMainTDs[playerid][55], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPMainTDs[playerid][55], true);
}

hook OnGameModeInit() {
    CreateDynamicActor(147, 1365.7, -1811.7, 13.7, 270.0);

    new intblLabel = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} para abrir o menu",
        COLOUR_WHITE,
        1368.2, -1811.7, 13.7,
        8.0,
        .worldid = 0
    );

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, intblLabel, 0);
}

#undef kMaxSlotsPerPage
