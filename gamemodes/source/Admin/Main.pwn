/*---------------------------------------------------------------------------------------------
 *  File: Admin/Main.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gPHaloSlot[MAX_PLAYERS];

Admin_GetLevelName(level) {
    static const NAMES[][16] = {
        "Civil",
        "Moderador",
        "Administrador",
        "Supervisor",
        "Diretor",
        "CEO"
    };

    if (level >= sizeof NAMES)
        return NAMES[0];

    return NAMES[level];
}

Admin_CheckAuth(playerid, minLevel) {
    if (gPlayers[playerid][sPlayer_AdminLevel] < minLevel)
        Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");
    else if (!gPlayers[playerid][sPlayer_IsInAdminMode])
        Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA TRABALHANDO");
    else
        return 1;

    return 0;
}

hook OnPlayerConnect(playerid) {
    gPlayers[playerid][sPlayer_AdminLevel] = kAdminLevel_None;
    gPlayers[playerid][sPlayer_IsInAdminMode] = false;

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    gPHaloSlot[playerid] = -1;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPlayers[playerid][sPlayer_IsInAdminMode])
        Admin_StopToWork(playerid);

    return 1;
}

PUBLIC:PlayerTag_Admin(playerid)  {
    UpdateDynamic3DTextLabelText(
        gPlayers[playerid][sPlayer_TagLabel],
        COLOUR_WINS,
        Admin_GetLevelName(gPlayers[playerid][sPlayer_AdminLevel])
    );
}

Admin_StartToWork(playerid) {
    gPHaloSlot[playerid] = PlayerAccesory_GetFreeSlot(playerid);

    if (gPHaloSlot[playerid] != -1)
        SetPlayerAttachedObject(playerid, gPHaloSlot[playerid], 2992, 2, 0.225, 0.0, 0.02, 0.0, 90.0, 0.0, 1.5, 1.5, 0.0);

    // Change the tag to the admin level name.
    PlayerTag_Push(playerid, ePlayerTagID_Admin);

    // Make the player name visible instead their dbid.
    UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_NameLabel], COLOUR_WHITE, gPlayers[playerid][sPlayer_CharName]);

    SetPlayerHealth(playerid, 65535.0);
    SetPlayerArmour(playerid, 65535.0);

    gPlayers[playerid][sPlayer_IsInAdminMode] = true;
}

Admin_StopToWork(playerid) {
    PlayerTag_Remove(playerid, ePlayerTagID_Admin);

    format(gHugeBuffer, kHugeBufferLength, "%06d", gPlayers[playerid][sPlayer_CharDBID]);
    UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_NameLabel], COLOUR_WHITE, gHugeBuffer);

    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 0.0);

    if (gPHaloSlot[playerid] != -1) {
        PlayerAccesory_ReleaseSlot(playerid, gPHaloSlot[playerid]);
        gPHaloSlot[playerid] = -1;
    }

    gPlayers[playerid][sPlayer_IsInAdminMode] = false;
}

DIALOG:Admin_Login(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    if (gPlayers[playerid][sPlayer_AdminPassword][0] == EOS) {
        new pwdLength = strlen(inputtext);

        if (pwdLength < 6 || pwdLength > 16)
            return Notification_Show(playerid, eNotificationKind_Error, "A SENHA DEVE TER ENTRE 6 E 16 CARACTERES");

        mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Players SET AdminPwd='%e' WHERE ID=%d;", inputtext, gPlayers[playerid][sPlayer_DBID]);
        mysql_tquery(gDBHandle, gQuery);

        strcopy(gPlayers[playerid][sPlayer_AdminPassword], inputtext);
    }
    else if (strcmp(gPlayers[playerid][sPlayer_AdminPassword], inputtext) != 0) {
        return Notification_Show(playerid, eNotificationKind_Error, "SENHA ERRADA");
    }

    Admin_StartToWork(playerid);
    Notification_Show(playerid, eNotificationKind_Info, "VOCE COMECOU A TRABALHAR");

    return 1;
}

CMD:trabalhar(playerid, const params[]) {
    if (gPlayers[playerid][sPlayer_AdminLevel] < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");

    if (gPlayers[playerid][sPlayer_IsInAdminMode]) {
        Admin_StopToWork(playerid);
        Notification_Show(playerid, eNotificationKind_Info, "VOCE PAROU DE TRABALHAR");

        return 1;
    }

    if (gPlayers[playerid][sPlayer_AdminPassword][0] == EOS)
        DialogShow(playerid, Admin_Login, DIALOG_STYLE_PASSWORD, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Admin Login", "Voce nao tem uma senha registrada, digite uma:", "Continuar", "Fechar");
    else
        DialogShow(playerid, Admin_Login, DIALOG_STYLE_PASSWORD, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Admin Login", "Digite sua senha para comecar a trabalhar:", "Continuar", "Fechar");

    return 1;
}
