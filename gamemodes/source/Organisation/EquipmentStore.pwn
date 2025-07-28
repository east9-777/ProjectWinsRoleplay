/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static enum sProduct {
    sProduct_Item,
    sProduct_Price
}

static const kProducts[5][sProduct] = {
    { Item_Create(eItemClassID_Weapon, WEAPON_DEAGLE), 1_000 },
    { Item_Create(eItemClassID_Weapon, WEAPON_TEC9), 2_500 },
    { Item_Create(eItemClassID_Weapon, WEAPON_M4), 5_000 },
    { Item_Create(eItemClassID_Weapon, WEAPON_SNIPER), 4_500 },
    { Item_Create(eItemClassID_Weapon, WEAPON_MINIGUN), 15_500 }
};

static const kCategories[3][2] = {
    { 0, 5 },
    { 0, 0 },
    { 0, 0 }
};

#define kMaxRows 4
#define kMaxProductsInCart 8

static PlayerText:gPBaseTDs[MAX_PLAYERS][58];
static PlayerText:gPRowsTDs[MAX_PLAYERS][kMaxRows][13];

static gOrganisationsIsSomeoneBuying[kOrganisation_MaxCount];

static gPOrgID[MAX_PLAYERS];
static gPProductsInCart[MAX_PLAYERS][kMaxProductsInCart][2];
static gPProductsInCartCount[MAX_PLAYERS];
static gPTotalPrice[MAX_PLAYERS];
static gPCurrentCategory[MAX_PLAYERS];
static gPCurrentCategoryPage[MAX_PLAYERS];
static gPSelectedRow[MAX_PLAYERS];
static gPSelectedIndexCart[MAX_PLAYERS];
static gPSelectedProductID[MAX_PLAYERS];

// TODO:
// CMD:ce(playerid, params[]) {
//     new orgID;

//     if (sscanf(params, "i", orgID))
//         return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /ce [ID da Organização]");

//     if (orgID < 0 || orgID >= kOrganisation_MaxCount || !gOrganisations[orgID][sOrganisation_IsActive])
//         return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} ID da organização invalido");

//     EquipmentStore_Open(playerid, orgID);

//     return 1;
// }

hook OnPlayerCharLoaded(playerid) {
    gPBaseTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPBaseTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        EquipmentStore_Close(playerid);

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (gPBaseTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        EquipmentStore_Close(playerid);

    return 1;
}

EquipmentStore_Open(playerid, orgID) {
    if (gOrganisationsIsSomeoneBuying[orgID]) {
        Notification_Show(playerid, eNotificationKind_Error, "APENAS UM JOGADOR POR VEZ PODE COMPRAR EQUIPAMENTOS");
        return 0;
    }

    gPOrgID[playerid] = orgID;
    gPProductsInCartCount[playerid] = 0;
    gPTotalPrice[playerid] = 0;
    gPCurrentCategory[playerid] = 0;
    gPCurrentCategoryPage[playerid] = 0;
    gPSelectedRow[playerid] = -1;
    gPSelectedIndexCart[playerid] = -1;
    gPSelectedProductID[playerid] = -1;

    for (new i; i < kMaxProductsInCart; ++i) {
        gPProductsInCart[playerid][i][0] = -1;
        gPProductsInCart[playerid][i][1] = 0;
    }

    for (new i; i < sizeof gPRowsTDs[]; ++i)
        gPRowsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;

    PlayerHud_Hide(playerid);
    CreateBaseTDs(playerid);

    for (new i; i < sizeof gPBaseTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPBaseTDs[playerid][i]);

    RenderPage(playerid);

    SelectTextDraw(playerid, 0);

    return 1;
}

PUBLIC:EquipmentStore_Close(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPRowsTDs[]; ++i) {
        if (gPRowsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPRowsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPRowsTDs[playerid][i][j]);
    }

    for (new i; i < sizeof gPBaseTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPBaseTDs[playerid][i]);

    PlayerHud_Show(playerid);

    gOrganisationsIsSomeoneBuying[gPOrgID[playerid]] = false;
}

static RenderPage(playerid) {
    new category = gPCurrentCategory[playerid];
    new page = gPCurrentCategoryPage[playerid];

    for (new i; i < sizeof gPRowsTDs[]; ++i) {
        if (gPRowsTDs[playerid][i][0] == INVALID_PLAYER_TEXT_DRAW)
            continue;

        for (new j; j < sizeof gPRowsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPRowsTDs[playerid][i][j]);

        gPRowsTDs[playerid][i][0] = INVALID_PLAYER_TEXT_DRAW;
    }

    new productsCount = kCategories[category][1];
    new productID = kCategories[category][0] + page * kMaxRows;

    for (new row; row < kMaxRows && productID < productsCount; ++row, ++productID) {
        new indexCart = -1;

        for (new j; j < sizeof gPProductsInCart[]; ++j) {
            if (gPProductsInCart[playerid][j][0] == productID) {
                indexCart = j;
                break;
            }
        }

        CreateRowTDs(playerid, row, productID, kProducts[productID][sProduct_Item], kProducts[productID][sProduct_Price], indexCart);

        for (new j; j < sizeof gPRowsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPRowsTDs[playerid][row][j]);
    }

    gPSelectedRow[playerid] = -1;

    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][34], "%d/%d", page + 1, (productsCount + kMaxRows - 1) / kMaxRows);
    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][38], "Quantidade");
}

PUBLIC:EquipmentStore_SetCategory(playerid, newCategory) {
    static const kCategoryDiscTDsIndices[3][3] = {
        { 13, 14, 15 },
        { 18, 19, 20 },
        { 23, 24, 25 }
    };

    new category = gPCurrentCategory[playerid];

    for (new i; i < sizeof kCategoryDiscTDsIndices[]; ++i) {
        new tdIndex = kCategoryDiscTDsIndices[category][i];

        PlayerTextDrawHide(playerid, gPBaseTDs[playerid][tdIndex]);
        PlayerTextDrawColour(playerid, gPBaseTDs[playerid][tdIndex], 50860287);
        PlayerTextDrawShow(playerid, gPBaseTDs[playerid][tdIndex]);
    }

    for (new i; i < sizeof kCategoryDiscTDsIndices[]; ++i) {
        new tdIndex = kCategoryDiscTDsIndices[newCategory][i];

        PlayerTextDrawHide(playerid, gPBaseTDs[playerid][tdIndex]);
        PlayerTextDrawColour(playerid, gPBaseTDs[playerid][tdIndex], 242482943);
        PlayerTextDrawShow(playerid, gPBaseTDs[playerid][tdIndex]);
    }

    gPCurrentCategory[playerid] = newCategory;
    gPCurrentCategoryPage[playerid] = 0;

    RenderPage(playerid);
}

PUBLIC:EquipmentStore_MakeThePurchase(playerid) {
    if (gPProductsInCartCount[playerid] < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO SELECIONOU NENHUM PRODUTO");

    if (gPlayers[playerid][sPlayer_Money] < gPTotalPrice[playerid])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DINEHIRO SUFICIENTE");

    GivePlayerMoney(playerid, -gPTotalPrice[playerid]);

    new orgID = gPOrgID[playerid];
    new productID;

    for (new i; i < sizeof gPProductsInCart[]; ++i) {
        productID = gPProductsInCart[playerid][i][0];

        if (productID == -1)
            continue;

        for (new j; j < kOrganisation_MaxEquipments; ++j) {
            if (gOrganisationsEquipment[orgID][j][0] != kItem_None) {
                if (gOrganisationsEquipment[orgID][j][0] != kProducts[productID][sProduct_Item])
                    continue;
            }

            gOrganisationsEquipment[orgID][j][0] = kProducts[productID][sProduct_Item];
            gOrganisationsEquipment[orgID][j][1] += gPProductsInCart[playerid][i][1];

            gPProductsInCart[playerid][i][0] = -1;
            gPProductsInCart[playerid][i][1] = 0;

            break;
        }
    }

    EquipmentStore_Close(playerid);
    return Notification_Show(playerid, eNotificationKind_Success, "ITENS ADICIONADOS AO BAU DA CORPORACAO");
}

PUBLIC:EquipmentStore_AdvancePage(playerid, bool:forward_) {
    new category = gPCurrentCategory[playerid];
    new pagesCount = (kCategories[category][1] + kMaxRows - 1) / kMaxRows;

    if (forward_) {
        gPCurrentCategoryPage[playerid] += 1;

        if (gPCurrentCategoryPage[playerid] >= pagesCount)
            gPCurrentCategoryPage[playerid] = 0;
    }
    else {
        gPCurrentCategoryPage[playerid] -= 1;

        if (gPCurrentCategoryPage[playerid] < 0)
            gPCurrentCategoryPage[playerid] = pagesCount - 1;
    }

    RenderPage(playerid);
}

PUBLIC:EquipmentStore_SelectProduct(playerid, row, productID, indexCart) {
    if (gPSelectedRow[playerid] != -1)
        UpdateRowStateSelect(playerid, gPSelectedRow[playerid], false);

    gPSelectedRow[playerid] = row;
    gPSelectedIndexCart[playerid] = indexCart;
    gPSelectedProductID[playerid] = productID;

    UpdateRowStateSelect(playerid, row, true);

    if (indexCart != -1)
        PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][38], FormatNumberWithDots(gPProductsInCart[playerid][indexCart][1]));
    else
        PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][38], "Quantidade");
}

DIALOG:EquipmentStore_SetAmount(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new amount;

    if (sscanf(inputtext, "i", amount) || amount < 0 || amount > 2_500)
        return Notification_Show(playerid, eNotificationKind_Error, "O VALOR DEVE ESTAR ENTRE 1 E 2.500");

    new row = gPSelectedRow[playerid];
    new indexCart = gPSelectedIndexCart[playerid];
    new productID = gPSelectedProductID[playerid];

    // Safety check.
    if (row == -1 || indexCart == -1 || productID == -1)
        return 1;

    gPTotalPrice[playerid] -= kProducts[productID][sProduct_Price] * gPProductsInCart[playerid][indexCart][1];
    gPTotalPrice[playerid] += kProducts[productID][sProduct_Price] * amount;

    gPProductsInCart[playerid][indexCart][0] = productID;
    gPProductsInCart[playerid][indexCart][1] = amount;

    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][38], FormatNumberWithDots(amount));
    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][57], "R$ %s", FormatNumberWithDots(gPTotalPrice[playerid]));

    UpdateRowStateCommon(playerid, row, productID, indexCart);

    return 1;
}

PUBLIC:EquipmentStore_SetAmount(playerid) {
    if (gPSelectedRow[playerid] != -1)
        EquipmentStore_AddToCart(playerid, gPSelectedRow[playerid], gPSelectedProductID[playerid], gPSelectedIndexCart[playerid]);
    else
        DialogShow(playerid, EquipmentStore_SetAmount, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Quantidade", "Digite a quantidade que você deseja comprar deste produto:", "Ok", "Cancelar");
}

DIALOG:EquipmentStore_AddToCart(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new amount;

    if (sscanf(inputtext, "i", amount) || amount < 0 || amount > 2_500)
        return Notification_Show(playerid, eNotificationKind_Error, "O VALOR DEVE ESTAR ENTRE 1 E 2.500");

    new row = gPSelectedRow[playerid];
    new indexCart = gPSelectedIndexCart[playerid];
    new productID = gPSelectedProductID[playerid];

    // Safety check.
    if (row == -1 || indexCart == -1 || productID == -1)
        return 1;

    gPTotalPrice[playerid] += kProducts[productID][sProduct_Price] * amount;

    gPProductsInCart[playerid][indexCart][0] = productID;
    gPProductsInCart[playerid][indexCart][1] = amount;

    gPProductsInCartCount[playerid] += 1;

    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][38], FormatNumberWithDots(amount));
    PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][57], "R$ %s", FormatNumberWithDots(gPTotalPrice[playerid]));

    UpdateRowStateCommon(playerid, row, productID, indexCart);

    return Notification_Show(playerid, eNotificationKind_Success, "PRODUTO ADICIONADO AO CARRINHO DE COMPRAS");
}

PUBLIC:EquipmentStore_AddToCart(playerid, row, productID, indexCart) {
    if (gPSelectedRow[playerid] != row)
        EquipmentStore_SelectProduct(playerid, row, productID, indexCart);

    if (indexCart != -1) {
        gPTotalPrice[playerid] -= kProducts[productID][sProduct_Price] * gPProductsInCart[playerid][indexCart][1];

        gPProductsInCart[playerid][indexCart][0] = -1;
        gPProductsInCart[playerid][indexCart][1] = 0;

        UpdateRowStateCommon(playerid, row, productID, -1);
        PlayerTextDrawSetString(playerid, gPBaseTDs[playerid][57], "R$ %s", FormatNumberWithDots(gPTotalPrice[playerid]));

        return Notification_Show(playerid, eNotificationKind_Success, "PRODUTO REMOVIDO DO CARRINHO");
    }

    new orgID = gPOrgID[playerid];

    if (gOrganisationsEquipmentCount[orgID] + gPProductsInCartCount[playerid] >= kOrganisation_MaxEquipments)
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Não é possivel adicionar mais produtos ao carrinho, o bau da corporação atingiria seu limite.");

    for (indexCart = 0; indexCart < sizeof gPProductsInCart[]; ++indexCart) {
        if (gPProductsInCart[playerid][indexCart][0] == -1)
            break;
    }

    if (indexCart == sizeof gPProductsInCart[])
        return Notification_Show(playerid, eNotificationKind_Error, "SEU CARRINHO DE COMPRAS ESTA CHEIO");

    gPSelectedIndexCart[playerid] = indexCart;

    DialogShow(playerid, EquipmentStore_AddToCart, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Comprar Equipamento", "Digite a quantidade que você deseja comprar deste produto:", "Ok", "Cancelar");

    return 1;
}

#undef kMaxRows
#undef kMaxProductsInCart

static UpdateRowStateCommon(playerid, row, productID, indexCart) {
    PlayerTextDrawSetClick(playerid, gPRowsTDs[playerid][row][5], "EquipmentStore_SelectProduct", "iii", row, productID, indexCart);
    PlayerTextDrawSetClick(playerid, gPRowsTDs[playerid][row][11], "EquipmentStore_AddToCart", "iii", row, productID, indexCart);

    PlayerTextDrawHide(playerid, gPRowsTDs[playerid][row][12]);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][12], indexCart != -1 ? COLOUR_WINS : 1769375999);
    PlayerTextDrawShow(playerid, gPRowsTDs[playerid][row][12]);
}

static UpdateRowStateSelect(playerid, row, isSelected) {
    new colour = isSelected ? 0x283B58FF : 0x131C2AFF;

    for (new i; i < sizeof gPRowsTDs[][]; ++i)
        PlayerTextDrawHide(playerid, gPRowsTDs[playerid][row][i]);

    for (new i = 1; i < 7; ++i)
        PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][i], colour);

    for (new i; i < sizeof gPRowsTDs[][]; ++i)
        PlayerTextDrawShow(playerid, gPRowsTDs[playerid][row][i]);
}

static CreateRowTDs(playerid, row, productID, item, itemPrice, indexCart) {
    new itemPreviewModel;
    new Float:itemPreviewRotX;
    new Float:itemPreviewRotY;
    new Float:itemPreviewRotZ;
    new Float:itemPreviewZoom;

    Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

    gPRowsTDs[playerid][row][0] = CreatePlayerTextDraw(playerid, 227.199, 187.498 + 24.0 * row, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][0], 191.399, 21.500);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][0], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][0], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][0], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][0], true);
    PlayerTextDrawSetSelectable(playerid, gPRowsTDs[playerid][row][0], true);
    PlayerTextDrawSetClick(playerid, gPRowsTDs[playerid][row][0], "EquipmentStore_SelectProduct", "iii", row, productID, indexCart);

    gPRowsTDs[playerid][row][1] = CreatePlayerTextDraw(playerid, 223.000, 186.000 + 24.0 * row, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][1], 8.100, 9.597);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][1], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][1], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][1], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][1], true);

    gPRowsTDs[playerid][row][2] = CreatePlayerTextDraw(playerid, 414.299, 186.000 + 24.0 * row, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][2], 8.100, 9.597);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][2], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][2], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][2], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][2], true);

    gPRowsTDs[playerid][row][3] = CreatePlayerTextDraw(playerid, 223.000, 201.000 + 24.0 * row, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][3], 8.100, 9.597);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][3], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][3], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][3], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][3], true);

    gPRowsTDs[playerid][row][4] = CreatePlayerTextDraw(playerid, 414.299, 201.000 + 24.0 * row, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][4], 8.100, 9.597);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][4], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][4], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][4], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][4], true);

    gPRowsTDs[playerid][row][5] = CreatePlayerTextDraw(playerid, 227.199, 187.498 + 24.0 * row, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][5], 191.399, 21.500);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][5], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][5], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][5], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][5], true);

    gPRowsTDs[playerid][row][6] = CreatePlayerTextDraw(playerid, 224.298, 190.798 + 24.0 * row, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][6], 196.899, 15.600);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][6], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][6], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][6], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][6], true);

    gPRowsTDs[playerid][row][7] = CreatePlayerTextDraw(playerid, 227.498, 189.897 + 24.0 * row, "_");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][7], 15.500, 16.100);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][7], -1);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][7], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][7], 185670399);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][7], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][7], false);
    PlayerTextDrawSetPreviewModel(playerid, gPRowsTDs[playerid][row][7], itemPreviewModel);
    PlayerTextDrawSetPreviewRot(playerid, gPRowsTDs[playerid][row][7], itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPRowsTDs[playerid][row][7], 0, 0);

    gPRowsTDs[playerid][row][8] = CreatePlayerTextDraw(playerid, 248.899, 193.699 + 24.0 * row, Item_GetName(item));
    PlayerTextDrawLetterSize(playerid, gPRowsTDs[playerid][row][8], 0.140, 0.828);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][8], -1);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][8], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][8], 150);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][8], true);

    gPRowsTDs[playerid][row][9] = CreatePlayerTextDraw(playerid, 279.699, 193.699 + 24.0 * row, "/ R$");
    PlayerTextDrawLetterSize(playerid, gPRowsTDs[playerid][row][9], 0.140, 0.828);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][9], 185670399);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][9], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][9], 150);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][9], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][9], true);

    gPRowsTDs[playerid][row][10] = CreatePlayerTextDraw(playerid, 291.799, 193.699 + 24.0 * row, FormatNumberWithDots(itemPrice));
    PlayerTextDrawLetterSize(playerid, gPRowsTDs[playerid][row][10], 0.140, 0.828);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][10], 1769375999);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][10], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][10], 150);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][10], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][10], true);

    gPRowsTDs[playerid][row][11] = CreatePlayerTextDraw(playerid, 407.199, 193.098 + 24.0 * row, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][11], 9.100, 10.199);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][11], 0);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][11], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][11], 0);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][11], true);
    PlayerTextDrawSetSelectable(playerid, gPRowsTDs[playerid][row][11], true);
    PlayerTextDrawSetClick(playerid, gPRowsTDs[playerid][row][11], "EquipmentStore_AddToCart", "iii", row, productID, indexCart);

    gPRowsTDs[playerid][row][12] = CreatePlayerTextDraw(playerid, 407.199, 193.098 + 24.0 * row, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPRowsTDs[playerid][row][12], 9.100, 10.199);
    PlayerTextDrawAlignment(playerid, gPRowsTDs[playerid][row][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPRowsTDs[playerid][row][12], indexCart != -1 ? COLOUR_WINS : 1769375999);
    PlayerTextDrawSetShadow(playerid, gPRowsTDs[playerid][row][12], 0);
    PlayerTextDrawSetOutline(playerid, gPRowsTDs[playerid][row][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPRowsTDs[playerid][row][12], 255);
    PlayerTextDrawFont(playerid, gPRowsTDs[playerid][row][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPRowsTDs[playerid][row][12], true);
}

static CreateBaseTDs(playerid) {
    gPBaseTDs[playerid][0] = CreatePlayerTextDraw(playerid, 223.000, 138.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][0], 202.000, 228.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][0], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][0], true);

    gPBaseTDs[playerid][1] = CreatePlayerTextDraw(playerid, 214.300, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][1], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][1], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][1], true);

    gPBaseTDs[playerid][2] = CreatePlayerTextDraw(playerid, 415.100, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][2], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][2], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][2], true);

    gPBaseTDs[playerid][3] = CreatePlayerTextDraw(playerid, 214.300, 352.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][3], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][3], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][3], true);

    gPBaseTDs[playerid][4] = CreatePlayerTextDraw(playerid, 415.100, 352.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][4], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][4], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][4], true);

    gPBaseTDs[playerid][5] = CreatePlayerTextDraw(playerid, 222.598, 133.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][5], 200.699, 237.198);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][5], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][5], true);

    gPBaseTDs[playerid][6] = CreatePlayerTextDraw(playerid, 217.100, 138.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][6], 211.798, 226.598);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][6], 135273471);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][6], true);

    gPBaseTDs[playerid][7] = CreatePlayerTextDraw(playerid, 223.699, 139.000, "COMPRAR EQUIPAMENTOS");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][7], 0.187, 1.090);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][7], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][7], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][7], true);

    gPBaseTDs[playerid][8] = CreatePlayerTextDraw(playerid, 223.697, 149.100, "Faca a compra dos seus equipamentos abaixo.");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][8], 0.140, 0.768);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][8], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][8], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][8], true);

    gPBaseTDs[playerid][9] = CreatePlayerTextDraw(playerid, 214.300, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][9], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][9], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][9], true);

    gPBaseTDs[playerid][10] = CreatePlayerTextDraw(playerid, 415.100, 129.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][10], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][10], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][10], true);

    gPBaseTDs[playerid][11] = CreatePlayerTextDraw(playerid, 222.598, 133.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][11], 200.699, 28.097);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][11], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][11], true);

    gPBaseTDs[playerid][12] = CreatePlayerTextDraw(playerid, 217.100, 138.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][12], 211.798, 22.898);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][12], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][12], true);

    gPBaseTDs[playerid][13] = CreatePlayerTextDraw(playerid, 221.598, 163.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][13], 17.697, 21.099);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][13], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][13], true);

    gPBaseTDs[playerid][14] = CreatePlayerTextDraw(playerid, 230.100, 167.097, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][14], 31.597, 14.496);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][14], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][14], true);

    gPBaseTDs[playerid][15] = CreatePlayerTextDraw(playerid, 253.498, 163.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][15], 17.697, 21.099);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][15], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][15], true);

    gPBaseTDs[playerid][16] = CreatePlayerTextDraw(playerid, 246.498, 169.798, "Armas");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][16], 0.158, 0.888);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][16], 7.000, 37.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][16], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][16], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][16], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][16], true);

    gPBaseTDs[playerid][17] = CreatePlayerTextDraw(playerid, 246.498, 169.798, "Armas");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][17], 0.158, 0.888);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][17], 7.000, 37.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][17], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][17], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][17], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][17], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][17], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][17], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][17], "EquipmentStore_SetCategory", "i", 0);

    gPBaseTDs[playerid][18] = CreatePlayerTextDraw(playerid, 268.596, 163.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][18], 17.697, 21.099);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][18], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][18], true);

    gPBaseTDs[playerid][19] = CreatePlayerTextDraw(playerid, 277.100, 167.097, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][19], 31.597, 14.496);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][19], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][19], true);

    gPBaseTDs[playerid][20] = CreatePlayerTextDraw(playerid, 300.497, 163.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][20], 17.697, 21.099);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][20], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][20], true);

    gPBaseTDs[playerid][21] = CreatePlayerTextDraw(playerid, 293.497, 169.798, "Municoes");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][21], 0.158, 0.888);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][21], 7.000, 37.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][21], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][21], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][21], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][21], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][21], true);

    gPBaseTDs[playerid][22] = CreatePlayerTextDraw(playerid, 293.497, 169.798, "Municoes");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][22], 0.158, 0.888);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][22], 7.000, 37.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][22], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][22], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][22], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][22], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][22], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][22], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][22], "EquipmentStore_SetCategory", "i", 1);

    gPBaseTDs[playerid][23] = CreatePlayerTextDraw(playerid, 315.596, 163.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][23], 17.697, 21.099);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][23], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][23], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][23], true);

    gPBaseTDs[playerid][24] = CreatePlayerTextDraw(playerid, 324.100, 167.097, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][24], 31.597, 14.496);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][24], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][24], true);

    gPBaseTDs[playerid][25] = CreatePlayerTextDraw(playerid, 347.497, 163.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][25], 17.697, 21.099);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][25], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][25], true);

    gPBaseTDs[playerid][26] = CreatePlayerTextDraw(playerid, 340.497, 169.798, "Outros");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][26], 0.158, 0.888);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][26], 7.000, 37.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][26], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][26], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][26], true);

    gPBaseTDs[playerid][27] = CreatePlayerTextDraw(playerid, 340.497, 169.798, "Outros");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][27], 0.158, 0.888);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][27], 7.000, 37.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][27], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][27], 0x131C2AFF);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][27], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][27], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][27], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][27], "EquipmentStore_SetCategory", "i", 2);

    gPBaseTDs[playerid][28] = CreatePlayerTextDraw(playerid, 221.798, 283.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][28], 16.500, 20.700);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][28], 961110271);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][28], true);

    gPBaseTDs[playerid][29] = CreatePlayerTextDraw(playerid, 407.497, 283.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][29], 16.500, 20.700);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][29], 961110271);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][29], true);

    gPBaseTDs[playerid][30] = CreatePlayerTextDraw(playerid, 221.798, 283.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][30], 16.500, 20.700);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][30], 961110271);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][30], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][30], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][30], "EquipmentStore_AdvancePage", "i", false);

    gPBaseTDs[playerid][31] = CreatePlayerTextDraw(playerid, 407.497, 283.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][31], 16.500, 20.700);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][31], 961110271);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][31], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][31], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][31], "EquipmentStore_AdvancePage", "i", true);

    gPBaseTDs[playerid][32] = CreatePlayerTextDraw(playerid, 414.497, 290.000, ">");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][32], 0.140, 0.828);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][32], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][32], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][32], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][32], true);

    gPBaseTDs[playerid][33] = CreatePlayerTextDraw(playerid, 228.098, 290.000, "<");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][33], 0.140, 0.828);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][33], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][33], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][33], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][33], true);

    gPBaseTDs[playerid][34] = CreatePlayerTextDraw(playerid, 322.700, 290.000, "");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][34], 0.140, 0.828);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][34], 0.000, 190.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][34], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][34], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][34], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][34], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][34], true);

    gPBaseTDs[playerid][35] = CreatePlayerTextDraw(playerid, 221.598, 320.997, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][35], 19.599, 24.499);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][35], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][35], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][35], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][35], true);

    gPBaseTDs[playerid][36] = CreatePlayerTextDraw(playerid, 230.100, 324.898, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][36], 185.798, 16.395);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][36], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][36], true);

    gPBaseTDs[playerid][37] = CreatePlayerTextDraw(playerid, 404.997, 320.997, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][37], 19.599, 24.499);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][37], 50860287);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][37], true);

    gPBaseTDs[playerid][38] = CreatePlayerTextDraw(playerid, 322.799, 328.700, "Quantidade");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][38], 0.140, 0.837);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][38], 7.098, 188.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][38], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][38], 1769375999);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][38], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][38], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][38], true);

    gPBaseTDs[playerid][39] = CreatePlayerTextDraw(playerid, 322.799, 328.700, "__________");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][39], 0.140, 0.837);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][39], 7.098, 188.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][39], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][39], 1769375999);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][39], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][39], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][39], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][39], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][39], "EquipmentStore_SetAmount");

    gPBaseTDs[playerid][40] = CreatePlayerTextDraw(playerid, 221.598, 340.997, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][40], 19.599, 24.499);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][40], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][40], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][40], true);

    gPBaseTDs[playerid][41] = CreatePlayerTextDraw(playerid, 230.100, 344.798, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][41], 185.798, 16.595);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][41], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][41], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][41], true);

    gPBaseTDs[playerid][42] = CreatePlayerTextDraw(playerid, 404.997, 340.997, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][42], 19.599, 24.499);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][42], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][42], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][42], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][42], true);

    gPBaseTDs[playerid][43] = CreatePlayerTextDraw(playerid, 322.799, 349.100, "COMPRAR EQUIPAMENTOS");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][43], 0.140, 0.819);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][43], 7.098, 188.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][43], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][43], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][43], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][43], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][43], true);

    gPBaseTDs[playerid][44] = CreatePlayerTextDraw(playerid, 322.799, 349.100, "COMPRAR EQUIPAMENTOS");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][44], 0.140, 0.819);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][44], 7.098, 188.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][44], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][44], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][44], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][44], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][44], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][44], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][44], "EquipmentStore_MakeThePurchase");

    gPBaseTDs[playerid][45] = CreatePlayerTextDraw(playerid, 410.898, 140.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][45], 12.696, 13.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][45], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][45], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][45], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][45], true);

    gPBaseTDs[playerid][46] = CreatePlayerTextDraw(playerid, 417.799, 135.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][46], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][46], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][46], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][46], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][46], true);

    gPBaseTDs[playerid][47] = CreatePlayerTextDraw(playerid, 406.898, 135.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][47], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][47], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][47], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][47], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][47], true);

    gPBaseTDs[playerid][48] = CreatePlayerTextDraw(playerid, 406.898, 147.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][48], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][48], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][48], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][48], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][48], true);

    gPBaseTDs[playerid][49] = CreatePlayerTextDraw(playerid, 417.799, 147.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][49], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][49], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][49], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][49], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][49], true);

    gPBaseTDs[playerid][50] = CreatePlayerTextDraw(playerid, 410.898, 136.996, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][50], 12.696, 19.798);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][50], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][50], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][50], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][50], true);

    gPBaseTDs[playerid][51] = CreatePlayerTextDraw(playerid, 408.398, 140.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][51], 17.496, 13.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][51], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][51], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][51], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][51], true);

    gPBaseTDs[playerid][52] = CreatePlayerTextDraw(playerid, 408.398, 140.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][52], 17.496, 13.298);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][52], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][52], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][52], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][52], true);
    PlayerTextDrawSetSelectable(playerid, gPBaseTDs[playerid][52], true);
    PlayerTextDrawSetClick(playerid, gPBaseTDs[playerid][52], "EquipmentStore_Close");

    gPBaseTDs[playerid][53] = CreatePlayerTextDraw(playerid, 412.696, 140.996, "<");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][53], 0.200, 1.228);
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][53], 6.498, 110.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][53], -1455669505);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][53], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][53], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][53], true);

    gPBaseTDs[playerid][54] = CreatePlayerTextDraw(playerid, 413.799, 146.597, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][54], 7.296, 0.898);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][54], -1455669505);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][54], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][54], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][54], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][54], true);

    gPBaseTDs[playerid][55] = CreatePlayerTextDraw(playerid, 223.397, 212.496, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPBaseTDs[playerid][55], 204.100, 158.000);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][55], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][55], -236);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][55], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][55], 255);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][55], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][55], true);

    gPBaseTDs[playerid][56] = CreatePlayerTextDraw(playerid, 228.098, 308.100, "Valor Total:");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][56], 0.140, 0.828);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][56], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][56], 1567193855);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][56], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][56], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][56], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][56], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][56], true);

    gPBaseTDs[playerid][57] = CreatePlayerTextDraw(playerid, 415.898, 308.100, "");
    PlayerTextDrawLetterSize(playerid, gPBaseTDs[playerid][57], 0.140, 0.828);
    PlayerTextDrawAlignment(playerid, gPBaseTDs[playerid][57], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPBaseTDs[playerid][57], -1);
    PlayerTextDrawSetShadow(playerid, gPBaseTDs[playerid][57], 0);
    PlayerTextDrawSetOutline(playerid, gPBaseTDs[playerid][57], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBaseTDs[playerid][57], 150);
    PlayerTextDrawFont(playerid, gPBaseTDs[playerid][57], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBaseTDs[playerid][57], true);
}
