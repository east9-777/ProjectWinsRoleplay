/*---------------------------------------------------------------------------------------------
 *  File: General/Stole/Stole.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gPMoneyBagAccSlot[MAX_PLAYERS];
static gPMoneyBagTimer[MAX_PLAYERS];

stock Stole_AddMoneyBag(playerid, milliseconds = 0) {
    if (!gPMoneyBagTimer[playerid]) {
        gPMoneyBagAccSlot[playerid] = PlayerAccesory_GetFreeSlot(playerid);

        if (gPMoneyBagAccSlot[playerid] != -1)
            SetPlayerAttachedObject(playerid, gPMoneyBagAccSlot[playerid], 1550, 1, 0.07, -0.2, 0.0, 17.0, 93.0, 145.0, 0.65, 0.65, 0.85);
    }
    else
        DeletePreciseTimer(gPUnblockStealingTimer[playerid]);

    if (milliseconds != 0)
        gPMoneyBagTimer[playerid] = SetPreciseTimer("Stole_RemoveMoneyBag", milliseconds, true, "i", playerid);
}

PUBLIC:Stole_RemoveMoneyBag(playerid) {
    if (gPMoneyBagTimer[playerid]) {
        DeletePreciseTimer(gPMoneyBagTimer[playerid]);
        gPMoneyBagTimer[playerid] = 0;
    }

    if (gPMoneyBagAccSlot[playerid] != -1) {
        PlayerAccesory_ReleaseSlot(playerid, gPMoneyBagAccSlot[playerid]);
        gPMoneyBagAccSlot[playerid] = -1;
    }
}

stock Stole_BlockPlayer(playerid, milliseconds) {
    if (gPUnblockStealingTimer[playerid])
        DeletePreciseTimer(gPUnblockStealingTimer[playerid]);

    gPIsStealing[playerid] = false;
    gPUnblockStealingTimer[playerid] = SetPreciseTimer("Stole_AllowPlayer", milliseconds, true, "i", playerid);
}

PUBLIC:Stole_AllowPlayer(playerid) {
    if (gPUnblockStealingTimer[playerid])
        DeletePreciseTimer(gPUnblockStealingTimer[playerid]);

    gPUnblockStealingTimer[playerid] = 0;
}

hook OnPlayerLogin(playerid) {
    gPIsStealing[playerid] = false;
    gPUnblockStealingTimer[playerid] = 0;
    gPMoneyBagTimer[playerid] = 0;

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    gPMoneyBagAccSlot[playerid] = -1;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    gPIsStealing[playerid] = false;

    Stole_RemoveMoneyBag(playerid);

    return 1;
}

hook OnPlayerDisconnect(playerid) {
    Stole_AllowPlayer(playerid);

    return 1;
}

#include "source/General/Stole/Actor.pwn"
#include "source/General/Stole/Safe.pwn"
