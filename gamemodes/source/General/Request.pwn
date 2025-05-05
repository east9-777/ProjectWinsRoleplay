/*---------------------------------------------------------------------------------------------
 *  File: General/Request.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Fabricio Nascimento <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kRequestResponse_No          0
#define kRequestResponse_Yes         1
#define kRequest_InvalidID           0

static PlayerText:gPTDs[MAX_PLAYERS][10];
static gPProgress[MAX_PLAYERS];
static gPTimer[MAX_PLAYERS];
static gPCurRequestID[MAX_PLAYERS];

hook OnPlayerLogin(playerid) {
    gPCurRequestID[playerid] = kRequest_InvalidID;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPCurRequestID[playerid] != kRequest_InvalidID) {
        CallLocalFunction("OnPlayerRequestResponse", "iii", playerid, gPCurRequestID[playerid], kRequestResponse_No);
        gPCurRequestID[playerid] = kRequest_InvalidID;
    }

    return 1;
}

SendRequestToPlayer(playerid, const message[], const title[]) {
    static s_nonce = 1;

    if (gPCurRequestID[playerid] != kRequest_InvalidID)
        return kRequest_InvalidID;

    new requestid = s_nonce++;

    if (requestid == 0)
        requestid = s_nonce++;

    gPCurRequestID[playerid] = requestid;
    gPProgress[playerid] = 0;

    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, 228.000, 165.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][0], 184.000, 90.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], 454761369);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 228.000, 163.498, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][1], 178.000, 91.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], -222);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 235.798, 170.399, title);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][2], 0.119, 0.718);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 236.000, 189.199, message);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][3], 0.119, 0.838);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 228.000, 165.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 48.400, 17.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 236.000, 209.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 76.499, 22.698);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 274.200, 216.598, "CONFIRMAR");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][6], 0.140, 0.819);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 3.098, 73.299);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][6], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][6], "PlayerRequest_OnResponse", "ii", requestid, kRequestResponse_Yes);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 326.000, 209.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 76.499, 22.698);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 1010580735);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 364.200, 216.598, "CANCELAR");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][8], 0.140, 0.819);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], 3.098, 73.299);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);
    PlayerTextDrawSetSelectable(playerid, gPTDs[playerid][8], true);
    PlayerTextDrawSetClick(playerid, gPTDs[playerid][8], "PlayerRequest_OnResponse", "ii", requestid, kRequestResponse_No);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 229.100, 249.298, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 181.598, 4.198);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

    gPTimer[playerid] = SetPreciseTimer("_PlayerRequest_Update", 75, true, "ii", playerid, requestid);

    SelectTextDraw(playerid, 0);

    return requestid;
}

PUBLIC:_PlayerRequest_Update(playerid, requestid) {
    if (gPProgress[playerid] >= 93) {
        CallLocalFunction("PlayerRequest_OnResponse", "iii", playerid, requestid, kRequestResponse_No);
        return 1;
    }

    ++gPProgress[playerid];

    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 181.598 / 93.0 * (93 - gPProgress[playerid]), 4.198);
    PlayerTextDrawShow(playerid, gPTDs[playerid][9]);

    return 1;
}

PUBLIC:PlayerRequest_OnResponse(playerid, requestid, response) {
    DeletePreciseTimer(gPTimer[playerid]);
    CancelSelectTextDraw(playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

    return 1;
}
