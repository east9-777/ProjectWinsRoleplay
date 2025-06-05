/*---------------------------------------------------------------------------------------------
 *  File: Miscellaneous/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define PUBLIC:%0(%1)  \
forward %0(%1);        \
public %0(%1)

#define PRESSED(%0) ((newkeys & (%0)) && (oldkeys & (%0) == 0))

// RandomEx(min, max)
#define RandomEx(%0,%1) (random((%1) - (%0)) + %0)

#define kModelNone 19300
#define kEnExMarkerModel 19607

new const TXT_01[] = "NAO HA NENHUM JOGADOR COM ESSE NOME OU ID JOGANDO NO SERVIDOR";

#define CHECK_TARGET_ID(%0,%1)                                                                  \
if (!IsPlayerConnected(%1) || gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)   \
    return Notification_Show(playerid, eNotificationKind_Error, TXT_01)

#include "source/Miscellaneous/Colours.pwn"
#include "source/Miscellaneous/VehicleInfo.pwn"
#include "source/Miscellaneous/WeaponInfo.pwn"

#if !defined FINAL
    #define DYN_CALL_S(%0)  \
        LCTRL 6,            \
        ADD.C 28,           \
        PUSH.PRI,           \
        LOAD.S.PRI %0,      \
        SCTRL 6

    #define DYN_CALL(%0)    \
        LCTRL 6,            \
        ADD.C 28,           \
        PUSH.PRI,           \
        LOAD.PRI %0,        \
        SCTRL 6
#else
    #define DYN_CALL_S(%0)  \
        LOAD.S.PRI %0,      \
        CALL.PRI

    #define DYN_CALL(%0)    \
        LOAD.PRI %0,        \
        CALL.PRI
#endif
