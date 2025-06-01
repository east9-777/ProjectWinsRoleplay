/*---------------------------------------------------------------------------------------------
 *  File: General/Agency.pwn
 *  Created at: 01/06/2025 19:14
 *
 *  Code Copyright © Switch Developer <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>


static PlayerText: m_pTDsAgency[MAX_PLAYERS][39];


CMD:teleportmap(playerid) {
    SetPlayerPos(playerid, 1882.1076, -1851.9176, 965.4503);
    return 1;
}
static CreateTDs(playerid) {
    m_pTDsAgency[playerid][0] = CreatePlayerTextDraw(playerid, 173.000, 137.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][0], 280.000, 244.000);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][0], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][0], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][0], true);

    m_pTDsAgency[playerid][1] = CreatePlayerTextDraw(playerid, 165.699, 130.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][1], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][1], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][1], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][1], true);

    m_pTDsAgency[playerid][2] = CreatePlayerTextDraw(playerid, 444.497, 130.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][2], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][2], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][2], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][2], true);

    m_pTDsAgency[playerid][3] = CreatePlayerTextDraw(playerid, 165.699, 369.299, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][3], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][3], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][3], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][3], true);

    m_pTDsAgency[playerid][4] = CreatePlayerTextDraw(playerid, 444.497, 369.299, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][4], 15.498, 19.399);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][4], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][4], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][4], true);

    m_pTDsAgency[playerid][5] = CreatePlayerTextDraw(playerid, 173.000, 133.399, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][5], 280.000, 252.000);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][5], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][5], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][5], true);

    m_pTDsAgency[playerid][6] = CreatePlayerTextDraw(playerid, 168.397, 140.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][6], 288.898, 237.798);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][6], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][6], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][6], true);

    m_pTDsAgency[playerid][7] = CreatePlayerTextDraw(playerid, 176.100, 140.598, "Empregos Contratando");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][7], 0.149, 1.039);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][7], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][7], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][7], true);

    m_pTDsAgency[playerid][8] = CreatePlayerTextDraw(playerid, 176.100, 150.897, "Agencia de empregos");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][8], 0.128, 0.889);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][8], -1296911617);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][8], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][8], true);

    m_pTDsAgency[playerid][9] = CreatePlayerTextDraw(playerid, 182.500, 170.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][9], 265.100, 16.899);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][9], 1027423743);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][9], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][9], true);

    m_pTDsAgency[playerid][10] = CreatePlayerTextDraw(playerid, 175.800, 161.599, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][10], 26.700, 35.199);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][10], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][10], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][10], true);

    m_pTDsAgency[playerid][11] = CreatePlayerTextDraw(playerid, 173.499, 162.399, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][11], 27.400, 33.699);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][11], 1027423743);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][11], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][11], true);

    m_pTDsAgency[playerid][12] = CreatePlayerTextDraw(playerid, 170.100, 167.399, "_");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][12], 34.000, 36.000);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][12], 0);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][12], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][12], false);
    PlayerTextDrawSetPreviewModel(playerid, m_pTDsAgency[playerid][12], 123);
    PlayerTextDrawSetPreviewRot(playerid, m_pTDsAgency[playerid][12], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, m_pTDsAgency[playerid][12], 0, 0);

    m_pTDsAgency[playerid][13] = CreatePlayerTextDraw(playerid, 178.500, 190.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][13], 21.899, 16.899);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][13], 757935615);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][13], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][13], true);

    m_pTDsAgency[playerid][14] = CreatePlayerTextDraw(playerid, 204.199, 174.000, "%s", Character_GetName(playerid));
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][14], 0.119, 0.879);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][14], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][14], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][14], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][14], true);

    m_pTDsAgency[playerid][15] = CreatePlayerTextDraw(playerid, 248.199, 174.399, "/ Emprego Atual:");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][15], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][15], 1886417151);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][15], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][15], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][15], true);

    m_pTDsAgency[playerid][16] = CreatePlayerTextDraw(playerid, 283.200, 174.399, "Desempregado");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][16], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][16], -1313754625);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][16], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][16], true);

    m_pTDsAgency[playerid][17] = CreatePlayerTextDraw(playerid, 399.600, 174.399, "Seu Level:");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][17], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][17], 1886417151);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][17], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][17], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][17], true);

    m_pTDsAgency[playerid][18] = CreatePlayerTextDraw(playerid, 421.799, 174.399, "Lvl 000");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][18], 0.119, 0.779);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][18], -1313754625);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][18], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][18], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][18], true);

    m_pTDsAgency[playerid][19] = CreatePlayerTextDraw(playerid, 181.998, 197.998, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][19], 73.199, 40.900);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][19], 842150655);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][19], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][19], true);

    m_pTDsAgency[playerid][20] = CreatePlayerTextDraw(playerid, 176.098, 195.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][20], 12.697, 16.597);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][20], 842150655);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][20], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][20], true);

    m_pTDsAgency[playerid][21] = CreatePlayerTextDraw(playerid, 248.699, 195.298, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][21], 12.697, 16.597);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][21], 842150655);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][21], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][21], true);

    m_pTDsAgency[playerid][22] = CreatePlayerTextDraw(playerid, 178.199, 204.100, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][22], 81.199, 38.199);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][22], 842150655);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][22], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][22], true);

    m_pTDsAgency[playerid][23] = CreatePlayerTextDraw(playerid, 184.399, 202.899, "Delivery Ls");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][23], 0.140, 0.899);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][23], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][23], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][23], true);

    m_pTDsAgency[playerid][24] = CreatePlayerTextDraw(playerid, 184.399, 211.399, "Los Santos");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][24], 0.108, 0.829);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][24], -1263225601);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][24], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][24], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][24], true);

    m_pTDsAgency[playerid][25] = CreatePlayerTextDraw(playerid, 178.199, 224.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][25], 81.199, 24.499);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][25], 993737727);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][25], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][25], true);
    PlayerTextDrawSetSelectable(playerid, m_pTDsAgency[playerid][25], true);

    m_pTDsAgency[playerid][26] = CreatePlayerTextDraw(playerid, 239.200, 200.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][26], 17.200, 20.899);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][26], -640034305);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][26], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][26], true);

    m_pTDsAgency[playerid][27] = CreatePlayerTextDraw(playerid, 247.699, 206.699, "10");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][27], 0.150, 0.829);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][27], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][27], 724249599);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][27], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][27], true);

    m_pTDsAgency[playerid][28] = CreatePlayerTextDraw(playerid, 184.399, 227.399, "Salario");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][28], 0.140, 0.899);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][28], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][28], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][28], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][28], true);

    m_pTDsAgency[playerid][29] = CreatePlayerTextDraw(playerid, 184.399, 235.998, "R$ 1.500 - 3.500");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][29], 0.128, 0.800);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][29], -1263225601);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][29], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][29], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][29], true);

    m_pTDsAgency[playerid][30] = CreatePlayerTextDraw(playerid, 442.700, 198.098, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][30], 4.599, 164.498);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][30], 623191551);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][30], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][30], true);

    m_pTDsAgency[playerid][31] = CreatePlayerTextDraw(playerid, 442.700, 198.098, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][31], 4.599, 23.100);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][31], 892679679);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][31], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][31], true);

    m_pTDsAgency[playerid][32] = CreatePlayerTextDraw(playerid, 215.100, 362.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][32], 16.798, 20.298);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][32], 993737727);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][32], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][32], true);
    PlayerTextDrawSetSelectable(playerid, m_pTDsAgency[playerid][32], true);

    m_pTDsAgency[playerid][33] = CreatePlayerTextDraw(playerid, 173.899, 362.699, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][33], 16.798, 20.298);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][33], 993737727);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][33], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][33], true);
    PlayerTextDrawSetSelectable(playerid, m_pTDsAgency[playerid][33], true);

    m_pTDsAgency[playerid][34] = CreatePlayerTextDraw(playerid, 223.899, 368.898, ">");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][34], 0.140, 0.829);
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][34], -1.399, 0.000);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][34], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][34], -1313754625);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][34], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][34], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][34], true);

    m_pTDsAgency[playerid][35] = CreatePlayerTextDraw(playerid, 181.899, 368.898, "<");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][35], 0.140, 0.829);
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][35], -1.399, 0.000);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][35], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][35], -1313754625);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][35], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][35], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][35], true);

    m_pTDsAgency[playerid][36] = CreatePlayerTextDraw(playerid, 202.899, 368.898, "1/5");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][36], 0.140, 0.829);
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][36], -1.399, 0.000);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][36], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][36], -1313754625);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][36], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][36], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][36], true);

    m_pTDsAgency[playerid][37] = CreatePlayerTextDraw(playerid, 457.299, 144.699, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][37], -30.799, 12.199);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][37], -633783809);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][37], 255);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][37], true);

    m_pTDsAgency[playerid][38] = CreatePlayerTextDraw(playerid, 442.299, 146.397, "Fechar");
    PlayerTextDrawLetterSize(playerid, m_pTDsAgency[playerid][38], 0.128, 0.879);
    PlayerTextDrawTextSize(playerid, m_pTDsAgency[playerid][38], 7.000, 96.000);
    PlayerTextDrawAlignment(playerid, m_pTDsAgency[playerid][38], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, m_pTDsAgency[playerid][38], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDsAgency[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDsAgency[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDsAgency[playerid][38], 150);
    PlayerTextDrawFont(playerid, m_pTDsAgency[playerid][38], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDsAgency[playerid][38], true);
    PlayerTextDrawSetSelectable(playerid, m_pTDsAgency[playerid][38], true);

    PlayerTextDrawSetClick(playerid, m_pTDsAgency[playerid][38], "OnPlayerClickMenuAgency", "i", 0);
    for (new i = 0; i < sizeof m_pTDsAgency[]; i++) 
        PlayerTextDrawShow(playerid, m_pTDsAgency[playerid][i]);

    SelectTextDraw(playerid, 0);
    return 1;
}
PUBLIC:OnPlayerClickMenuAgency(playerid, index) {

    if (index == 0) {
        for (new i = 0; i < sizeof m_pTDsAgency[]; i++) {
            PlayerTextDrawDestroy(playerid, m_pTDsAgency[playerid][i]);
            m_pTDsAgency[playerid][0] = INVALID_PLAYER_TEXT_DRAW;
        }
    }

    return 1;
}
static OnPlayerInteractionAgency(playerid) {
    CreateTDs(playerid);
}
static OnPlayerApproachIntMenu(playerid) {
    Interactable_AddToMenu(playerid, true, "Abrir Menu", __addressof(OnPlayerInteractionAgency), 0);
}
static OnPlayerApproachIntbl(playerid, vehicleid, bool:enter) {
    if (vehicleid != INVALID_VEHICLE_ID) 
        return 1;

    if (enter) 
        SetPlayerPos(playerid, 1863.0254, -1864.8688, 966.4348);
    else
        SetPlayerPos(playerid, 1310.1656, -1368.5676, 13.5509);
    
    return 1;
}
hook OnGameModeInit() {
    format(gHugeBuffer, kHugeBufferLength, "{0086FF}Clique {FFFFFF}'Y' {0086FF}Para Acessar Menu Da Agencia de Emprego");
    new menuLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1869.0516, -1861.9775, 966.4348, 15.0, .worldid = 0);

    format(gHugeBuffer, kHugeBufferLength, "{0086FF} Clique {FFFFFF}'Y' {0086FF} Para Entrar na Agencia");
    new enterLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1310.1656,-1368.5676,13.5509, 15.0, .worldid = 0);

    format(gHugeBuffer, kHugeBufferLength, "{0086FF}Clique {FFFFFF}'Y' {0086FF}Para Sair da Agencia");
    new leaveLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1863.0254, -1864.8688, 966.4348, 15.0, .worldid = 0);

    Interactable_Register(__addressof(OnPlayerApproachIntMenu), STREAMER_TYPE_3D_TEXT_LABEL, menuLabel, false);
    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, enterLabel, true);
    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, leaveLabel, false);
    
    return 1;
}
