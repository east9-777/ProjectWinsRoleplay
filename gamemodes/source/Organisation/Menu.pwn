/*---------------------------------------------------------------------------------------------
 *  File: Organisation/Menu.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static const kMaxMembersPerPage = 10;

static gOrgID[MAX_PLAYERS];
static gLevelID[MAX_PLAYERS];

static Cache:gMemberListCache[MAX_PLAYERS] = { MYSQL_INVALID_CACHE, ... };
static gMemberListCurRow[MAX_PLAYERS];

hook OnPlayerLoginDisconnect(playerid) {
    if (gMemberListCache[playerid] != MYSQL_INVALID_CACHE) {
        cache_delete(gMemberListCache[playerid]);
        gMemberListCache[playerid] = MYSQL_INVALID_CACHE;
    }

    return 1;
}

DIALOG:OrgMenu_Info(playerid, response, listitem, inputtext[]) {
    return ShowMainMenu(playerid, gOrgID[playerid]);
}

DIALOG:OrgMenu_ManageMember(playerid, response, listitem, inputtext[]) {
    return 1;
}

DIALOG:OrgMenu_ChangeLevelName(playerid, response, listitem, inputtext[]) {
    // NOTE: All labels must be updated.

    if (!response)
        return ShowLevelList(playerid);

    static name[12 + 1];

    if (sscanf(inputtext, "s[*]", sizeof name, name)) {
        Notification_Show(playerid, eNotificationKind_Error, "NOME INVALIDO");
        return ShowLevelList(playerid);
    }

    new orgID = gOrgID[playerid];
    new levelID = gLevelID[playerid];

    strcopy(gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Name], name);
    Notification_Show(playerid, eNotificationKind_Success, "NOME ATUALIZADO");

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE OrgsLevels SET Name='%e' WHERE ID=%d", name, orgID * kOrganisation_MaxLevels + levelID);
    mysql_tquery(gDBHandle, gQuery);

    return ShowLevelList(playerid);
}

DIALOG:OrgMenu_ChangeLevelFlags(playerid, response, listitem, inputtext[]) {
    if (!response)
        return ShowLevelList(playerid);

    new orgID = gOrgID[playerid];
    new levelID = gLevelID[playerid];
    new flags = gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Flags];

    if (listitem < 5) {
        switch (listitem) {
            case 0:
                flags = ToggleFlag(flags, kOrganisationLevelFlag_Invite);

            case 1:
                flags = ToggleFlag(flags, kOrganisationLevelFlag_Remove);

            case 2:
                flags = ToggleFlag(flags, kOrganisationLevelFlag_Promote);

            case 3:
                flags = ToggleFlag(flags, kOrganisationLevelFlag_AddItemToChest);

            case 4:
                flags = ToggleFlag(flags, kOrganisationLevelFlag_RemoveItemFromChest);
        }
    }
    else if (!OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind])) {
        switch (listitem) {
            case 5:
                flags = ToggleFlag(flags, kOrganisationLevelFlag_RepairSafe);
        }
    }

    gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Flags] = flags;
    Notification_Show(playerid, eNotificationKind_Success, "PERMISSOES ATUALIZADAS");

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE OrgsLevels SET Flags=%d WHERE ID=%d", flags, orgID * kOrganisation_MaxLevels + levelID);
    mysql_tquery(gDBHandle, gQuery);

    return ShowLevelFlagsList(playerid);
}

DIALOG:OrgMenu_LevelMgr(playerid, response, listitem, inputtext[]) {
    if (!response)
        return ShowLevelList(playerid);

    switch (listitem) {
        case 0:
            DialogShow(playerid, OrgMenu_ChangeLevelName, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Menu", "Escreva o novo nome do cargo:", "Confirmar", "Voltar");

        case 1:
            ShowLevelFlagsList(playerid);
    }

    return 1;
}

DIALOG:OrgMenu_LevelList(playerid, response, listitem, inputtext[]) {
    static const kDialogBody[] =                \
        "@\t{0086FF}Alterar nome\t \n"          \
        "@\t{0086FF}Gerenciar permissões\t "
    ;

    if (!response)
        return ShowMainMenu(playerid, gOrgID[playerid]);

    gLevelID[playerid] = listitem;
    DialogShow(playerid, OrgMenu_LevelMgr, DIALOG_STYLE_TABLIST, 2, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Menu", kDialogBody, "Selecionar", "Voltar");

    return 1;
}

DIALOG:OrgMenu_Donate(playerid, response, listitem, inputtext[]) {
    if (!response)
        return ShowMainMenu(playerid, gOrgID[playerid]);

    new amount;

    if (sscanf(inputtext, "i", amount) || amount < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");

    if (gPlayers[playerid][sPlayer_Money] < amount)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM ESSE DINHEIRO");

    new orgID = gOrgID[playerid];

    gOrganisations[orgID][sOrganisation_Money] += amount;
    GivePlayerMoney(playerid, -amount);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Orgs SET Money=%d WHERE ID=%d", gOrganisations[orgID][sOrganisation_Money], orgID);
    mysql_tquery(gDBHandle, gQuery);

    Organisation_SendMessageF(
        orgID,
        gOrganisations[orgID][sOrganisation_Colour],
        "[%s] {00FF00}O jogador {909090}%s{00FF00} doou R$ %s para a organização/corporação.",
        gOrganisations[orgID][sOrganisation_Name],
        Character_GetName(playerid),
        FormatNumberWithDots(amount)
    );

    return Notification_Show(
        playerid,
        eNotificationKind_Success,
        "VOCE DOOU R$ %s PARA %s",
        FormatNumberWithDots(amount),
        ToUpperCase(gOrganisations[orgID][sOrganisation_Name])
    );
}

DIALOG:OrgMenu_WithdrawMoney(playerid, response, listitem, inputtext[]) {
    if (!response)
        return ShowMainMenu(playerid, gOrgID[playerid]);

    new amount;

    if (sscanf(inputtext, "i", amount) || amount < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");

    new orgID = gOrgID[playerid];

    if (gOrganisations[orgID][sOrganisation_Money] < amount)
        return Notification_Show(playerid, eNotificationKind_Error, "A ORGANIZACAO/CORPORACAO NAO TEM ESSE DINHEIRO");

    gOrganisations[orgID][sOrganisation_Money] -= amount;
    GivePlayerMoney(playerid, amount);

    return Notification_Show(
        playerid,
        eNotificationKind_Success,
        "VOCE RETIROU R$ %s",
        FormatNumberWithDots(amount)
    );
}

DIALOG:OrgMenu_Main(playerid, response, listitem, inputtext[]) {
    if (!response) {
        if (gMemberListCache[playerid] != MYSQL_INVALID_CACHE) {
            cache_delete(gMemberListCache[playerid]);
            gMemberListCache[playerid] = MYSQL_INVALID_CACHE;
        }

        return 1;
    }

    new orgID = gOrgID[playerid];

    switch (listitem) {
        case 0:
            ShowInformation(playerid);

        case 1: {
            if (gPlayers[playerid][sPlayer_OrgID] != orgID)
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");

            if (gMemberListCache[playerid] != MYSQL_INVALID_CACHE) {
                gMemberListCurRow[playerid] = 0;
                ShowMemberListCache(playerid);
            }
            else {
                LoadMemberListAndShow(playerid);
            }
        }

        case 2: {
            if (gPlayers[playerid][sPlayer_OrgID] != orgID || gPlayers[playerid][sPlayer_OrgLevel] != kOrganisation_MaxLevels)
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");

            ShowLevelList(playerid);
        }

        case 3: {
            DialogShow(playerid, OrgMenu_Donate, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Doar", "Digite o valor que você deseja doar:", "Confirmar", "Cancelar");
        }

        case 4: {
            DialogShow(playerid, OrgMenu_WithdrawMoney, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Doar", "Digite o valor que você deseja retirar. Disponivel: R$ %s.", "Confirmar", "Cancelar", FormatNumberWithDots(gOrganisations[orgID][sOrganisation_Money]));
        }

        case 5: {
            if (gPlayers[playerid][sPlayer_OrgID] != orgID || gPlayers[playerid][sPlayer_OrgLevel] != kOrganisation_MaxLevels)
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");

            if (gPlayers[playerid][sPlayer_Diamonds] < gOrganisations[orgID][sOrganisation_Price])
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DIAMANTES SUFICIENTE");

            Player_GiveDiamonds(playerid, -gOrganisations[orgID][sOrganisation_Price]);
            gOrganisations[orgID][sOrganisation_ExpireTs] += gOrganisations[orgID][sOrganisation_ExpireDuration];

            Notification_Show(playerid, eNotificationKind_Success, "ORGANIZACAO/CORPORACAO RENOVADA POR MAIS %d DIAS", _:gOrganisations[orgID][sOrganisation_ExpireDuration]);
        }
    }

    return 1;
}

static ShowInformation(playerid) {
    static const kDialogBodyTemplate[] =                \
        "@\t{0086FF}Nome\t{B1B1B1}%s\n"                 \
        "@\t{0086FF}Data de criação\t{B1B1B1}%s\n"      \
        "@\t{0086FF}Data de vencimento\t{B1B1B1}%s\n"   \
        "@\t{0086FF}Membros\t{B1B1B1}%d\n"              \
        "@\t{0086FF}Máximo de membros\t{B1B1B1}%d\n"    \
        "@\t{0086FF}Preço\t{B1B1B1}%d\n"                \
        "@\t{0086FF}Tipo\t{B1B1B1}%s"
    ;

    new orgID = gOrgID[playerid];

    static creationTime[32];
    static expireTime[32];

    TimeFormat(gOrganisations[orgID][sOrganisation_CreationTs], "%d/%m/%y", creationTime);

    if (gOrganisations[orgID][sOrganisation_ExpireTs] == Timestamp:0) {
        expireTime[0] = '-';
        expireTime[1] = EOS;
    }
    else {
        TimeFormat(gOrganisations[orgID][sOrganisation_ExpireTs], "%d/%m/%y", expireTime);
    }

    format(
        gHugeBuffer, kHugeBufferLength,
        kDialogBodyTemplate,
        gOrganisations[orgID][sOrganisation_Name],
        creationTime,
        expireTime,
        gOrganisations[orgID][sOrganisation_MembersCount],
        gOrganisations[orgID][sOrganisation_MaxMembersCount],
        gOrganisations[orgID][sOrganisation_Price],
        OrganisationKind_GetName(gOrganisations[orgID][sOrganisation_Kind])
    );

    DialogShow(playerid, OrgMenu_Info, DIALOG_STYLE_TABLIST, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Menu", gHugeBuffer, "Voltar", "");
}

static ShowMemberListCache(playerid) {
    static charName[MAX_PLAYER_NAME + 1];

    cache_set_active(gMemberListCache[playerid]);

    new rows;
    cache_get_row_count(rows);

    new end = gMemberListCurRow[playerid] + kMaxMembersPerPage;

    if (end > rows)
        end = rows;

    new orgID = gOrgID[playerid];
    new charDBID;
    new levelID;

    strcopy(gHugeBuffer, "Passaporte\tNome\tCargo\n", kHugeBufferLength);

    for (new i = gMemberListCurRow[playerid]; i != end; ++i) {
        cache_get_value_index_int(i, 0, charDBID);
        cache_get_value_index(i, 1, charName);
        cache_get_value_index_int(i, 2, levelID);

        if (levelID == kOrganisation_MaxLevels) {
            strcatf(
                gHugeBuffer, kHugeBufferLength,
                "%d\t{0086FF}%s\t{B1B1B1}Dono\n",
                charDBID,
                charName
            );
        }
        else {
            strcatf(
                gHugeBuffer, kHugeBufferLength,
                "%d\t{0086FF}%s\t{B1B1B1}%s\n",
                charDBID,
                charName,
                gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Name]
            );
        }
    }

    DialogShow(playerid, OrgMenu_ManageMember, DIALOG_STYLE_TABLIST_HEADERS, end - gMemberListCurRow[playerid], COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Menu", gHugeBuffer, "Selecionar", "Voltar");
}

PUBLIC:OrganisationMenu_OnMbrListLoaded(playerid) {
    gMemberListCache[playerid] = cache_save();
    gMemberListCurRow[playerid] = 0;

    ShowMemberListCache(playerid);
}

static LoadMemberListAndShow(playerid) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "SELECT ID, Name, OrgLevel FROM Characters WHERE OrgID=%d",
        gOrgID[playerid]
    );

    mysql_tquery(gDBHandle, gQuery, "OrganisationMenu_OnMbrListLoaded", "i", playerid);
}

static ShowLevelFlagsList(playerid) {
    static const kDialogBodyTemplate[] =    \
        "@\t{%s}Convidar\t \n"              \
        "@\t{%s}Demitir\t \n"               \
        "@\t{%s}Promover\t \n"              \
        "@\t{%s}Adicionar itens\t \n"       \
        "@\t{%s}Remover itens\t "
    ;

    new orgID = gOrgID[playerid];
    new levelID = gLevelID[playerid];
    new flags = gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Flags];

    format(
        gHugeBuffer, kHugeBufferLength,
        kDialogBodyTemplate,
        (flags & kOrganisationLevelFlag_Invite) != 0 ? "00FF00" : "FF0000",
        (flags & kOrganisationLevelFlag_Remove) != 0 ? "00FF00" : "FF0000",
        (flags & kOrganisationLevelFlag_Promote) != 0 ? "00FF00" : "FF0000",
        (flags & kOrganisationLevelFlag_AddItemToChest) != 0 ? "00FF00" : "FF0000",
        (flags & kOrganisationLevelFlag_RemoveItemFromChest) != 0 ? "00FF00" : "FF0000"
    );

    new elementCount = 5;

    if (!OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind])) {
        strcatf(
            gHugeBuffer, kHugeBufferLength,
            "\n@\t{%s}Reparar cofres\t ",
            (flags & kOrganisationLevelFlag_RepairSafe) != 0 ? "00FF00" : "FF0000"
        );

        elementCount += 1;
    }

    DialogShow(playerid, OrgMenu_ChangeLevelFlags, DIALOG_STYLE_TABLIST, elementCount, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Menu", gHugeBuffer, "Alternar", "Voltar");

    return 1;
}

static ShowLevelList(playerid) {
    new orgID = gOrgID[playerid];

    gHugeBuffer[0] = EOS;

    for (new i; i < kOrganisation_MaxLevels; ++i)
        strcatf(gHugeBuffer, kHugeBufferLength, "@\t{0086FF}%d\t{B1B1B1}%s\n", i, gOrganisationsLevels[orgID][i][sOrganisationLevel_Name]);

    DialogShow(playerid, OrgMenu_LevelList, DIALOG_STYLE_TABLIST, kOrganisation_MaxLevels, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Menu", gHugeBuffer, "Selecionar", "Voltar");

    return 1;
}

static ShowMainMenu(playerid, orgID) {
    static const kDialogBodyTemplate[] =    \
        "@\t{0086FF}Informações\t \n"       \
        "@\t{0086FF}Gerenciar membros\t \n" \
        "@\t{0086FF}Gerenciar cargos\t \n"  \
        "@\t{0086FF}Doar dinheiro\t \n"     \
    ;

    new elementCount = 4;

    strcopy(gHugeBuffer, kDialogBodyTemplate, kHugeBufferLength);

    if (gPlayers[playerid][sPlayer_OrgLevel] == kOrganisation_MaxLevels && gPlayers[playerid][sPlayer_OrgID] == orgID) {
        strcat(
            gHugeBuffer,
            "@\t{0086FF}Retirar o dinheiro\t \n" \
            "@\t{0086FF}Renovar\t ",
            kHugeBufferLength
        );

        elementCount += 2;
    }

    gOrgID[playerid] = orgID;
    DialogShow(playerid, OrgMenu_Main, DIALOG_STYLE_TABLIST, elementCount, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Menu", gHugeBuffer, "Selecionar", "Fechar");

    return 1;
}

OrganisationMenu_OnPlayerApproachIntbl(playerid, vehicleid, orgID) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    Interactable_AddToMenu(
        playerid,
        true,
        OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind]) ? "Menu da organizacao" : "Menu da corporacao",
        __addressof(ShowMainMenu),
        orgID
    );
}
