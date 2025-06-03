/*---------------------------------------------------------------------------------------------
 *  File: General/JobAgency.pwn
 *  Created at: 01/06/2025 19:14
 *
 *  Code Copyright © Fabricio Nascimento <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static PlayerText:gPTDs[MAX_PLAYERS][39];

static CreateTDs(playerid) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, 173.000, 137.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][0], 280.000, 244.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 165.699, 130.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][1], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 444.497, 130.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][2], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 165.699, 369.299, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 444.497, 369.299, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 173.000, 133.399, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 280.000, 252.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 168.397, 140.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 288.898, 237.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 176.100, 140.598, "Empregos Contratando");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][7], 0.149, 1.039);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 176.100, 150.897, "Agencia de empregos");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][8], 0.128, 0.889);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], -1296911617);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 182.500, 170.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 265.100, 16.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 1027423743);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 175.800, 161.599, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 26.700, 35.199);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 173.499, 162.399, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][11], 27.400, 33.699);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], 1027423743);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 170.100, 167.399, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][12], 34.000, 36.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][12], 123);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][12], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][12], 0, 0);

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 178.500, 190.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][13], 21.899, 16.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], 757935615);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 204.199, 174.000, "%s", Character_GetName(playerid));
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][14], 0.119, 0.879);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 248.199, 174.399, "/ Emprego Atual:");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][15], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], 1886417151);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 283.200, 174.399, "Desempregado");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][16], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 399.600, 174.399, "Seu Level:");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][17], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], 1886417151);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 421.799, 174.399, "Lvl 000");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][18], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 181.998, 197.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 73.199, 40.900);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 842150655);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 176.098, 195.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 12.697, 16.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 842150655);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 248.699, 195.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][21], 12.697, 16.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], 842150655);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], true);

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 178.199, 204.100, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][22], 81.199, 38.199);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], 842150655);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 184.399, 202.899, "Delivery Ls");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][23], 0.140, 0.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 184.399, 211.399, "Los Santos");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][24], 0.108, 0.829);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], -1263225601);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 178.199, 224.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][25], 81.199, 24.499);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], 993737727);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 239.200, 200.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][26], 17.200, 20.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], -640034305);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);

    gPTDs[playerid][27] = CreatePlayerTextDraw(playerid, 247.699, 206.699, "10");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][27], 0.150, 0.829);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][27], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][27], 724249599);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][27], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][27], true);

    gPTDs[playerid][28] = CreatePlayerTextDraw(playerid, 184.399, 227.399, "Salario");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][28], 0.140, 0.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][28], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][28], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][28], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][28], true);

    gPTDs[playerid][29] = CreatePlayerTextDraw(playerid, 184.399, 235.998, "R$ 1.500 - 3.500");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][29], 0.128, 0.800);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][29], -1263225601);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][29], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][29], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][29], true);

    gPTDs[playerid][30] = CreatePlayerTextDraw(playerid, 442.700, 198.098, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][30], 4.599, 164.498);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][30], 623191551);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][30], true);

    gPTDs[playerid][31] = CreatePlayerTextDraw(playerid, 442.700, 198.098, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][31], 4.599, 23.100);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][31], 892679679);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][31], true);

    gPTDs[playerid][32] = CreatePlayerTextDraw(playerid, 215.100, 362.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][32], 16.798, 20.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][32], 993737727);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][32], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][32], true);

    gPTDs[playerid][33] = CreatePlayerTextDraw(playerid, 173.899, 362.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][33], 16.798, 20.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][33], 993737727);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][33], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][33], true);

    gPTDs[playerid][34] = CreatePlayerTextDraw(playerid, 223.899, 368.898, ">");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][34], 0.140, 0.829);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][34], -1.399, 0.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][34], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][34], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][34], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][34], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][34], true);

    gPTDs[playerid][35] = CreatePlayerTextDraw(playerid, 181.899, 368.898, "<");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][35], 0.140, 0.829);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][35], -1.399, 0.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][35], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][35], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][35], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][35], true);

    gPTDs[playerid][36] = CreatePlayerTextDraw(playerid, 202.899, 368.898, "1/5");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][36], 0.140, 0.829);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][36], -1.399, 0.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][36], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][36], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][36], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][36], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][36], true);

    gPTDs[playerid][37] = CreatePlayerTextDraw(playerid, 457.299, 144.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][37], -30.799, 12.199);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][37], -633783809);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][37], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][37], true);

    gPTDs[playerid][38] = CreatePlayerTextDraw(playerid, 442.299, 146.397, "Fechar");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][38], 0.128, 0.879);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][38], 7.000, 96.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][38], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][38], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][38], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][38], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][38], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][38], true);

    PlayerTextDrawSetClick(playerid, gPTDs[playerid][38], "OnPlayerClickExit");

    return 1;
}

PUBLIC:OnPlayerClickExit(playerid, index) {
    for (new i; i < sizeof gPTDs[]; i++)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

static Interaction_OpenMenu(playerid) {
    CreateTDs(playerid);

    for (new i; i < sizeof gPTDs[]; i++)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    SelectTextDraw(playerid, 0);
}

static OnPlayerApproachMenu(playerid) {
    Interactable_AddToMenu(playerid, true, "Abrir menu", __addressof(Interaction_OpenMenu), 0);
}

static OnPlayerApproachEnterExit(playerid, vehicleid, bool:enter) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return 1;

    if (enter) {
        SetPlayerVirtualWorld(playerid, 1);
        SetPlayerPos(playerid, 1863.0254, -1864.8688, 966.4348);
    }
    else {
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, 1310.1656, -1368.5676, 13.5509);
    }

    return 1;
}

hook OnGameModeInit() {
    format(gHugeBuffer, kHugeBufferLength, "{0086FF}Clique {FFFFFF}'Y' {0086FF}Para Acessar Menu Da Agencia de Emprego");
    new menuLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1869.0516, -1861.9775, 966.4348, 15.0, .worldid = 0);

    format(gHugeBuffer, kHugeBufferLength, "{0086FF} Clique {FFFFFF}'Y' {0086FF} Para Entrar na Agencia");
    new enterLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1310.1656,-1368.5676,13.5509, 15.0, .worldid = 0);

    format(gHugeBuffer, kHugeBufferLength, "{0086FF}Clique {FFFFFF}'Y' {0086FF}Para Sair da Agencia");
    new leaveLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1863.0254, -1864.8688, 966.4348, 15.0, .worldid = 0);

    Interactable_Register(__addressof(OnPlayerApproachMenu), STREAMER_TYPE_3D_TEXT_LABEL, menuLabel, false);
    Interactable_Register(__addressof(OnPlayerApproachEnterExit), STREAMER_TYPE_3D_TEXT_LABEL, enterLabel, true);
    Interactable_Register(__addressof(OnPlayerApproachEnterExit), STREAMER_TYPE_3D_TEXT_LABEL, leaveLabel, false);

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    gPTDs[playerid][0] = INVALID_PLAYER_TEXT_DRAW;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPTDs[playerid][0] != INVALID_PLAYER_TEXT_DRAW) {
        for (new i; i < sizeof gPTDs[]; i++)
            PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);
    }

    return 1;
}
