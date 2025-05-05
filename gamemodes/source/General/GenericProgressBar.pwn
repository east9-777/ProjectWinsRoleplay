/*---------------------------------------------------------------------------------------------
 *  File: General/GenericProgressBar.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static PlayerText:m_pTDs[MAX_PLAYERS][4];
static m_pUpdatesCount[MAX_PLAYERS];
static m_pTimer[MAX_PLAYERS];

hook OnPlayerConnect(playerid) {
    m_pTimer[playerid] = 0;
    
    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (m_pTimer[playerid] != 0) {
        DeletePreciseTimer(m_pTimer[playerid]);
        m_pTimer[playerid] = 0;
    }

    return 1;
}

GenericProgressBar_Create(playerid, const title[], milliseconds, callback = 0, userData = 0) {
    if (m_pTimer[playerid] != 0)
        return 0;

    CreateTDs(playerid, title);

    for (new i; i < sizeof m_pTDs[]; ++i)
        PlayerTextDrawShow(playerid, m_pTDs[playerid][i]);

    m_pUpdatesCount[playerid] = 0;

    if (callback == 0)
        m_pTimer[playerid] = SetPreciseTimer("_GenericProgressBar_Update_1", 125, true, "ii", playerid, milliseconds / 125);
    else
        m_pTimer[playerid] = SetPreciseTimer("_GenericProgressBar_Update_2", 125, true, "iiii", playerid, milliseconds / 125, callback, userData);

    return 1;
}

PUBLIC:_GenericProgressBar_Update_1(playerid, numOfUpdatesToComplete) {
    m_pUpdatesCount[playerid] += 1;

    new percent = m_pUpdatesCount[playerid] * 100 / numOfUpdatesToComplete;

    if (percent >= 100) {
        DeletePreciseTimer(m_pTimer[playerid]);
        m_pTimer[playerid] = 0;

        for (new i; i < sizeof m_pTDs[]; ++i)
            PlayerTextDrawDestroy(playerid, m_pTDs[playerid][i]);
    }
    else {
        PlayerTextDrawTextSize(playerid, m_pTDs[playerid][1], 0.789 * percent, 3.4);
        PlayerTextDrawShow(playerid, m_pTDs[playerid][1]);
        PlayerTextDrawSetString(playerid, m_pTDs[playerid][3], "%d%", percent);
    }
}

PUBLIC:_GenericProgressBar_Update_2(playerid, numOfUpdatesToComplete, callback, userData) {
    m_pUpdatesCount[playerid] += 1;

    new percent = m_pUpdatesCount[playerid] * 100 / numOfUpdatesToComplete;
    new cont = __emit(
        PUSH.S userData,
        PUSH.S percent,
        PUSH.S playerid,
        PUSH.C 12,
        DYN_CALL_S(callback)
    );

    if (cont == 0 || percent >= 100) {
        DeletePreciseTimer(m_pTimer[playerid]);
        m_pTimer[playerid] = 0;

        for (new i; i < sizeof m_pTDs[]; ++i)
            PlayerTextDrawDestroy(playerid, m_pTDs[playerid][i]);
    }
    else {
        PlayerTextDrawTextSize(playerid, m_pTDs[playerid][1], 0.789 * percent, 3.4);
        PlayerTextDrawShow(playerid, m_pTDs[playerid][1]);
        PlayerTextDrawSetString(playerid, m_pTDs[playerid][3], "%d%", percent);
    }
}

static CreateTDs(playerid, const title[]) {
    m_pTDs[playerid][0] = CreatePlayerTextDraw(playerid, 275.000, 432.799, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, m_pTDs[playerid][0], 78.900, 3.400);
    PlayerTextDrawAlignment(playerid, m_pTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDs[playerid][0], -171);
    PlayerTextDrawSetShadow(playerid, m_pTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDs[playerid][0], 255);
    PlayerTextDrawFont(playerid, m_pTDs[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDs[playerid][0], true);

    m_pTDs[playerid][1] = CreatePlayerTextDraw(playerid, 275.000, 432.799, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, m_pTDs[playerid][1], 0.200, 3.400);
    PlayerTextDrawAlignment(playerid, m_pTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDs[playerid][1], 242482943);
    PlayerTextDrawSetShadow(playerid, m_pTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDs[playerid][1], 255);
    PlayerTextDrawFont(playerid, m_pTDs[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, m_pTDs[playerid][1], true);

    m_pTDs[playerid][2] = CreatePlayerTextDraw(playerid, 274.700, 418.597, title);
    PlayerTextDrawLetterSize(playerid, m_pTDs[playerid][2], 0.140, 0.879);
    PlayerTextDrawAlignment(playerid, m_pTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, m_pTDs[playerid][2], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, m_pTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDs[playerid][2], true);

    m_pTDs[playerid][3] = CreatePlayerTextDraw(playerid, 354.300, 418.497, "0%");
    PlayerTextDrawLetterSize(playerid, m_pTDs[playerid][3], 0.140, 0.879);
    PlayerTextDrawAlignment(playerid, m_pTDs[playerid][3], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, m_pTDs[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, m_pTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, m_pTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, m_pTDs[playerid][3], 150);
    PlayerTextDrawFont(playerid, m_pTDs[playerid][3], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, m_pTDs[playerid][3], true);
}
