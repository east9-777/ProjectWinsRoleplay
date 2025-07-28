/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static bool:CheckIfPlayerHasOrganisation(playerid) {
    if (gPlayers[playerid][sPlayer_OrgID] == kOrganisation_InvalidID) {
        SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Para usar esse comando, você precisa estar em uma organização ou corporação.");
        return false;
    }

    return true;
}

DIALOG:Org_Invite(playerid, response, listitem, inputtext[]) {
    new inviterid = GetPVarInt(playerid, "PI");
    DeletePVar(playerid, "PI");

    if (!IsPlayerConnected(inviterid))
        return 1;

    if (!response)
        return SendClientMessage(inviterid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} O jogador \"%s\" recusou o convite.", gPlayers[playerid][sPlayer_CharName]);

    Organisation_AddMember(gPlayers[inviterid][sPlayer_OrgID], playerid, 0);

    return SendClientMessage(inviterid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} O jogador \"%s\" aceitou o convite.", gPlayers[playerid][sPlayer_CharName]);
}

CMD:darlider(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new targetid, orgID;

    if (sscanf(params, "ri", targetid, orgID))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /darlider [Nome/ID] [ID da Organização]");

    if (orgID < 0 || orgID >= kOrganisation_MaxCount || !gOrganisations[orgID][sOrganisation_IsActive])
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} ID da organização invalido");

    CHECK_TARGET_ID(playerid, targetid);

    if (gPlayers[targetid][sPlayer_OrgID] != kOrganisation_InvalidID)
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Esse jogador já está em uma organização.");

    if (!Organisation_AddMember(orgID, targetid, kOrganisation_MaxLevels))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Não foi possível estabelecer o jogador como dono da organização.");

    gOrganisations[orgID][sOrganisation_ExpireTs] = Now() + gOrganisations[orgID][sOrganisation_ExpireDuration];

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Orgs SET ExpireTs=%d WHERE ID=%d", _:gOrganisations[orgID][sOrganisation_ExpireTs], orgID);
    mysql_tquery(gDBHandle, gQuery);

    return SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} %s estabelecido como dono de '%s'", gPlayers[targetid][sPlayer_CharName], gOrganisations[orgID][sOrganisation_Name]);
}

CMD:remlider(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new orgID;

    if (sscanf(params, "i", orgID))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /remlider [ID da Organização]");

    if (orgID < 0 || orgID >= kOrganisation_MaxCount || !gOrganisations[orgID][sOrganisation_IsActive])
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} ID da organização invalido");

    if (gOrganisations[orgID][sOrganisation_OwnerDBID] != kCharacter_InvalidDBID)
        Organisation_RemoveMemberDBID(orgID, gOrganisations[orgID][sOrganisation_OwnerDBID]);

    return SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Líder da organização '%s' removido com sucesso", gOrganisations[orgID][sOrganisation_Name]);
}

CMD:delorg(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new orgID;

    if (sscanf(params, "i", orgID))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /delorg [ID da Organização]");

    if (orgID < 0 || orgID >= kOrganisation_MaxCount || !gOrganisations[orgID][sOrganisation_IsActive])
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} ID da organização invalido");

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "UPDATE Characters SET Msg='Sua organização foi dissolvida pelo administrador %s (%d).' " \
        "WHERE OrgID=%d AND OrgLevel=%d",

        Character_GetName(playerid), gPlayers[playerid][sPlayer_CharDBID],
        orgID, kOrganisation_MaxLevels
    );

    mysql_tquery(gDBHandle, gQuery);

    Organisation_SendMessage(orgID, COLOUR_WARNING, "================================================================================================");
    Organisation_SendMessage(orgID, COLOUR_WARNING, "|             A organização em que você está foi dissolvida por um administrador.              |");
    Organisation_SendMessage(orgID, COLOUR_WARNING, "================================================================================================");

    Organisation_Destroy(orgID);

    return SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Organização eliminada com sucesso.");
}

CMD:resetorg(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new orgID;

    if (sscanf(params, "i", orgID))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /resetorg [ID da Organização]");

    if (orgID < 0 || orgID >= kOrganisation_MaxCount || !gOrganisations[orgID][sOrganisation_IsActive])
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} ID da organização invalido");

    Organisation_Reset(orgID);

    return SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} A organização foi reiniciada com sucesso.");
}

CMD:r(playerid, params[]) {
    if (!CheckIfPlayerHasOrganisation(playerid))
        return 1;

    if (gPlayers[playerid][sPlayer_IsSilenced])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE ESTA SILENCIADO");

    CapitalizeText(params);

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    static levelName[12 + 1];
    Organisation_GetLevelName(orgID, gPlayers[playerid][sPlayer_OrgLevel], levelName);

    Organisation_SendMessageF(
        orgID,
        gOrganisations[orgID][sOrganisation_Colour],
        "[%s] [%s] {FFFFFF}%s(%d) diz: {B1B1B1}%s",
        gOrganisations[orgID][sOrganisation_Name],
        levelName,
        Character_GetName(playerid),
        playerid,
        params
    );

    return 1;
}

CMD:convidar(playerid, params[]) {
    if (!CheckIfPlayerHasOrganisation(playerid))
        return 1;

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    if (!Organisation_IsLevelAllowedToDo(orgID, gPlayers[playerid][sPlayer_OrgLevel], kOrganisationLevelFlag_Invite))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Você não pode convidar membros.");

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /convidar [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    if (gPlayers[targetid][sPlayer_OrgID] != kOrganisation_InvalidID)
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Esse jogador já está em uma organização.");

    SetPVarInt(targetid, "PI", playerid);

    format(gHugeBuffer, kHugeBufferLength, "Você foi convidado a participar da organização %s", gOrganisations[orgID][sOrganisation_Name]);
    DialogShow(targetid, Org_Invite, DIALOG_STYLE_MSGBOX, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Convite", gHugeBuffer, "Aceitar", "Negar");

    return 1;
}

CMD:demitir(playerid, params[]) {
    if (!CheckIfPlayerHasOrganisation(playerid))
        return 1;

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    if (!Organisation_IsLevelAllowedToDo(orgID, gPlayers[playerid][sPlayer_OrgLevel], kOrganisationLevelFlag_Remove))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Você não pode dimitir membros.");

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /dimitir [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    if (targetid == playerid)
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Você não pode se demitir.");

    if (gPlayers[targetid][sPlayer_OrgID] != gPlayers[playerid][sPlayer_OrgID])
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Esse jogador não está na sua organização.");

    Organisation_RemoveMemberDBID(gPlayers[playerid][sPlayer_OrgID], gPlayers[targetid][sPlayer_CharDBID]);

    if (gPOrgGarageVehID[targetid] != INVALID_VEHICLE_ID) {
        Vehicle_Destroy(gPOrgGarageVehID[targetid]);
        gPOrgGarageVehID[targetid] = INVALID_VEHICLE_ID;
    }

    SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Jogador demitido.");
    SendClientMessage(targetid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Você foi demitido da organização.");

    return 1;
}

CMD:pedircontas(playerid, params[]) {
    if (!CheckIfPlayerHasOrganisation(playerid))
        return 1;

    Organisation_RemoveMemberDBID(gPlayers[playerid][sPlayer_OrgID], gPlayers[playerid][sPlayer_CharDBID]);

    if (gPOrgGarageVehID[playerid] != INVALID_VEHICLE_ID) {
        Vehicle_Destroy(gPOrgGarageVehID[playerid]);
        gPOrgGarageVehID[playerid] = INVALID_VEHICLE_ID;
    }

    return SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Agora você não faz mais parte da organização.");
}

CMD:promover(playerid, params[]) {
    if (!CheckIfPlayerHasOrganisation(playerid))
        return 1;

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    if (!Organisation_IsLevelAllowedToDo(orgID, gPlayers[playerid][sPlayer_OrgLevel], kOrganisationLevelFlag_Promote))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Você não pode promover membros.");

    new targetid;
    new levelID;

    if (sscanf(params, "rd", targetid, levelID))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use /promover [Nome/ID] [0 - 4]");

    CHECK_TARGET_ID(playerid, targetid);

    if (gPlayers[targetid][sPlayer_OrgID] != gPlayers[playerid][sPlayer_OrgID])
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Esse jogador não está na sua organização.");

    if (levelID < 0 || levelID >= kOrganisation_MaxLevels)
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Nível inválido. Escolha um nível entre 0 e 4.");

    if (targetid == playerid)
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Você não pode estabelecer seu cargo.");

    if (levelID < gPlayers[targetid][sPlayer_OrgLevel]) {
        SendClientMessage(targetid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Você foi rebaixado do nível %d para o %d em sua organização.", gPlayers[targetid][sPlayer_OrgLevel], levelID);
        SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Membro rebaixado para o nível %d.", levelID);
    }
    else {
        SendClientMessage(targetid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Você foi promovido do nível %d para o %d em sua organização.", gPlayers[targetid][sPlayer_OrgLevel], levelID);
        SendClientMessage(playerid, COLOUR_SUCCESS, "[OKAY]{FFFFFF} Membro promovido ao nível %d.", levelID);
    }

    gPlayers[targetid][sPlayer_OrgLevel] = levelID;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Characters SET OrgLevel=%d WHERE ID=%d", levelID, gPlayers[playerid][sPlayer_CharDBID]);
    mysql_tquery(gDBHandle, gQuery);

    return 1;
}

CMD:orgs(playerid) {
    DialogShow(playerid, Dummy, DIALOG_STYLE_TABLIST_HEADERS, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Organizações", gCriminalOrgsListDialogBody, "Fechar", "");
    return 1;
}

CMD:corps(playerid) {
    DialogShow(playerid, Dummy, DIALOG_STYLE_TABLIST_HEADERS, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Corporações", gNonCriminalOrgsListDialogBody, "Fechar", "");
    return 1;
}
