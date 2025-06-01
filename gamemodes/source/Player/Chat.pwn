/*---------------------------------------------------------------------------------------------
 *  File: Player/Chat.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

stock Chat_SendLocal(colour, const msg[], Float:x, Float:y, Float:z, virtualWorld, interior) {
    foreach (new i : Player) {
        // if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        //     continue;

        if (GetPlayerDistanceFromPoint(i, x, y, z) > 30.0)
            continue;

        if (GetPlayerVirtualWorld(i) != virtualWorld)
            continue;

        if (GetPlayerInterior(i) != interior)
            continue;

        SendClientMessage(i, colour, msg);
    }
}

hook OnPlayerConnect(playerid) {
    gPlayers[playerid][sPlayer_IsSilenced] = true;

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    gPlayers[playerid][sPlayer_IsSilenced] = false;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    gPlayers[playerid][sPlayer_IsSilenced] = true;

    return 1;
}

hook OnPlayerText(playerid, text[]) {
    if (gPlayers[playerid][sPlayer_IsSilenced]) {
        Notification_Show(playerid, eNotificationKind_Error, "VOCE ESTA SILENCIADO");
        return 0;
    }

    CapitalizeText(text);

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    static buf[144 + 1];
    format(buf, sizeof buf, "[Local] {FFFFFF}%s(%d) diz: {B1B1B1}%s", gPlayers[playerid][sPlayer_CharName], playerid, text);
    Chat_SendLocal(COLOUR_WINS, buf, x, y, z, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));

    SetPlayerChatBubble(playerid, text, COLOUR_WHITE, 30.0, 5000);

    return 0;
}

CMD:n(playerid, params[]) {
    static sPLastUseTime[MAX_PLAYERS];

    if (gPlayers[playerid][sPlayer_IsSilenced])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE ESTA SILENCIADO");

    new now = gettime();

    if (sPLastUseTime[playerid] + 5 >= now)
        return Notification_Show(playerid, eNotificationKind_Error, "AGUARDE UM MOMENTO PARA VOLTAR USAR O CHAT GLOBAL");

    sPLastUseTime[playerid] = now;

    CapitalizeText(params);

    static buf[144 + 1];
    format(buf, sizeof buf, "[Noob Chat] {FFFFFF}%s(%d): {B1B1B1}%s", gPlayers[playerid][sPlayer_CharName], playerid, params);

    foreach (new i : Player) {
        if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
            continue;

        SendClientMessage(i, COLOUR_WINS, buf);
    }

    return 1;
}
