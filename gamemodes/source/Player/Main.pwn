/*---------------------------------------------------------------------------------------------
 *  File: Player/Main.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

PUBLIC:PlayerTag_Rookie(playerid) {
    UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_TagLabel], 0x82B7FFFF, "Novato");
}

PUBLIC:PlayerTag_Custom(playerid) {
    UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_TagLabel], COLOUR_WHITE, gPlayers[playerid][sPlayer_CustomTagText]);
}

stock Player_GiveDiamonds(playerid, amount) {
    gPlayers[playerid][sPlayer_Diamonds] += amount;
    PlayerHud_SetDiamonds(playerid, gPlayers[playerid][sPlayer_Diamonds]);
}

stock Player_GiveXP(playerid, amount) {
    gPlayers[playerid][sPlayer_XP] += amount;
    PlayerHud_SetXP(playerid, gPlayers[playerid][sPlayer_XP]);
}

hook OnDatabaseLoaded() {
    mysql_query_file(gDBHandle, "SQL/Player.sql", false);

    return 1;
}

hook OnPlayerConnect(playerid) {
    gPlayers[playerid][sPlayer_DBID] = kPlayer_InvalidDBID;
    gPlayers[playerid][sPlayer_Name][0] = EOS;
    gPlayers[playerid][sPlayer_CharDBID] = kCharacter_InvalidDBID;
    gPlayers[playerid][sPlayer_IsLogged] = false;

    SetPlayerVirtualWorld(playerid, World_GetIDForPlayer(playerid));

    GetPlayerName(playerid, gPlayers[playerid][sPlayer_Name]);
    TogglePlayerSpectating(playerid, true);

    ClearChatForPlayer(playerid);
    LoadingScreen_Show(playerid);

    return 1;
}

hook OnPlayerLogin(playerid) {
    gPlayers[playerid][sPlayer_LoginTime] = Now();
    gPlayers[playerid][sPlayer_NameLabel] = INVALID_STREAMER_ID;
    gPlayers[playerid][sPlayer_TagLabel] = INVALID_STREAMER_ID;
    gPlayers[playerid][sPlayer_CustomTagText][0] = EOS;
    gPlayers[playerid][sPlayer_NameLabel] = CreateDynamic3DTextLabel("", COLOUR_WINS, 0, 0, 0.2, 10.0, .attachedplayer = playerid, .testlos = 1);

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    format(gHugeBuffer, kHugeBufferLength, "%06d", gPlayers[playerid][sPlayer_CharDBID]);
    UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_NameLabel], COLOUR_WHITE, gHugeBuffer);

    PlayerHud_SetDiamonds(playerid, gPlayers[playerid][sPlayer_Diamonds]);
    PlayerHud_SetXP(playerid, gPlayers[playerid][sPlayer_XP]);

    if (gPlayers[playerid][sPlayer_XP] < kCharacter_XPPerLevel)
        PlayerTag_Push(playerid, ePlayerTagID_Rookie);

    if (gPlayers[playerid][sPlayer_CustomTagText][0] != EOS)
        PlayerTag_Push(playerid, ePlayerTagID_Custom);

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    gPlayers[playerid][sPlayer_CustomTagText][0] = EOS;

    return 1;
}

static SaveCommonPlayerData(playerid) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "UPDATE Players SET Diamonds=%d, AdminLevel=%d, HrsPlayed=%d WHERE ID=%d",
        gPlayers[playerid][sPlayer_Diamonds],
        gPlayers[playerid][sPlayer_AdminLevel],
        gPlayers[playerid][sPlayer_HrsPlayed],
        gPlayers[playerid][sPlayer_DBID]
    );

    mysql_tquery(gDBHandle, gQuery);
}

hook SaveAll() {
    foreach (new playerid : Player) {
        if (gPlayers[playerid][sPlayer_DBID] != kPlayer_InvalidDBID)
            SaveCommonPlayerData(playerid);
    }

    return 1;
}

hook OnPlayerDisconnect(playerid, reason) {
    if (!gPlayers[playerid][sPlayer_IsLogged])
        return 1;

    SaveCommonPlayerData(playerid);
    CallLocalFunction("OnPlayerLoginDisconnect", "i", playerid);

    DestroyDynamic3DTextLabel(gPlayers[playerid][sPlayer_NameLabel]);

    return 1;
}

hook OnPlayerUpdate(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
        return 1;

    gPlayers[playerid][sPlayer_LastUpdateTs] = Now();

    return 1;
}

hook OnChangeHour() {
    new Timestamp:now = Now();

    foreach (new playerid : Player) {
        if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID)
            continue;

        if (gPlayers[playerid][sPlayer_LastUpdateTs] + Minutes:45 >= now)
            continue;

        gPlayers[playerid][sPlayer_HrsPlayed] += 1;
        Player_GiveXP(playerid, 10);
    }

    return 1;
}

public OnPlayerCommandReceived(playerid, cmd[], params[], flags) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID) {
        Notification_Show(playerid, eNotificationKind_Error, "NAO E POSSIVEL USAR COMANDOS ATE QUE VOCE FACA LOGIN NA SUA CONTA");
        return 0;
    }

    return 1;
}

public OnPlayerCommandPerformed(playerid, cmd[], params[], result, flags) {
    if (result == -1) {
        Notification_Show(playerid, eNotificationKind_Error, "O COMANDO %s NAO EXISTE", ToUpperCase(cmd));
        return 0;
    }

    return 1;
}
