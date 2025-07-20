/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static PlayerText:gPTDs[MAX_PLAYERS][54];
static gPOrgID[MAX_PLAYERS];

hook OnPlayerCharLoaded(playerid) {
    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        OrganisationMoneySafe_Close(playerid);

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (gPTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        OrganisationMoneySafe_Close(playerid);

    return 1;
}

OrganisationMoneySafe_Open(playerid, orgID) {
    PlayerHud_Hide(playerid);

    gPOrgID[playerid] = orgID;

    if (OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind]))
        CreateTDs(playerid, "organizacao", gOrganisations[orgID][sOrganisation_Money], gPlayers[playerid][sPlayer_Money]);
    else
        CreateTDs(playerid, "corporacao", gOrganisations[orgID][sOrganisation_Money], gPlayers[playerid][sPlayer_Money]);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    SelectTextDraw(playerid, COLOUR_WINS);
}

PUBLIC:OrganisationMoneySafe_Close(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    PlayerHud_Show(playerid);
}

DIALOG:OrganisationMoneySafe_Deposit(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new amount;

    if (sscanf(inputtext, "i", amount) || amount < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");

    if (gPlayers[playerid][sPlayer_Money] < amount)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM ESSE DINHEIRO");

    new orgID = gPOrgID[playerid];

    gOrganisations[orgID][sOrganisation_Money] += amount;
    GivePlayerMoney(playerid, -amount);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Orgs SET Money=%d WHERE ID=%d", gOrganisations[orgID][sOrganisation_Money], orgID);
    mysql_tquery(gDBHandle, gQuery);

    Organisation_SendMessageF(
        orgID,
        gOrganisations[orgID][sOrganisation_Colour],
        "[%s] {00FF00}O jogador {909090}%s{00FF00} depositou R$ %s para a organização/corporação.",
        gOrganisations[orgID][sOrganisation_Name],
        Character_GetName(playerid),
        FormatNumberWithDots(amount)
    );

    OrganisationMoneySafe_Close(playerid);

    return Notification_Show(
        playerid,
        eNotificationKind_Success,
        "VOCE DEPOSITOU R$ %s PARA %s",
        FormatNumberWithDots(amount),
        ToUpperCase(gOrganisations[orgID][sOrganisation_Name])
    );
}

PUBLIC:OrganisationMoneySafe_Deposit(playerid) {
    DialogShow(playerid, OrganisationMoneySafe_Deposit, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Depositar", "Digite o valor que você deseja depositar:", "Confirmar", "Cancelar");
}

DIALOG:OrganisationMoneySafe_Withdraw(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new amount;

    if (sscanf(inputtext, "i", amount) || amount < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");

    new orgID = gPOrgID[playerid];

    if (gOrganisations[orgID][sOrganisation_Money] < amount)
        return Notification_Show(playerid, eNotificationKind_Error, "A ORGANIZACAO/CORPORACAO NAO TEM ESSE DINHEIRO");

    gOrganisations[orgID][sOrganisation_Money] -= amount;
    GivePlayerMoney(playerid, amount);

    OrganisationMoneySafe_Close(playerid);

    return Notification_Show(
        playerid,
        eNotificationKind_Success,
        "VOCE RETIROU R$ %s",
        FormatNumberWithDots(amount)
    );
}

PUBLIC:OrganisationMoneySafe_Withdraw(playerid) {
    new orgID = gPOrgID[playerid];

    if (gPlayers[playerid][sPlayer_OrgLevel] != kOrganisation_MaxLevels || gPlayers[playerid][sPlayer_OrgID] != orgID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");

    DialogShow(playerid, OrganisationMoneySafe_Withdraw, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Retirar", "Digite o valor que você deseja retirar. Disponivel: R$ %s.", "Confirmar", "Cancelar", FormatNumberWithDots(gOrganisations[orgID][sOrganisation_Money]));

    return 1;
}

static CreateTDs(playerid, const vendor[], orgMoney, playerMoney) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, 215.000, 156.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][0], 206.000, 129.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 206.300, 147.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][1], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 411.100, 147.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][2], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 206.300, 271.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 411.100, 271.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 214.598, 151.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 204.699, 138.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 209.100, 156.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 215.798, 127.598);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 206.300, 147.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 411.100, 147.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], 16.600, 21.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 214.598, 151.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 204.699, 27.097);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 209.100, 156.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 215.798, 22.097);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 215.699, 157.000, "COFRE %s", ToUpperCase(vendor));
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][11], 0.187, 1.090);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 216.298, 167.100, "Abaixo tera o saldo do cofre da sua %s.", vendor);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][12], 0.140, 0.768);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], 320613119);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], true);

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 219.697, 189.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][13], 193.699, 47.097);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 213.699, 183.397, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][14], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 406.600, 183.397, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][15], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 213.699, 225.397, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][16], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 406.600, 225.397, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][17], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 219.697, 185.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][18], 193.699, 53.896);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 215.998, 190.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 202.098, 42.998);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 50860287);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 242.400, 215.900, "Sua carteira");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][20], 0.140, 0.860);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 522662399);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 226.800, 206.500, "$");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][21], 0.310, 1.320);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], 1589828351);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], true);

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 242.000, 202.600, "$");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][22], 0.240, 1.140);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][22], 1.000, 1.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 247.899, 202.600, FormatNumberWithDots(playerMoney));
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][23], 0.200, 1.140);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][23], 1.000, 1.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 347.400, 215.900, "Cofre da %s", vendor);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][24], 0.140, 0.860);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], 522662399);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 331.800, 206.500, "$");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][25], 0.310, 1.320);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 347.000, 202.600, "$");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][26], 0.240, 1.140);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][26], 1.000, 1.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);

    gPTDs[playerid][27] = CreatePlayerTextDraw(playerid, 352.899, 202.600, FormatNumberWithDots(orgMoney));
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][27], 0.200, 1.140);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][27], 1.000, 1.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][27], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][27], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][27], true);

    gPTDs[playerid][28] = CreatePlayerTextDraw(playerid, 219.697, 252.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][28], 89.697, 22.097);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][28], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][28], true);

    gPTDs[playerid][29] = CreatePlayerTextDraw(playerid, 213.699, 246.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][29], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][29], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][29], true);

    gPTDs[playerid][30] = CreatePlayerTextDraw(playerid, 302.600, 246.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][30], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][30], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][30], true);

    gPTDs[playerid][31] = CreatePlayerTextDraw(playerid, 213.699, 263.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][31], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][31], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][31], true);

    gPTDs[playerid][32] = CreatePlayerTextDraw(playerid, 302.600, 263.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][32], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][32], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][32], true);

    gPTDs[playerid][33] = CreatePlayerTextDraw(playerid, 219.697, 248.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][33], 89.697, 28.898);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][33], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][33], true);

    gPTDs[playerid][34] = CreatePlayerTextDraw(playerid, 215.998, 253.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][34], 98.097, 17.996);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][34], -1647485441);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][34], true);

    gPTDs[playerid][35] = CreatePlayerTextDraw(playerid, 322.696, 252.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][35], 89.697, 22.097);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][35], 1078482687);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][35], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][35], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][35], true);

    gPTDs[playerid][36] = CreatePlayerTextDraw(playerid, 316.700, 246.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][36], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][36], 1078482687);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][36], true);

    gPTDs[playerid][37] = CreatePlayerTextDraw(playerid, 405.600, 246.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][37], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][37], 1078482687);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][37], true);

    gPTDs[playerid][38] = CreatePlayerTextDraw(playerid, 316.700, 263.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][38], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][38], 1078482687);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][38], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][38], true);

    gPTDs[playerid][39] = CreatePlayerTextDraw(playerid, 405.600, 263.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][39], 13.597, 17.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][39], 1078482687);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][39], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][39], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][39], true);

    gPTDs[playerid][40] = CreatePlayerTextDraw(playerid, 322.696, 248.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][40], 89.697, 28.898);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][40], 1078482687);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][40], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][40], true);

    gPTDs[playerid][41] = CreatePlayerTextDraw(playerid, 318.997, 253.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][41], 98.097, 17.996);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][41], 1078482687);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][41], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][41], true);

    gPTDs[playerid][42] = CreatePlayerTextDraw(playerid, 265.000, 258.997, "Depositar Dinheiro");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][42], 0.158, 0.939);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][42], 7.098, 94.598);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][42], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][42], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][42], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][42], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][42], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][42], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][42], "OrganisationMoneySafe_Deposit");

    gPTDs[playerid][43] = CreatePlayerTextDraw(playerid, 368.000, 258.997, "Sacar Dinheiro");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][43], 0.158, 0.939);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][43], 7.098, 94.598);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][43], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][43], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][43], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][43], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][43], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][43], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][43], "OrganisationMoneySafe_Withdraw");

    gPTDs[playerid][44] = CreatePlayerTextDraw(playerid, 406.898, 158.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][44], 12.696, 13.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][44], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][44], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][44], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][44], true);

    gPTDs[playerid][45] = CreatePlayerTextDraw(playerid, 413.799, 153.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][45], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][45], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][45], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][45], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][45], true);

    gPTDs[playerid][46] = CreatePlayerTextDraw(playerid, 402.898, 153.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][46], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][46], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][46], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][46], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][46], true);

    gPTDs[playerid][47] = CreatePlayerTextDraw(playerid, 402.898, 165.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][47], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][47], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][47], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][47], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][47], true);

    gPTDs[playerid][48] = CreatePlayerTextDraw(playerid, 413.799, 165.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][48], 9.498, 11.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][48], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][48], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][48], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][48], true);

    gPTDs[playerid][49] = CreatePlayerTextDraw(playerid, 406.898, 154.996, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][49], 12.696, 19.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][49], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][49], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][49], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][49], true);

    gPTDs[playerid][50] = CreatePlayerTextDraw(playerid, 404.398, 158.095, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][50], 17.496, 13.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][50], 1125389823);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][50], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][50], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][50], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][50], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][50], "OrganisationMoneySafe_Close");

    gPTDs[playerid][51] = CreatePlayerTextDraw(playerid, 408.696, 158.996, "<");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][51], 0.200, 1.228);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][51], 6.498, 110.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][51], -1455669505);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][51], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][51], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][51], true);

    gPTDs[playerid][52] = CreatePlayerTextDraw(playerid, 409.799, 164.597, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][52], 7.296, 0.898);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][52], -1455669505);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][52], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][52], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][52], true);

    gPTDs[playerid][53] = CreatePlayerTextDraw(playerid, 313.600, 184.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][53], 4.799, 64.199);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][53], 135273471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][53], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][53], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][53], true);
}
