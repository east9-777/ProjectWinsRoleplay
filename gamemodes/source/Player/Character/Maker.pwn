/*---------------------------------------------------------------------------------------------
 *  File: Player/Character/Maker.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static PlayerText:gPTDs[MAX_PLAYERS][56];

CharacterMaker_Show(playerid) {
    SetActorSkin(gPCharActor[playerid], 23);
    SetActorVirtualWorld(gPCharActor[playerid], World_GetIDForPlayer(playerid));

    InterpolateCameraPos(playerid, 1648.297485, -2282.415283, 675.666137, 1644.837280, -2278.551269, 676.181030, 2000);
    InterpolateCameraLookAt(playerid, 1643.929809, -2279.984863, 675.795349, 1639.884521, -2278.557373, 675.495666, 2000);

    SetPVarInt(playerid, "Skin", 23);
    SetPVarInt(playerid, "YearsOld", 20);

    CreateTDs(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    SelectTextDraw(playerid, 0);
}

DIALOG:CharacterMaker_NameInput(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    switch (IsValidName(inputtext)) {
        case 0: {}

        case 1:
            return Notification_Show(playerid, eNotificationKind_Error, "O PRIMEIRO CARACTERE DO NOME NAO PODE SER UM NUMERO OU UM UNDERSCORE");

        case 2:
            return Notification_Show(playerid, eNotificationKind_Error, "O NOME CONTEM CARACTERES NAO PERMITIDOS, USE APENAS LETRAS, NUMEROS E UNDERSCORE");

        case 3:
            return Notification_Show(playerid, eNotificationKind_Error, "O NOME DEVE TER ENTRE 7 E 24 CARACTERES");
    }

    SetPVarString(playerid, "Name", inputtext);
    PlayerTextDrawSetString(playerid, gPTDs[playerid][12], inputtext);

    UpdateDynamic3DTextLabelText(gPCharNameLabel[playerid], COLOUR_WHITE, inputtext);

    return 1;
}

PUBLIC:CharacterMaker_OnClickName(playerid) {
    DialogShow(playerid, CharacterMaker_NameInput, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Personagem", "Escreva o nome e o sobrenome no seguinte formato 'Nome_Sobrenome'", "Confirmar", "Cancelar");

    return 1;
}

DIALOG:CharacterMaker_SkinInput(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new skinID;

    if (sscanf(inputtext, "i", skinID) || skinID < 0 || skinID > 311)
        return Notification_Show(playerid, eNotificationKind_Error, "ID DE SKIN INVALIDO");

    SetPVarInt(playerid, "Skin", skinID);
    SetActorSkin(gPCharActor[playerid], skinID);

    PlayerTextDrawSetString(playerid, gPTDs[playerid][21], "%d", skinID);

    return 1;
}

PUBLIC:CharacterMaker_OnClickSkin(playerid) {
    DialogShow(playerid, CharacterMaker_SkinInput, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Personagem", "Escreva o ID da skin abaixo", "Confirmar", "Cancelar");

    return 1;
}

PUBLIC:CharacterMaker_IncDecYearsOld(playerid, bool:increment) {
    new yearsOld = GetPVarInt(playerid, "YearsOld");

    if (increment) {
        yearsOld += 1;

        if (yearsOld > 70)
            yearsOld = 70;
    }
    else {
        yearsOld -= 1;

        if (yearsOld < 8)
            yearsOld = 8;
    }

    SetPVarInt(playerid, "YearsOld", yearsOld);
    PlayerTextDrawSetString(playerid, gPTDs[playerid][32], "%d", yearsOld);

    return 1;
}

PUBLIC:CharacterMaker_OnClickFinish(playerid) {
    new name[32];
    GetPVarString(playerid, "Name", name);

    if (name[0] == EOS)
        return Notification_Show(playerid, eNotificationKind_Error, "ESCOLHA UM NOME PARA SEU PERSONAGEM");

    new skinID = GetPVarInt(playerid, "Skin");

    if (skinID == 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PODE USAR ESSA SKIN");

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT 1 FROM Characters WHERE Name='%e';", name);
    mysql_tquery(gDBHandle, gQuery, "CharacterMaker_OnCreated1", "isi", playerid, name, skinID);

    return 1;
}

PUBLIC:CharacterMaker_OnCreated1(playerid, const name[], skinID) {
    new rowsCount;
    cache_get_row_count(rowsCount);

    if (rowsCount != 0)
        return Notification_Show(playerid, eNotificationKind_Error, "O NOME NAO ESTA DISPONIVEL, ESCOLHA OUTRO");

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "INSERT INTO Characters (ID, OwnerID, Name, Skin) VALUES (DEFAULT, %d, '%e', %d);",
        gPlayers[playerid][sPlayer_DBID], name, skinID
    );

    mysql_tquery(gDBHandle, gQuery, "CharacterMaker_OnCreated2", "i", playerid);

    DeletePVar(playerid, "Name");
    DeletePVar(playerid, "Skin");
    DeletePVar(playerid, "YearsOld");

    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    return 1;
}

PUBLIC:CharacterMaker_OnCreated2(playerid) {
    new dbid = cache_insert_id();

    CallLocalFunction("PlayerCharOnCreated", "ii", playerid, dbid);
    Character_LoadToPlayer(playerid, dbid);
}

static CreateTDs(playerid) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, -225.000, -177.399, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][0], 602.000, 670.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], 522133401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, -225.000, -177.399, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][1], 602.000, 670.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], 522133401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, -225.000, -177.399, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][2], 602.000, 670.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], 522133401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, -225.000, -177.399, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 602.000, 670.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], 522133401);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 92.599, 149.699, "personagem");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][4], 0.230, 1.279);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 96.000, 186.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 90.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 90.798, 180.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 180.695, 180.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 90.798, 199.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 180.695, 199.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 96.000, 181.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 90.000, 26.700);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 92.599, 186.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][11], 97.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 99.898, 191.099, "Nome_Sobrenome");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][12], 0.128, 0.788);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][12], 186.000, 6.099);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][12], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][12], "CharacterMaker_OnClickName");

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 100.899, 186.598, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][13], 81.000, 21.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], -250);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 96.000, 216.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][14], 90.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 90.798, 210.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][15], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 180.695, 210.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][16], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 90.798, 229.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][17], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 180.695, 229.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][18], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 96.000, 211.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 90.000, 26.700);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 92.599, 216.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 97.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 99.898, 220.999, "Selecione sua skin");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][21], 0.128, 0.788);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][21], 186.000, 6.099);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][21], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][21], "CharacterMaker_OnClickSkin");

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 100.899, 216.598, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][22], 81.000, 21.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], -250);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 92.599, 244.600, "Informe_a_sua_idade");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][23], 0.108, 0.689);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 133.895, 248.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][24], 55.400, 0.898);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], 1347440895);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 96.000, 261.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][25], 90.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 90.798, 255.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][26], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);

    gPTDs[playerid][27] = CreatePlayerTextDraw(playerid, 180.695, 255.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][27], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][27], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][27], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][27], true);

    gPTDs[playerid][28] = CreatePlayerTextDraw(playerid, 90.798, 274.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][28], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][28], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][28], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][28], true);

    gPTDs[playerid][29] = CreatePlayerTextDraw(playerid, 180.695, 274.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][29], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][29], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][29], true);

    gPTDs[playerid][30] = CreatePlayerTextDraw(playerid, 96.000, 256.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][30], 90.000, 26.700);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][30], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][30], true);

    gPTDs[playerid][31] = CreatePlayerTextDraw(playerid, 92.599, 261.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][31], 97.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][31], 454761471);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][31], true);

    gPTDs[playerid][32] = CreatePlayerTextDraw(playerid, 140.399, 266.299, "20");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][32], 0.108, 0.759);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][32], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][32], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][32], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][32], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][32], true);

    gPTDs[playerid][33] = CreatePlayerTextDraw(playerid, 100.899, 261.699, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][33], 81.000, 21.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][33], -250);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][33], true);

    gPTDs[playerid][34] = CreatePlayerTextDraw(playerid, 181.899, 262.596, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][34], 14.699, 16.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][34], 808464639);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][34], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][34], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][34], "CharacterMaker_IncDecYearsOld", "i", 1);

    gPTDs[playerid][35] = CreatePlayerTextDraw(playerid, 189.597, 267.000, ">");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][35], 0.108, 0.759);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][35], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][35], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][35], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][35], true);

    gPTDs[playerid][36] = CreatePlayerTextDraw(playerid, 188.498, 269.596, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][36], 1.399, 1.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][36], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][36], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][36], true);

    gPTDs[playerid][37] = CreatePlayerTextDraw(playerid, 85.899, 262.596, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][37], 14.699, 16.200);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][37], 808464639);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][37], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][37], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][37], "CharacterMaker_IncDecYearsOld", "i", 0);

    gPTDs[playerid][38] = CreatePlayerTextDraw(playerid, 93.196, 267.000, "<");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][38], 0.108, 0.759);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][38], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][38], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][38], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][38], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][38], true);

    gPTDs[playerid][39] = CreatePlayerTextDraw(playerid, 92.899, 269.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][39], 1.199, 1.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][39], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][39], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][39], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][39], true);

    gPTDs[playerid][40] = CreatePlayerTextDraw(playerid, 96.000, 292.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][40], 90.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][40], 861463807);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][40], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][40], true);

    gPTDs[playerid][41] = CreatePlayerTextDraw(playerid, 90.798, 286.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][41], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][41], 861463807);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][41], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][41], true);

    gPTDs[playerid][42] = CreatePlayerTextDraw(playerid, 180.695, 286.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][42], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][42], 861463807);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][42], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][42], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][42], true);

    gPTDs[playerid][43] = CreatePlayerTextDraw(playerid, 90.798, 305.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][43], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][43], 861463807);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][43], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][43], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][43], true);

    gPTDs[playerid][44] = CreatePlayerTextDraw(playerid, 180.695, 305.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][44], 10.597, 11.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][44], 861463807);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][44], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][44], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][44], true);

    gPTDs[playerid][45] = CreatePlayerTextDraw(playerid, 96.000, 287.997, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][45], 90.000, 26.700);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][45], 861463807);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][45], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][45], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][45], true);

    gPTDs[playerid][46] = CreatePlayerTextDraw(playerid, 92.599, 292.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][46], 97.000, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][46], 861463807);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][46], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][46], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][46], true);

    gPTDs[playerid][47] = CreatePlayerTextDraw(playerid, 141.100, 297.998, "CRIAR_PERSONAGEM");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][47], 0.129, 0.730);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][47], 8.000, 90.099);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][47], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][47], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][47], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][47], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][47], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][47], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][47], "CharacterMaker_OnClickFinish");

    gPTDs[playerid][48] = CreatePlayerTextDraw(playerid, 100.899, 292.596, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][48], 81.000, 21.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][48], 1534781269);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][48], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][48], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][48], true);

    gPTDs[playerid][49] = CreatePlayerTextDraw(playerid, 17.000, 24.000, "Dica");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][49], 0.158, 0.850);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][49], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][49], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][49], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][49], true);

    gPTDs[playerid][50] = CreatePlayerTextDraw(playerid, 17.200, 32.500, "Pense_bem_se_o_nome_do_seu");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][50], 0.100, 0.610);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][50], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][50], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][50], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][50], true);

    gPTDs[playerid][51] = CreatePlayerTextDraw(playerid, 17.200, 37.000, "personagem_condiz_com_a");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][51], 0.100, 0.610);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][51], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][51], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][51], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][51], true);

    gPTDs[playerid][52] = CreatePlayerTextDraw(playerid, 17.200, 42.700, "historia_do_mesmo.");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][52], 0.100, 0.610);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][52], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][52], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][52], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][52], true);

    gPTDs[playerid][53] = CreatePlayerTextDraw(playerid, 91.999, 141.397, "Criar_novo");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][53], 0.209, 1.258);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][53], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][53], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][53], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][53], true);

    gPTDs[playerid][54] = CreatePlayerTextDraw(playerid, 92.599, 170.600, "Informacoes_pessoais");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][54], 0.108, 0.689);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][54], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][54], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][54], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][54], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][54], true);

    gPTDs[playerid][55] = CreatePlayerTextDraw(playerid, 133.895, 174.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][55], 55.400, 0.898);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][55], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][55], 1347440895);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][55], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][55], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][55], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][55], true);
}
