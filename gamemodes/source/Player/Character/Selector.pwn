/*---------------------------------------------------------------------------------------------
 *  File: Player/Character/Selector.pwn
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

static PlayerText:gPBackgroundTDs[MAX_PLAYERS][18];
static PlayerText:gPSlotsTDs[MAX_PLAYERS][kPlayer_MaxNumChars][17];

static gPCurSlotID[MAX_PLAYERS];

CharacterSelector_Show(playerid) {
    gPCurSlotID[playerid] = -1;

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "SELECT ID, Name, Skin FROM Characters WHERE OwnerID=%d;",
        gPlayers[playerid][sPlayer_DBID]
    );

    mysql_tquery(gDBHandle, gQuery, "CharacterSelector_OnInfoLoaded", "i", playerid);

    CreateBackgroundTDs(playerid);

    for (new i; i < sizeof gPBackgroundTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPBackgroundTDs[playerid][i]);
}

PUBLIC:CharacterSelector_OnInfoLoaded(playerid) {
    new charsCount;
    cache_get_row_count(charsCount);

    new charDBID;
    new skinID;

    for (new i; i < charsCount; ++i) {
        cache_get_value_index_int(i, 0, charDBID);
        cache_get_value_index(i, 1, gHugeBuffer);
        cache_get_value_index_int(i, 2, skinID);

        CreateSlotTDs(
            playerid,
            gPSlotsTDs[playerid][i],
            i,
            charDBID,
            gHugeBuffer,
            skinID
        );

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][i][j]);
    }

    for (; charsCount < kPlayer_MaxNumChars; ++charsCount) {
        CreateSlotTDs(
            playerid,
            gPSlotsTDs[playerid][charsCount],
            charsCount,
            kCharacter_InvalidDBID,
            "Criar personagem",
            23
        );

        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][charsCount][j]);
    }

    SelectTextDraw(playerid, 0);
}

PUBLIC:CharacterSelector_OnClickSlot(playerid, slotID, charDBID, const name[], skinID) {
    SetPVarInt(playerid, "CharDBID", charDBID);

    if (charDBID != kCharacter_InvalidDBID) {
        PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][17], "ENTRAR NA CIDADE");

        SetActorSkin(gPCharActor[playerid], skinID);
        SetActorVirtualWorld(gPCharActor[playerid], World_GetIDForPlayer(playerid));

        UpdateDynamic3DTextLabelText(gPCharNameLabel[playerid], COLOUR_WHITE, name);
    }
    else {
        PlayerTextDrawSetString(playerid, gPBackgroundTDs[playerid][17], "CRIAR PERSONAGEM");

        SetActorVirtualWorld(gPCharActor[playerid], kWorld_InvisibleID);

        UpdateDynamic3DTextLabelText(gPCharNameLabel[playerid], COLOUR_WHITE, "");
    }

    new prevSlotID = gPCurSlotID[playerid];
    gPCurSlotID[playerid] = slotID;

    if (prevSlotID != -1) {
        for (new i; i < sizeof gPSlotsTDs[][]; ++i)
            PlayerTextDrawHide(playerid, gPSlotsTDs[playerid][prevSlotID][i]);

        for (new i; i < 7; ++i)
            PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][prevSlotID][i], 252711423);

        for (new i; i < sizeof gPSlotsTDs[][]; ++i)
            PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][prevSlotID][i]);
    }

    for (new i; i < sizeof gPSlotsTDs[][]; ++i)
        PlayerTextDrawHide(playerid, gPSlotsTDs[playerid][slotID][i]);

    for (new i; i < 7; ++i)
        PlayerTextDrawColour(playerid, gPSlotsTDs[playerid][slotID][i], 0x191A1BFF);

    for (new i; i < sizeof gPSlotsTDs[][]; ++i)
        PlayerTextDrawShow(playerid, gPSlotsTDs[playerid][slotID][i]);

    return 1;
}

PUBLIC:CharacterSelector_OnClickEnter(playerid) {
    if (gPCurSlotID[playerid] == -1)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO SELECIONOU UM SLOT");

    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPBackgroundTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPBackgroundTDs[playerid][i]);

    for (new i; i < kPlayer_MaxNumChars; ++i) {
        for (new j; j < sizeof gPSlotsTDs[][]; ++j)
            PlayerTextDrawDestroy(playerid, gPSlotsTDs[playerid][i][j]);
    }

    new charDBID = GetPVarInt(playerid, "CharDBID");

    if (charDBID == kCharacter_InvalidDBID)
        CharacterMaker_Show(playerid);
    else
        Character_LoadToPlayer(playerid, charDBID);

    DeletePVar(playerid, "CharDBID");

    return 1;
}

static CreateBackgroundTDs(playerid) {
    gPBackgroundTDs[playerid][0] = CreatePlayerTextDraw(playerid, 109.100, 161.599, "SELECAO_DE");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][0], 0.170, 1.060);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][0], -144);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][0], true);

    gPBackgroundTDs[playerid][1] = CreatePlayerTextDraw(playerid, 109.399, 170.199, "PERSONAGEM");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][1], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][1], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][1], true);

    gPBackgroundTDs[playerid][2] = CreatePlayerTextDraw(playerid, 109.100, 190.499, "Escolha qual personagem queira entrar na cidade abaixo.");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][2], 0.119, 0.780);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][2], -103);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][2], true);

    gPBackgroundTDs[playerid][3] = CreatePlayerTextDraw(playerid, 525.000, 399.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][3], 92.299, 27.800);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][3], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][3], true);
    PlayerTextDrawSetSelectable(playerid, gPBackgroundTDs[playerid][3], true);
    PlayerTextDrawSetClick(playerid, gPBackgroundTDs[playerid][3], "CharacterSelector_OnClickEnter");

    gPBackgroundTDs[playerid][4] = CreatePlayerTextDraw(playerid, 517.799, 390.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][4], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][4], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][4], true);

    gPBackgroundTDs[playerid][5] = CreatePlayerTextDraw(playerid, 610.299, 390.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][5], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][5], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][5], true);

    gPBackgroundTDs[playerid][6] = CreatePlayerTextDraw(playerid, 517.799, 412.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][6], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][6], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][6], true);

    gPBackgroundTDs[playerid][7] = CreatePlayerTextDraw(playerid, 610.299, 412.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][7], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][7], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][7], true);

    gPBackgroundTDs[playerid][8] = CreatePlayerTextDraw(playerid, 525.000, 393.600, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][8], 92.299, 33.600);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][8], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][8], true);

    gPBackgroundTDs[playerid][9] = CreatePlayerTextDraw(playerid, 520.200, 399.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][9], 101.700, 22.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][9], 242482943);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][9], true);

    gPBackgroundTDs[playerid][10] = CreatePlayerTextDraw(playerid, 526.000, 400.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][10], 89.700, 25.200);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][10], 406812159);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][10], true);

    gPBackgroundTDs[playerid][11] = CreatePlayerTextDraw(playerid, 518.799, 391.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][11], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][11], 406812159);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][11], true);

    gPBackgroundTDs[playerid][12] = CreatePlayerTextDraw(playerid, 609.299, 391.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][12], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][12], 406812159);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][12], true);

    gPBackgroundTDs[playerid][13] = CreatePlayerTextDraw(playerid, 518.799, 411.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][13], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][13], 406812159);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][13], true);

    gPBackgroundTDs[playerid][14] = CreatePlayerTextDraw(playerid, 609.299, 411.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][14], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][14], 406812159);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][14], true);

    gPBackgroundTDs[playerid][15] = CreatePlayerTextDraw(playerid, 526.000, 394.600, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][15], 90.299, 31.400);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][15], 406812159);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][15], true);

    gPBackgroundTDs[playerid][16] = CreatePlayerTextDraw(playerid, 521.200, 400.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][16], 99.700, 22.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][16], 406812159);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][16], 255);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][16], true);

    gPBackgroundTDs[playerid][17] = CreatePlayerTextDraw(playerid, 570.199, 405.500, "ENTRAR NA CIDADE");
    PlayerTextDrawLetterSize(playerid, gPBackgroundTDs[playerid][17], 0.150, 0.960);
    PlayerTextDrawTextSize(playerid, gPBackgroundTDs[playerid][17], 3.099, 98.000);
    PlayerTextDrawAlignment(playerid, gPBackgroundTDs[playerid][17], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPBackgroundTDs[playerid][17], -1);
    PlayerTextDrawSetShadow(playerid, gPBackgroundTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPBackgroundTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPBackgroundTDs[playerid][17], 150);
    PlayerTextDrawFont(playerid, gPBackgroundTDs[playerid][17], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPBackgroundTDs[playerid][17], true);
}

static CreateSlotTDs(playerid, PlayerText:dest[], slotID, dbid, const name[], skinID) {
    dest[0] = CreatePlayerTextDraw(playerid, 114.000, 211.000 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, dest[0], 92.299, 27.800);
    PlayerTextDrawAlignment(playerid, dest[0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[0], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[0], 0);
    PlayerTextDrawSetOutline(playerid, dest[0], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[0], 255);
    PlayerTextDrawFont(playerid, dest[0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[0], true);
    PlayerTextDrawSetSelectable(playerid, dest[0], true);
    PlayerTextDrawSetClick(playerid, dest[0], "CharacterSelector_OnClickSlot", "iisi", slotID, dbid, name, skinID);

    dest[1] = CreatePlayerTextDraw(playerid, 106.799, 202.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[1], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[1], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[1], 0);
    PlayerTextDrawSetOutline(playerid, dest[1], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[1], 255);
    PlayerTextDrawFont(playerid, dest[1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[1], true);

    dest[2] = CreatePlayerTextDraw(playerid, 199.299, 202.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[2], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[2], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[2], 0);
    PlayerTextDrawSetOutline(playerid, dest[2], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[2], 255);
    PlayerTextDrawFont(playerid, dest[2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[2], true);

    dest[3] = CreatePlayerTextDraw(playerid, 106.799, 224.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[3], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[3], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[3], 0);
    PlayerTextDrawSetOutline(playerid, dest[3], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[3], 255);
    PlayerTextDrawFont(playerid, dest[3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[3], true);

    dest[4] = CreatePlayerTextDraw(playerid, 199.299, 224.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[4], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[4], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[4], 0);
    PlayerTextDrawSetOutline(playerid, dest[4], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[4], 255);
    PlayerTextDrawFont(playerid, dest[4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[4], true);

    dest[5] = CreatePlayerTextDraw(playerid, 114.000, 205.600 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, dest[5], 92.299, 33.600);
    PlayerTextDrawAlignment(playerid, dest[5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[5], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[5], 0);
    PlayerTextDrawSetOutline(playerid, dest[5], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[5], 255);
    PlayerTextDrawFont(playerid, dest[5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[5], true);

    dest[6] = CreatePlayerTextDraw(playerid, 109.200, 211.000 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, dest[6], 101.700, 22.000);
    PlayerTextDrawAlignment(playerid, dest[6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[6], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[6], 0);
    PlayerTextDrawSetOutline(playerid, dest[6], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[6], 255);
    PlayerTextDrawFont(playerid, dest[6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[6], true);

    dest[7] = CreatePlayerTextDraw(playerid, 115.000, 212.000 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, dest[7], 89.700, 25.200);
    PlayerTextDrawAlignment(playerid, dest[7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[7], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[7], 0);
    PlayerTextDrawSetOutline(playerid, dest[7], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[7], 255);
    PlayerTextDrawFont(playerid, dest[7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[7], true);

    dest[8] = CreatePlayerTextDraw(playerid, 107.799, 203.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[8], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[8], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[8], 0);
    PlayerTextDrawSetOutline(playerid, dest[8], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[8], 255);
    PlayerTextDrawFont(playerid, dest[8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[8], true);

    dest[9] = CreatePlayerTextDraw(playerid, 198.299, 203.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[9], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[9], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[9], 0);
    PlayerTextDrawSetOutline(playerid, dest[9], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[9], 255);
    PlayerTextDrawFont(playerid, dest[9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[9], true);

    dest[10] = CreatePlayerTextDraw(playerid, 107.799, 223.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[10], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[10], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[10], 0);
    PlayerTextDrawSetOutline(playerid, dest[10], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[10], 255);
    PlayerTextDrawFont(playerid, dest[10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[10], true);

    dest[11] = CreatePlayerTextDraw(playerid, 198.299, 223.699 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, dest[11], 13.899, 17.299);
    PlayerTextDrawAlignment(playerid, dest[11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[11], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[11], 0);
    PlayerTextDrawSetOutline(playerid, dest[11], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[11], 255);
    PlayerTextDrawFont(playerid, dest[11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[11], true);

    dest[12] = CreatePlayerTextDraw(playerid, 115.000, 206.600 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, dest[12], 90.299, 31.400);
    PlayerTextDrawAlignment(playerid, dest[12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[12], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[12], 0);
    PlayerTextDrawSetOutline(playerid, dest[12], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[12], 255);
    PlayerTextDrawFont(playerid, dest[12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[12], true);

    dest[13] = CreatePlayerTextDraw(playerid, 110.200, 212.000 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, dest[13], 99.700, 22.000);
    PlayerTextDrawAlignment(playerid, dest[13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[13], 252711423);
    PlayerTextDrawSetShadow(playerid, dest[13], 0);
    PlayerTextDrawSetOutline(playerid, dest[13], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[13], 255);
    PlayerTextDrawFont(playerid, dest[13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, dest[13], true);

    dest[14] = CreatePlayerTextDraw(playerid, 114.499, 212.500 + 40.0 * slotID, "Free Slot");
    PlayerTextDrawLetterSize(playerid, dest[14], 0.119, 0.800);
    PlayerTextDrawAlignment(playerid, dest[14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[14], -1);
    PlayerTextDrawSetShadow(playerid, dest[14], 0);
    PlayerTextDrawSetOutline(playerid, dest[14], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[14], 150);
    PlayerTextDrawFont(playerid, dest[14], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, dest[14], true);

    dest[15] = CreatePlayerTextDraw(playerid, 114.499, 220.300 + 40.0 * slotID, name);
    PlayerTextDrawLetterSize(playerid, dest[15], 0.150, 0.960);
    PlayerTextDrawAlignment(playerid, dest[15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, dest[15], -1869573889);
    PlayerTextDrawSetShadow(playerid, dest[15], 0);
    PlayerTextDrawSetOutline(playerid, dest[15], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[15], 150);
    PlayerTextDrawFont(playerid, dest[15], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, dest[15], true);

    dest[16] = CreatePlayerTextDraw(playerid, 205.199, 217.600 + 40.0 * slotID, "#%04d", dbid);
    PlayerTextDrawLetterSize(playerid, dest[16], 0.150, 0.960);
    PlayerTextDrawAlignment(playerid, dest[16], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, dest[16], 1616929023);
    PlayerTextDrawSetShadow(playerid, dest[16], 0);
    PlayerTextDrawSetOutline(playerid, dest[16], 0);
    PlayerTextDrawBackgroundColour(playerid, dest[16], 150);
    PlayerTextDrawFont(playerid, dest[16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, dest[16], true);
}
