/*-----------------------------------------------------*
 *  Copyright (c) Maicol Castro. All rights reserved.  *
 *-----------------------------------------------------*/

#if defined _INC_DialogPlus
    #endinput
#endif
#define _INC_DialogPlus

#include <YSI\YSI_Coding\y_va>

#if !defined DIALOG_ID_DP
    #define DIALOG_ID_DP 20609
#endif

/// DIALOG:Example(playerid, response, listitem, inputtext[]) { ... }
#define DIALOG:%0(%1) \
forward %0@dlg(%1); \
public %0@dlg(%1)

// DialogShow(playerid, dialog, DIALOG_STYLE:style, itemsCount, const title[], const body[], const button1[], const button2[]);
#define DialogShow(%0,%1,%2) \
    _DialogShow(%0, __addressof(%1@dlg), %2)

// calldialog::dialog(playerid, response, listitem, inputtext[]);
#define calldialog::%0(%1) \
    %0@dlg(%1)

static m_pCallback[MAX_PLAYERS];
static m_pItemsCount[MAX_PLAYERS];

DIALOG:Dummy(playerid, response, listitem, inputtext[]) {
    return 1;
}

stock _DialogShow(
    playerid,
    callback,
    DIALOG_STYLE:style,
    itemsCount,
    const title[],
    const body[],
    const button1[], const button2[],
    ...
)
{
    m_pCallback[playerid] = callback;
    m_pItemsCount[playerid] = itemsCount;

    return ShowPlayerDialog(playerid, DIALOG_ID_DP, style, title, body, button1, button2, ___(8));
}

stock DialogHide(playerid) {
    m_pCallback[playerid] = 0;

    ShowPlayerDialog(playerid, -1, 0, "", "", "", "");
}

public OnPlayerConnect(playerid) {
    m_pCallback[playerid] = 0;

    #if defined dpOnPlayerConnect
        return dpOnPlayerConnect(playerid);
    #else
        return 1;
    #endif
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[]) {
    if (dialogid != DIALOG_ID_DP) {
        #if defined dpOnDialogResponse
            return OnDialogResponse(playerid, dialogid, response, listitem, inputtext);
        #else
            return 1;
        #endif
    }

    new callback = m_pCallback[playerid];
    m_pCallback[playerid] = 0;

    if (callback == 0) {
        Kick(playerid);
        return 1;
    }

    if (m_pItemsCount[playerid] != 0 && (listitem >= m_pItemsCount[playerid] || listitem < 0)) {
        static name[MAX_PLAYER_NAME + 1];
        GetPlayerName(playerid, name);

        printf("[DialogPlus] `listitem` out of range [0, %d), kicking the player '%s'...", m_pItemsCount[playerid], name);
        Kick(playerid);

        return 1;
    }

    for (new i; inputtext[i] != EOS; ++i) {
        if (inputtext[i] == '%')
            inputtext[i] = '#';
    }

    __emit {
        PUSH.S inputtext
        PUSH.S listitem
        PUSH.S response
        PUSH.S playerid
        PUSH.C 16

        #if !defined FINAL
            LCTRL 6
            ADD.C 28
            PUSH.PRI
            LOAD.S.PRI callback
            SCTRL 6
        #else
            LOAD.S.PRI callback
            CALL.PRI
        #endif
    }

    return 1;
}

/* -------------------------------- ALS HOOKS -------------------------------- */

#if defined _ALS_OnDialogResponse
    #undef OnDialogResponse
#else
    #define _ALS_OnDialogResponse
#endif

#define OnDialogResponse dpOnDialogResponse

#if defined dpOnDialogResponse
    forward dpOnDialogResponse(playerid, dialogid, response, listitem, inputtext[]);
#endif

#if defined _ALS_OnPlayerConnect
    #undef OnPlayerConnect
#else
    #define _ALS_OnPlayerConnect
#endif

#define OnPlayerConnect dpOnPlayerConnect

#if defined dpOnPlayerConnect
    forward dpOnPlayerConnect(playerid);
#endif
