/*---------------------------------------------------------------------------------------------
 *  File: Player/HighPriorityHooks.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

stock WinsGivePlayerMoney(playerid, amount) {
    gPlayers[playerid][sPlayer_Money] += amount;
    GivePlayerMoney(playerid, amount);
}

stock WinsGetPlayerMoney(playerid) {
    print("DON'T USE `GetPlayerMoney`, INSTEAD `gPlayers[playerid][sPlayer_Money]`");
    return gPlayers[playerid][sPlayer_Money];
}

native ResetPlayerMoneyVisual(playerid) = ResetPlayerMoney;

stock WinsResetPlayerMoney(playerid) {
    gPlayers[playerid][sPlayer_Money] = 0;
    ResetPlayerMoney(playerid);
}

#if defined _ALS_GivePlayerMoney
    #undef GivePlayerMoney
#else
    #define _ALS_GivePlayerMoney
#endif
#define GivePlayerMoney WinsGivePlayerMoney

#if defined _ALS_GetPlayerMoney
    #undef GetPlayerMoney
#else
    #define _ALS_GetPlayerMoney
#endif
#define GetPlayerMoney WinsGetPlayerMoney

#if defined _ALS_ResetPlayerMoney
    #undef ResetPlayerMoney
#else
    #define _ALS_ResetPlayerMoney
#endif
#define ResetPlayerMoney WinsResetPlayerMoney

