/*---------------------------------------------------------------------------------------------
 *  File: Player/Accessory.pwn
 *  Created at: 31/05/2025 22:58
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kMaxAccessories 10

static gPAccesories[MAX_PLAYERS][kMaxAccessories];

stock PlayerAccesory_GetFreeSlot(playerid) {
    for (new i; i != kMaxAccessories; ++i) {
        if (gPAccesories[playerid][i] == -1) {
            gPAccesories[playerid][i] = 1;
            return i;
        }
    }

    return -1;
}

stock PlayerAccesory_ReleaseSlot(playerid, slot) {
    gPAccesories[playerid][slot] = -1;
    RemovePlayerAttachedObject(playerid, slot);
}

hook OnPlayerCharLoaded(playerid) {
    for (new i; i != kMaxAccessories; ++i)
        gPAccesories[playerid][i] = -1;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    for (new i; i != kMaxAccessories; ++i) {
        if (gPAccesories[playerid][i] == -1)
            continue;

        RemovePlayerAttachedObject(playerid, i);
    }

    return 1;
}

