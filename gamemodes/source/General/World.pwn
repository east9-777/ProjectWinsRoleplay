/*---------------------------------------------------------------------------------------------
 *  File: General/World.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define kWorld_InvisibleID 0x7FFFFFFE

#define World_GetIDForPlayer(%0)   ((%0) + 25_000)
#define World_GetIDForHouse(%0)    ((%0) + 26_000)

stock World_GetHouseIDFromWorldID(worldid) {
    if (worldid < 26_000 || worldid - 26_000 >= kHouse_Max)
        return kHouse_InvalidID;

    return worldid - 26_000;
}

hook OnGameModeInit(playerid) {
    new hour, minutes, seconds;
    gettime(hour, minutes, seconds);

    new interval;

    if (seconds != 0)
        interval = (60 - seconds) * 1000;

    SetPreciseTimer("World_SetupMinutesMetronome", interval - 10, false);

    return 1;
}

PUBLIC:World_SetupMinutesMetronome() {
    SetPreciseTimer("World_MinutesMetronome", 60 * 1000, true);
}

PUBLIC:World_MinutesMetronome() {
    new hour, minute, second;
    new now = gettime(hour, minute, second);

    CallLocalFunction("OnChangeMinute", "iiii", now, hour, minute, second);

    if (minute == 0)
        CallLocalFunction("OnChangeHour", "ii", now, hour);
}
