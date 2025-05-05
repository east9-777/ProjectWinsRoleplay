/*---------------------------------------------------------------------------------------------
 *  File: Player/Account.pwn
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

static PlayerText:gPTDs[MAX_PLAYERS][66];
static bool:gPRightPassword[MAX_PLAYERS];
static bool:gPTermAndCondsAccepted[MAX_PLAYERS];
static gPAttempts[MAX_PLAYERS];

static LoadCredentialsAndStartAuth(playerid) {
    gPRightPassword[playerid] = false;
    gPTermAndCondsAccepted[playerid] = false;
    gPAttempts[playerid] = 0;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT `ID`, `Salt`, `Password`, `Discord` FROM `Players` WHERE `Name`='%e';", Player_GetName(playerid));
    mysql_tquery(gDBHandle, gQuery, "Account_OnLoadedCredentials", "i", playerid);
}

PUBLIC:Account_OnLoadedCredentials(playerid) {
    if (cache_num_rows() > 0) {
        cache_get_value_index_int(0, 0, gPlayers[playerid][sPlayer_DBID]);
        cache_get_value_index(0, 1, gPlayers[playerid][sPlayer_Salt]);
        cache_get_value_index(0, 2, gPlayers[playerid][sPlayer_Password]);
        cache_get_value_index(0, 3, gPlayers[playerid][sPlayer_Discord]);

        gPTermAndCondsAccepted[playerid] = true;
        CreateTDs(playerid, true);
    }
    else {
        CreateTDs(playerid, false);
    }

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);
    
    SelectTextDraw(playerid, COLOUR_WINS);
}

PUBLIC:Account_LoadAllDataAndLogIn(playerid) {
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT * FROM `Players` WHERE `Name`='%e';", Player_GetName(playerid));
    mysql_tquery(gDBHandle, gQuery, "Account_OnLoadedAll", "i", playerid);
}

PUBLIC:Account_OnCreated(playerid) {
    new dbid = cache_insert_id();

    CallLocalFunction("OnAccountCreated", "ii", playerid, dbid);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT * FROM `Players` WHERE ID=%d", dbid);
    mysql_tquery(gDBHandle, gQuery, "Account_OnLoadedAll", "i", playerid);
}

PUBLIC:Account_OnLoadedAll(playerid) {
    if (cache_num_rows() < 1)
        return;

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    cache_get_value_int(0, "ID", gPlayers[playerid][sPlayer_DBID]);
    cache_get_value(0, "Salt", gPlayers[playerid][sPlayer_Salt]);
    cache_get_value(0, "Password", gPlayers[playerid][sPlayer_Password]);
    cache_get_value(0, "Discord", gPlayers[playerid][sPlayer_Discord]);
    cache_get_value(0, "AdminPwd", gPlayers[playerid][sPlayer_AdminPassword]);
    cache_get_value_int(0, "AdminLevel", gPlayers[playerid][sPlayer_AdminLevel]);
    cache_get_value_int(0, "DailyRewardDate", gPlayers[playerid][sPlayer_DailyRewardDate]);
    cache_get_value_int(0, "Diamonds", gPlayers[playerid][sPlayer_Diamonds]);
    cache_get_value_int(0, "CreatedAt", _:gPlayers[playerid][sPlayer_CreatedAt]);
    cache_get_value_int(0, "HrsPlayed", gPlayers[playerid][sPlayer_HrsPlayed]);

    gPlayers[playerid][sPlayer_IsLogged] = true;

    CallLocalFunction("OnPlayerLogin", "i", playerid);
}

static CreateAccount(playerid) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "INSERT INTO `Players` (`ID`, `Name`, `Salt`, `Password`, `CreatedAt`) VALUES (NULL, '%e', '%e', '%e', %d);",
        Player_GetName(playerid),
        gPlayers[playerid][sPlayer_Salt],
        gPlayers[playerid][sPlayer_Password],
        _:Now()
    );

    mysql_tquery(gDBHandle, gQuery, "Account_OnCreated", "i", playerid);
}

hook OnLoadingScreenComplete(playerid) {
    KickDelay(playerid, 90);
    LoadCredentialsAndStartAuth(playerid);
}

DIALOG:Account_LSetPassword(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    static hash[64 + 1];
    SHA256_Hash(inputtext, gPlayers[playerid][sPlayer_Salt], hash);

    if (strcmp(hash, gPlayers[playerid][sPlayer_Password]) == 0)
        gPRightPassword[playerid] = true;
    else
        gPRightPassword[playerid] = false;

    for (new i; inputtext[i] != EOS; ++i)
        inputtext[i] = '#';

    PlayerTextDrawSetString(playerid, gPTDs[playerid][38], inputtext);

    return 1;
}

DIALOG:Account_RSetPassword(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new passwordLength = strlen(inputtext);

    if (passwordLength < kMinPasswordLen || passwordLength > kMaxPasswordLen)
        return DialogShow(playerid, Account_RSetPassword, DIALOG_STYLE_PASSWORD, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Registro", COLOUR_WINS_CODE "%s {FFFFFF}Seja bem-vindo ao " COLOUR_WINS_CODE "WINS Roleplay.\n{FFFFFF}Não encontramos você em nosso banco de dados\nDigite uma senha para continuar seu registro.\n{0000FF}Deve ter entre %d e %d caracteres.", "Confirmar", "Cancelar", Player_GetName(playerid), kMinPasswordLen, kMaxPasswordLen);

    RandomString(gPlayers[playerid][sPlayer_Salt], 24);
    SHA256_Hash(inputtext, gPlayers[playerid][sPlayer_Salt], gPlayers[playerid][sPlayer_Password]);

    for (new i; inputtext[i] != EOS; ++i)
        inputtext[i] = '#';

    PlayerTextDrawSetString(playerid, gPTDs[playerid][38], inputtext);

    gPRightPassword[playerid] = true;

    return 1;
}

PUBLIC:Account_OnClickPwd(playerid) {
    if (Player_HasAccount(playerid))
        DialogShow(playerid, Account_LSetPassword, DIALOG_STYLE_PASSWORD, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Login", COLOUR_WINS_CODE "%s {FFFFFF}Seja bem-vindo novamente.\nDigite sua senha para continuar.", "Confirmar", "Cancelar", Player_GetName(playerid));
    else
        DialogShow(playerid, Account_RSetPassword, DIALOG_STYLE_PASSWORD, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Registro", COLOUR_WINS_CODE "%s {FFFFFF}Seja bem-vindo ao " COLOUR_WINS_CODE "WINS Roleplay!\n{FFFFFF}Não encontramos você em nosso banco de dados\nDigite uma senha para continuar seu registro.", "Confirmar", "Cancelar", Player_GetName(playerid));
}

PUBLIC:Account_OnClickContinue(playerid) {
    if (!gPTermAndCondsAccepted[playerid]) {
        Notification_Show(playerid, eNotificationKind_Error, "VOCE DEVE ACEITAR OS TERMOS E CONDICOES PARA JOGAR");
    }
    else if (Player_HasAccount(playerid)) {
        if (gPRightPassword[playerid]) {
            AbortKick(playerid);
            Account_LoadAllDataAndLogIn(playerid);
        }
        else {
            gPAttempts[playerid] += 1;
            Notification_Show(playerid, eNotificationKind_Error, "SENHA INCORRECTA %d/3", gPAttempts[playerid]);

            if (gPAttempts[playerid] >= 3)
                KickDelay(playerid, 500);
        }
    }
    else if (!gPRightPassword[playerid]) {
        Notification_Show(playerid, eNotificationKind_Error, "VOCE DEVE INSERIR UMA SENHA");
    }
    else {
        AbortKick(playerid);
        CreateAccount(playerid);
    }

    return 1;
}

PUBLIC:Account_OnToggleTermAndConds(playerid) {
    PlayerTextDrawHide(playerid, gPTDs[playerid][64]);
    PlayerTextDrawHide(playerid, gPTDs[playerid][65]);

    if (gPTermAndCondsAccepted[playerid]) {
        gPTermAndCondsAccepted[playerid] = false;
        PlayerTextDrawColour(playerid, gPTDs[playerid][65], 1532516863);
    }
    else {
        gPTermAndCondsAccepted[playerid] = true;
        PlayerTextDrawColour(playerid, gPTDs[playerid][65], 0x0E73FEFF);
    }

    PlayerTextDrawShow(playerid, gPTDs[playerid][64]);
    PlayerTextDrawShow(playerid, gPTDs[playerid][65]);
}

static CreateTDs(playerid, bool:forLogin = false) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, -15.000, -2.000, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][0], 0.300, 54.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], -1);
    PlayerTextDrawUseBox(playerid, gPTDs[playerid][0], true);
    PlayerTextDrawBoxColour(playerid, gPTDs[playerid][0], 471604479);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 187.000, 136.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][1], 234.199, 190.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 176.199, 123.900, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][2], 22.197, 26.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 443.299, 123.900, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 22.197, 26.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 176.199, 320.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 22.197, 26.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 443.299, 320.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 22.197, 26.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 187.000, 128.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 268.200, 214.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 179.899, 136.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 282.000, 198.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 293.898, 138.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], -94.696, 193.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 177.298, 125.900, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 22.197, 26.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 177.298, 319.299, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 22.197, 26.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 308.600, 130.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][11], -119.400, 210.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 297.000, 138.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][12], -115.899, 194.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], true);

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 320.000, 141.899, "Seja bem-vindo!");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][13], 0.180, 1.049);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 320.000, 151.899, "Coloque suas informacoes abaixo.");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][14], 0.128, 0.828);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 227.498, 156.098, "WINS");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][15], 0.437, 1.819);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], -1212696577);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 244.800, 172.798, "R_O_L_E_P_L_A_Y");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][16], 0.136, 0.660);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], -123);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 200.600, 341.398, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][17], 90.000, 90.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 313.597, 168.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][18], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], 673720575);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 324.299, 173.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 114.598, 18.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 673720575);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 427.997, 168.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 673720575);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 315.500, 171.100, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][21], 18.298, 23.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], true);

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 324.299, 174.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][22], 114.598, 15.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 429.898, 171.100, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][23], 18.298, 23.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 326.898, 172.298, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][24], 30.100, 2.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 329.199, 169.300, "Username:");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][25], 0.150, 0.920);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 326.199, 178.600, Player_GetName(playerid));
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][26], 0.140, 0.898);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);

    gPTDs[playerid][27] = CreatePlayerTextDraw(playerid, 432.299, 176.598, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][27], 6.098, 7.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][27], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][27], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][27], true);

    gPTDs[playerid][28] = CreatePlayerTextDraw(playerid, 429.398, 182.598, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][28], 12.399, 6.499);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][28], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][28], true);

    gPTDs[playerid][29] = CreatePlayerTextDraw(playerid, 418.299, 187.098, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][29], 22.899, 1.299);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][29], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][29], true);

    gPTDs[playerid][30] = CreatePlayerTextDraw(playerid, 313.597, 194.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][30], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][30], 673720575);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][30], true);

    gPTDs[playerid][31] = CreatePlayerTextDraw(playerid, 324.299, 199.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][31], 114.598, 18.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][31], 673720575);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][31], true);

    gPTDs[playerid][32] = CreatePlayerTextDraw(playerid, 427.997, 194.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][32], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][32], 673720575);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][32], true);

    gPTDs[playerid][33] = CreatePlayerTextDraw(playerid, 315.500, 197.100, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][33], 18.298, 23.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][33], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][33], true);

    gPTDs[playerid][34] = CreatePlayerTextDraw(playerid, 324.299, 200.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][34], 114.598, 15.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][34], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][34], true);

    gPTDs[playerid][35] = CreatePlayerTextDraw(playerid, 429.898, 197.100, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][35], 18.298, 23.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][35], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][35], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][35], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][35], true);

    gPTDs[playerid][36] = CreatePlayerTextDraw(playerid, 326.898, 198.298, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][36], 30.100, 2.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][36], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][36], true);

    gPTDs[playerid][37] = CreatePlayerTextDraw(playerid, 329.199, 195.300, "Password:");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][37], 0.150, 0.920);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][37], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][37], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][37], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][37], true);

    gPTDs[playerid][38] = CreatePlayerTextDraw(playerid, 326.199, 204.600, "Toque para escrever");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][38], 0.140, 0.898);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][38], 436.000, 6.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][38], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][38], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][38], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][38], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][38], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][38], "Account_OnClickPwd");

    gPTDs[playerid][39] = CreatePlayerTextDraw(playerid, 432.398, 206.898, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][39], 6.198, 6.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][39], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][39], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][39], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][39], true);

    gPTDs[playerid][40] = CreatePlayerTextDraw(playerid, 433.299, 201.900, "0");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][40], 0.180, 0.939);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][40], 436.000, 6.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][40], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][40], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][40], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][40], true);
    // PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][40], false);

    gPTDs[playerid][41] = CreatePlayerTextDraw(playerid, 434.898, 209.399, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][41], 1.000, 0.898);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][41], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][41], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][41], true);

    gPTDs[playerid][42] = CreatePlayerTextDraw(playerid, 435.799, 201.500, "-");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][42], 0.180, 0.939);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][42], 436.000, 6.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][42], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][42], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][42], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][42], true);
    // PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][42], false);

    gPTDs[playerid][43] = CreatePlayerTextDraw(playerid, 313.597, 240.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][43], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][43], 741092607);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][43], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][43], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][43], true);

    gPTDs[playerid][44] = CreatePlayerTextDraw(playerid, 324.299, 245.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][44], 114.598, 18.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][44], 741092607);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][44], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][44], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][44], true);

    gPTDs[playerid][45] = CreatePlayerTextDraw(playerid, 427.997, 240.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][45], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][45], 741092607);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][45], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][45], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][45], true);

    if (forLogin)
        gPTDs[playerid][46] = CreatePlayerTextDraw(playerid, 381.997, 250.500, "Entrar");
    else
        gPTDs[playerid][46] = CreatePlayerTextDraw(playerid, 381.997, 250.500, "Registrar");
    
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][46], 0.150, 0.898);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][46], 6.000, 118.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][46], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][46], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][46], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][46], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][46], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][46], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][46], "Account_OnClickContinue");

    gPTDs[playerid][47] = CreatePlayerTextDraw(playerid, 381.997, 274.500, "--------------------------------------------------------");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][47], 0.150, 0.898);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][47], 6.000, 118.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][47], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][47], -1330597633);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][47], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][47], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][47], true);

    gPTDs[playerid][48] = CreatePlayerTextDraw(playerid, 381.699, 262.898, "-");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][48], 3.959, 2.799);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][48], 0.000, 88.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][48], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][48], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][48], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][48], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][48], true);

    gPTDs[playerid][49] = CreatePlayerTextDraw(playerid, 381.898, 273.799, "Redes Socias");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][49], 0.150, 0.980);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][49], 0.000, 112.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][49], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][49], -1330597633);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][49], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][49], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][49], true);

    gPTDs[playerid][50] = CreatePlayerTextDraw(playerid, 313.597, 290.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][50], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][50], 875836671);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][50], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][50], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][50], true);

    gPTDs[playerid][51] = CreatePlayerTextDraw(playerid, 324.299, 295.597, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][51], 114.598, 18.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][51], 875836671);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][51], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][51], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][51], true);

    gPTDs[playerid][52] = CreatePlayerTextDraw(playerid, 427.997, 290.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][52], 22.200, 27.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][52], 875836671);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][52], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][52], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][52], true);

    gPTDs[playerid][53] = CreatePlayerTextDraw(playerid, 330.000, 300.097, "discord.gg/wins");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][53], 0.150, 0.910);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][53], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][53], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][53], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][53], true);

    gPTDs[playerid][54] = CreatePlayerTextDraw(playerid, 400.097, 300.097, "#wins.gg");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][54], 0.150, 0.910);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][54], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][54], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][54], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][54], true);

    gPTDs[playerid][55] = CreatePlayerTextDraw(playerid, 380.596, 295.596, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][55], 1.200, 18.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][55], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][55], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][55], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][55], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][55], true);

    gPTDs[playerid][56] = CreatePlayerTextDraw(playerid, 381.898, 325.398, "Wins Community");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][56], 0.150, 0.890);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][56], 0.000, 112.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][56], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][56], 1077952767);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][56], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][56], -471604225);
    PlayerTextDrawFont(playerid, gPTDs[playerid][56], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][56], true);

    gPTDs[playerid][57] = CreatePlayerTextDraw(playerid, 134.699, 180.298, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][57], 220.399, 238.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][57], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][57], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][57], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][57], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][57], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][57], 123);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][57], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][57], 0, 0);

    gPTDs[playerid][58] = CreatePlayerTextDraw(playerid, 204.600, 341.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][58], 86.097, 140.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][58], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][58], 404166911);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][58], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][58], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][58], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][58], true);

    gPTDs[playerid][59] = CreatePlayerTextDraw(playerid, 179.598, 414.596, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][59], 280.200, -72.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][59], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][59], 242482709);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][59], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][59], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][59], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][59], true);

    gPTDs[playerid][60] = CreatePlayerTextDraw(playerid, 358.000, -14.100, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][60], 90.000, 139.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][60], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][60], 404166736);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][60], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][60], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][60], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][60], true);

    gPTDs[playerid][61] = CreatePlayerTextDraw(playerid, -66.401, 72.498, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][61], 308.299, -106.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][61], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][61], 242482709);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][61], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][61], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][61], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][61], true);

    gPTDs[playerid][62] = CreatePlayerTextDraw(playerid, 294.997, 98.196, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][62], 180.199, 29.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][62], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][62], 242482709);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][62], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][62], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][62], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][62], true);

    gPTDs[playerid][63] = CreatePlayerTextDraw(playerid, 317.997, 224.600, "Concordo com os termos e condicoes");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][63], 0.140, 0.870);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][63], 436.000, 6.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][63], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][63], -1246382593);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][63], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][63], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][63], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][63], true);

    gPTDs[playerid][64] = CreatePlayerTextDraw(playerid, 434.398, 222.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][64], 13.199, 15.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][64], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][64], 673720575);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][64], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][64], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][64], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][64], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][64], true);

    gPTDs[playerid][65] = CreatePlayerTextDraw(playerid, 437.398, 225.199, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][65], 7.296, 8.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][65], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][65], 1532516863);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][65], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][65], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][65], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][65], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][65], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][65], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][65], "Account_OnToggleTermAndConds");

    if (forLogin)
        PlayerTextDrawColour(playerid, gPTDs[playerid][65], 0x0E73FEFF);
}
