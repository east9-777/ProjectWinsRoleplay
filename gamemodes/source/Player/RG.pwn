/*---------------------------------------------------------------------------------------------
 *  File: Player/RG.pwn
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

static PlayerText:gPTDs[MAX_PLAYERS][61];

hook OnPlayerCharLoaded(playerid) {
    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        PlayerRG_Hide(playerid);

    return 1;
}

hook OnCancelDynamicTextDraw(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    if (gPTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        PlayerRG_Hide(playerid);

    return 1;
}

CMD:rg(playerid, params[]) {
    new forplayerid;

    if (sscanf(params, "R(-1)", forplayerid))
        return SendClientMessage(playerid, COLOUR_ERROR, "Use: /rg [Nome/ID]");

    if (forplayerid == -1)
        forplayerid = playerid;

    if (gPTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW)
        PlayerRG_Hide(playerid);
    else
        PlayerRG_Show(forplayerid, playerid);

    return 1;
}

PUBLIC:PlayerRG_Hide(playerid) {
    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
}

PlayerRG_Show(forplayerid, playerid) {
    CreateTDs(forplayerid, playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(forplayerid, gPTDs[forplayerid][i]);

    SelectTextDraw(forplayerid, COLOUR_WINS);
}

static CreateTDs(forplayerid, playerid) {
    gPTDs[forplayerid][0] = CreatePlayerTextDraw(forplayerid, 197.899, 135.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][0], 250.100, 178.000);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][0], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][0], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][0], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][0], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][0], true);

    gPTDs[forplayerid][1] = CreatePlayerTextDraw(forplayerid, 191.699, 128.798, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][1], 13.699, 16.298);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][1], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][1], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][1], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][1], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][1], true);

    gPTDs[forplayerid][2] = CreatePlayerTextDraw(forplayerid, 441.199, 128.798, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][2], 13.699, 16.298);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][2], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][2], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][2], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][2], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][2], true);

    gPTDs[forplayerid][3] = CreatePlayerTextDraw(forplayerid, 191.699, 317.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][3], 13.699, 16.298);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][3], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][3], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][3], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][3], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][3], true);

    gPTDs[forplayerid][4] = CreatePlayerTextDraw(forplayerid, 441.199, 317.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][4], 13.699, 16.298);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][4], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][4], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][4], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][4], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][4], true);

    gPTDs[forplayerid][5] = CreatePlayerTextDraw(forplayerid, 197.899, 131.500, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][5], 250.100, 200.000);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][5], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][5], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][5], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][5], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][5], true);

    gPTDs[forplayerid][6] = CreatePlayerTextDraw(forplayerid, 193.998, 135.598, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][6], 258.500, 190.000);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][6], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][6], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][6], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][6], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][6], true);

    gPTDs[forplayerid][7] = CreatePlayerTextDraw(forplayerid, 204.798, 140.000, "PERFIL RG");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][7], 0.209, 1.279);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][7], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][7], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][7], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][7], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][7], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][7], true);

    gPTDs[forplayerid][8] = CreatePlayerTextDraw(forplayerid, 204.798, 152.100, "Aqui tera todas informacoes do seu personagem");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][8], 0.119, 0.850);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][8], -1313754625);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][8], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][8], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][8], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][8], true);

    gPTDs[forplayerid][9] = CreatePlayerTextDraw(forplayerid, 307.097, 331.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][9], 57.798, -94.899);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][9], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][9], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][9], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][9], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][9], true);

    gPTDs[forplayerid][10] = CreatePlayerTextDraw(forplayerid, 300.399, 233.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][10], 14.000, 16.698);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][10], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][10], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][10], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][10], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][10], true);

    gPTDs[forplayerid][11] = CreatePlayerTextDraw(forplayerid, 358.399, 233.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][11], 14.000, 16.698);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][11], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][11], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][11], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][11], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][11], true);

    gPTDs[forplayerid][12] = CreatePlayerTextDraw(forplayerid, 302.700, 331.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][12], 67.500, -90.099);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][12], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][12], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][12], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][12], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][12], true);

    gPTDs[forplayerid][13] = CreatePlayerTextDraw(forplayerid, 374.098, 331.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][13], 57.799, -116.899);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][13], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][13], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][13], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][13], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][13], true);

    gPTDs[forplayerid][14] = CreatePlayerTextDraw(forplayerid, 367.399, 211.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][14], 14.000, 16.698);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][14], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][14], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][14], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][14], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][14], true);

    gPTDs[forplayerid][15] = CreatePlayerTextDraw(forplayerid, 425.399, 211.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][15], 14.000, 16.698);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][15], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][15], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][15], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][15], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][15], true);

    gPTDs[forplayerid][16] = CreatePlayerTextDraw(forplayerid, 369.700, 331.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][16], 67.500, -112.099);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][16], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][16], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][16], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][16], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][16], true);

    gPTDs[forplayerid][17] = CreatePlayerTextDraw(forplayerid, 336.098, 331.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][17], 57.799, -130.899);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][17], 242482943);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][17], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][17], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][17], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][17], true);

    gPTDs[forplayerid][18] = CreatePlayerTextDraw(forplayerid, 329.399, 197.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][18], 14.000, 16.698);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][18], 242482943);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][18], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][18], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][18], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][18], true);

    gPTDs[forplayerid][19] = CreatePlayerTextDraw(forplayerid, 387.399, 197.899, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][19], 14.000, 16.698);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][19], 242482943);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][19], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][19], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][19], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][19], true);

    gPTDs[forplayerid][20] = CreatePlayerTextDraw(forplayerid, 331.700, 331.299, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][20], 67.500, -126.099);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][20], 242482943);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][20], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][20], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][20], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][20], true);

    gPTDs[forplayerid][21] = CreatePlayerTextDraw(forplayerid, 332.700, 303.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][21], 64.099, 22.698);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][21], 22071039);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][21], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][21], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][21], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][21], true);

    gPTDs[forplayerid][22] = CreatePlayerTextDraw(forplayerid, 285.000, 179.199, "_");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][22], 158.300, 149.699);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][22], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][22], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][22], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][22], 0);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][22], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][22], false);
    PlayerTextDrawSetPreviewModel(forplayerid, gPTDs[forplayerid][22], gPlayers[playerid][sPlayer_Skin]);
    PlayerTextDrawSetPreviewRot(forplayerid, gPTDs[forplayerid][22], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(forplayerid, gPTDs[forplayerid][22], 0, 0);

    gPTDs[forplayerid][23] = CreatePlayerTextDraw(forplayerid, 313.000, 264.000, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][23], 115.198, 67.399);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][23], 242482943);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][23], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][23], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][23], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][23], true);

    gPTDs[forplayerid][24] = CreatePlayerTextDraw(forplayerid, 311.000, 172.399, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][24], 115.198, -40.599);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][24], -240);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][24], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][24], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][24], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][24], true);

    gPTDs[forplayerid][25] = CreatePlayerTextDraw(forplayerid, 206.598, 303.799, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][25], 85.098, 27.399);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][25], -240);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][25], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][25], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][25], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][25], true);

    gPTDs[forplayerid][26] = CreatePlayerTextDraw(forplayerid, 204.300, 175.798, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][26], 78.000, 17.100);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][26], 842150655);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][26], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][26], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][26], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][26], true);

    gPTDs[forplayerid][27] = CreatePlayerTextDraw(forplayerid, 205.199, 176.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][27], 76.400, 14.998);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][27], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][27], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][27], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][27], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][27], true);

    gPTDs[forplayerid][28] = CreatePlayerTextDraw(forplayerid, 209.199, 173.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][28], 39.200, 4.198);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][28], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][28], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][28], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][28], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][28], true);

    gPTDs[forplayerid][29] = CreatePlayerTextDraw(forplayerid, 211.197, 172.899, "NOME_COMPLETO:");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][29], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][29], -2139062017);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][29], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][29], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][29], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][29], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][29], true);

    gPTDs[forplayerid][30] = CreatePlayerTextDraw(forplayerid, 211.197, 180.998, Character_GetName(playerid));
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][30], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][30], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][30], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][30], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][30], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][30], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][30], true);

    gPTDs[forplayerid][31] = CreatePlayerTextDraw(forplayerid, 204.300, 198.798, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][31], 78.000, 17.100);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][31], 842150655);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][31], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][31], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][31], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][31], true);

    gPTDs[forplayerid][32] = CreatePlayerTextDraw(forplayerid, 205.199, 199.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][32], 76.400, 14.998);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][32], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][32], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][32], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][32], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][32], true);

    gPTDs[forplayerid][33] = CreatePlayerTextDraw(forplayerid, 209.199, 196.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][33], 29.700, 4.198);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][33], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][33], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][33], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][33], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][33], true);

    gPTDs[forplayerid][34] = CreatePlayerTextDraw(forplayerid, 211.197, 195.899, "PASSAPORTE:");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][34], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][34], -2139062017);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][34], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][34], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][34], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][34], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][34], true);

    gPTDs[forplayerid][35] = CreatePlayerTextDraw(forplayerid, 211.197, 203.998, "%d", gPlayers[playerid][sPlayer_CharDBID]);
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][35], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][35], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][35], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][35], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][35], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][35], true);

    gPTDs[forplayerid][36] = CreatePlayerTextDraw(forplayerid, 204.300, 221.798, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][36], 78.000, 17.100);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][36], 842150655);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][36], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][36], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][36], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][36], true);

    gPTDs[forplayerid][37] = CreatePlayerTextDraw(forplayerid, 205.199, 222.899, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][37], 76.400, 14.998);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][37], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][37], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][37], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][37], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][37], true);

    gPTDs[forplayerid][38] = CreatePlayerTextDraw(forplayerid, 209.199, 219.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][38], 23.899, 4.198);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][38], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][38], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][38], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][38], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][38], true);

    gPTDs[forplayerid][39] = CreatePlayerTextDraw(forplayerid, 211.197, 218.899, "EMPREGO:");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][39], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][39], -2139062017);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][39], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][39], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][39], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][39], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][39], true);

    gPTDs[forplayerid][40] = CreatePlayerTextDraw(forplayerid, 211.197, 226.998, "TODO");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][40], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][40], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][40], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][40], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][40], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][40], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][40], true);

    gPTDs[forplayerid][41] = CreatePlayerTextDraw(forplayerid, 204.300, 244.798, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][41], 78.000, 17.100);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][41], 842150655);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][41], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][41], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][41], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][41], true);

    gPTDs[forplayerid][42] = CreatePlayerTextDraw(forplayerid, 205.199, 245.798, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][42], 76.400, 15.399);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][42], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][42], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][42], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][42], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][42], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][42], true);

    gPTDs[forplayerid][43] = CreatePlayerTextDraw(forplayerid, 209.199, 242.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][43], 34.900, 4.198);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][43], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][43], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][43], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][43], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][43], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][43], true);

    gPTDs[forplayerid][44] = CreatePlayerTextDraw(forplayerid, 211.197, 241.899, "ORGANIZACAO:");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][44], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][44], -2139062017);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][44], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][44], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][44], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][44], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][44], true);

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    if (orgID != kOrganisation_InvalidID)
        gPTDs[forplayerid][45] = CreatePlayerTextDraw(forplayerid, 211.197, 249.998, gOrganisations[orgID][sOrganisation_Name]);
    else
        gPTDs[forplayerid][45] = CreatePlayerTextDraw(forplayerid, 211.197, 249.998, "Nenhuma");

    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][45], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][45], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][45], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][45], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][45], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][45], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][45], true);

    gPTDs[forplayerid][46] = CreatePlayerTextDraw(forplayerid, 204.300, 268.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][46], 78.000, 17.100);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][46], 842150655);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][46], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][46], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][46], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][46], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][46], true);

    gPTDs[forplayerid][47] = CreatePlayerTextDraw(forplayerid, 205.199, 269.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][47], 76.400, 15.298);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][47], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][47], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][47], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][47], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][47], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][47], true);

    gPTDs[forplayerid][48] = CreatePlayerTextDraw(forplayerid, 209.199, 266.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][48], 28.299, 4.198);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][48], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][48], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][48], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][48], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][48], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][48], true);

    gPTDs[forplayerid][49] = CreatePlayerTextDraw(forplayerid, 211.197, 265.899, "DIAMANTES:");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][49], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][49], -2139062017);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][49], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][49], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][49], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][49], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][49], true);

    gPTDs[forplayerid][50] = CreatePlayerTextDraw(forplayerid, 211.197, 273.998, "%d", gPlayers[playerid][sPlayer_Diamonds]);
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][50], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][50], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][50], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][50], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][50], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][50], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][50], true);

    gPTDs[forplayerid][51] = CreatePlayerTextDraw(forplayerid, 204.300, 292.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][51], 78.000, 17.100);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][51], 842150655);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][51], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][51], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][51], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][51], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][51], true);

    gPTDs[forplayerid][52] = CreatePlayerTextDraw(forplayerid, 205.199, 293.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][52], 76.400, 15.298);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][52], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][52], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][52], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][52], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][52], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][52], true);

    gPTDs[forplayerid][53] = CreatePlayerTextDraw(forplayerid, 209.199, 290.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][53], 51.900, 4.198);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][53], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][53], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][53], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][53], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][53], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][53], true);

    gPTDs[forplayerid][54] = CreatePlayerTextDraw(forplayerid, 211.197, 289.899, "VINCULADO/ID DISCORD:");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][54], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][54], -2139062017);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][54], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][54], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][54], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][54], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][54], true);

    gPTDs[forplayerid][55] = CreatePlayerTextDraw(forplayerid, 211.197, 297.998, "%d", gPlayers[playerid][sPlayer_Discord]);
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][55], 0.119, 0.740);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][55], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][55], -1);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][55], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][55], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][55], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][55], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][55], true);

    gPTDs[forplayerid][56] = CreatePlayerTextDraw(forplayerid, 432.699, 133.300, "LD_BEAT:chit");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][56], 18.100, 21.700);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][56], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][56], 1077952767);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][56], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][56], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][56], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][56], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][56], true);
    PlayerTextDrawSetSelectable(forplayerid, gPTDs[forplayerid][56], true);
    PlayerTextDrawSetClick(forplayerid, gPTDs[forplayerid][56], "PlayerRG_Hide");

    gPTDs[forplayerid][57] = CreatePlayerTextDraw(forplayerid, 441.799, 140.399, "X");
    PlayerTextDrawLetterSize(forplayerid, gPTDs[forplayerid][57], 0.150, 0.779);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][57], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][57], -1313754625);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][57], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][57], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][57], 150);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][57], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][57], true);

    gPTDs[forplayerid][58] = CreatePlayerTextDraw(forplayerid, 204.699, 165.399, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][58], 47.798, 1.500);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][58], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][58], 656877567);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][58], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][58], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][58], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][58], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][58], true);

    gPTDs[forplayerid][59] = CreatePlayerTextDraw(forplayerid, 244.899, 165.399, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][59], 2.599, 1.500);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][59], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][59], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][59], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][59], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][59], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][59], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][59], true);

    gPTDs[forplayerid][60] = CreatePlayerTextDraw(forplayerid, 249.098, 165.399, "LD_SPAC:white");
    PlayerTextDrawTextSize(forplayerid, gPTDs[forplayerid][60], 1.600, 1.500);
    PlayerTextDrawAlignment(forplayerid, gPTDs[forplayerid][60], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(forplayerid, gPTDs[forplayerid][60], 454761471);
    PlayerTextDrawSetShadow(forplayerid, gPTDs[forplayerid][60], 0);
    PlayerTextDrawSetOutline(forplayerid, gPTDs[forplayerid][60], 0);
    PlayerTextDrawBackgroundColour(forplayerid, gPTDs[forplayerid][60], 255);
    PlayerTextDrawFont(forplayerid, gPTDs[forplayerid][60], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(forplayerid, gPTDs[forplayerid][60], true);

    return 1;
}
