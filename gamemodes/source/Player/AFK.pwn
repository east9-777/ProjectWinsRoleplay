/*---------------------------------------------------------------------------------------------
 *  File: Player/AFK.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static bool:gPIsAFK[MAX_PLAYERS];

stock Player_IsAFK(playerid) {
    return gPIsAFK[playerid];
}

hook OnGameModeInit() {
    SetPreciseTimer("AFK_Process", 1000, true);

    return 1;
}

PUBLIC:PlayerTag_AFK(playerid) {
    // Do nothing.
}

PUBLIC:AFK_Process() {
    static sAFKTime[16];

    new Timestamp:now = Now();

    foreach (new playerid : Player) {
        if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
            continue;

        if (now >= gPlayers[playerid][sPlayer_LastUpdateTs] + Seconds:5) {
            if (!gPIsAFK[playerid]) {
                gPIsAFK[playerid] = true;
                PlayerTag_Push(playerid, ePlayerTagID_AFK);
            }

            // if (gPlayers[playerid][sPlayer_CurTagID] == ePlayerTagID_AFK) {
            TimeFormat(now - gPlayers[playerid][sPlayer_LastUpdateTs], "%H:%M:%S", sAFKTime);
            format(gHugeBuffer, kHugeBufferLength, "AFK [%s]", sAFKTime);
            UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_TagLabel], 0x909090FF, gHugeBuffer);
            // }
        }
        else if (gPIsAFK[playerid]) {
            gPIsAFK[playerid] = false;
            PlayerTag_Remove(playerid, ePlayerTagID_AFK);
        }
    }
}
