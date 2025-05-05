/*---------------------------------------------------------------------------------------------
 *  File: Miscellaneous/KickDelay.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static stock gPKickTimer[MAX_PLAYERS];

hook OnPlayerDisconnect(playerid) {
    if (gPKickTimer[playerid] != 0) {
        DeletePreciseTimer(gPKickTimer[playerid]);
        gPKickTimer[playerid] = 0;
    }

    return 1;
}

stock KickDelay(playerid, seconds = 10) {
    if (gPKickTimer[playerid] != 0)
        DeletePreciseTimer(gPKickTimer[playerid]);

    gPKickTimer[playerid] = SetPreciseTimer("_Kick", seconds * 1000, false, "i", playerid);

    return 1;
}

stock AbortKick(playerid) {
    DeletePreciseTimer(gPKickTimer[playerid]);
    gPKickTimer[playerid] = 0;
}

PUBLIC:_Kick(playerid) {
    gPKickTimer[playerid] = 0;
    Kick(playerid);
}
