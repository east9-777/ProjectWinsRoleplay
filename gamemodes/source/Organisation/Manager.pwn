/*---------------------------------------------------------------------------------------------
 *  File: Organisation/Manager.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static Organisation_InitLevel(orgID, levelID, const name[], flags) {
    strcopy(gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Name], name);
    gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Flags] = flags;
}

Organisation_Create(const data[sOrganisation]) {
    new orgID = Pool_Alloc(gOrganisationsPool);

    if (orgID == POOL_INVALID_VAL)
        return kOrganisation_InvalidID;

    Organisation_InitLevel(orgID, 0, "Cargo A", kOrganisationLevelFlag_RepairSafe);
    Organisation_InitLevel(orgID, 1, "Cargo B", kOrganisationLevelFlag_RepairSafe | kOrganisationLevelFlag_AddItemToChest);
    Organisation_InitLevel(orgID, 2, "Cargo C", kOrganisationLevelFlag_RepairSafe | kOrganisationLevelFlag_AddItemToChest);
    Organisation_InitLevel(orgID, 3, "Cargo D", kOrganisationLevelFlag_RepairSafe | kOrganisationLevelFlag_Invite | kOrganisationLevelFlag_Promote | kOrganisationLevelFlag_AddItemToChest | kOrganisationLevelFlag_RemoveItemFromChest);
    Organisation_InitLevel(orgID, 4, "Cargo E", kOrganisationLevelFlag_RepairSafe | kOrganisationLevelFlag_Invite | kOrganisationLevelFlag_Promote | kOrganisationLevelFlag_Remove | kOrganisationLevelFlag_AddItemToChest | kOrganisationLevelFlag_RemoveItemFromChest);

    gOrganisations[orgID][sOrganisation_IsActive] = true;
    gOrganisations[orgID][sOrganisation_Kind] = data[sOrganisation_Kind];
    gOrganisations[orgID][sOrganisation_Tasks] = data[sOrganisation_Tasks];
    gOrganisations[orgID][sOrganisation_MaxMembersCount] = data[sOrganisation_MaxMembersCount];
    gOrganisations[orgID][sOrganisation_Colour] = data[sOrganisation_Colour];
    gOrganisations[orgID][sOrganisation_Price] = data[sOrganisation_Price];
    gOrganisations[orgID][sOrganisation_ExpireDuration] = data[sOrganisation_ExpireDuration];

    strcopy(gOrganisations[orgID][sOrganisation_Name], data[sOrganisation_Name]);
    strcopy(gOrganisations[orgID][sOrganisation_OwnerName], "Ninguem");

    memcpy(_:gOrganisations[orgID][sOrganisation_MenuLocation], _:data[sOrganisation_MenuLocation], 0, 3 * 4);
    memcpy(_:gOrganisations[orgID][sOrganisation_SpawnLocation], _:data[sOrganisation_SpawnLocation], 0, 4 * 4);
    memcpy(_:gOrganisations[orgID][sOrganisation_TableLocation], _:data[sOrganisation_TableLocation], 0, 4 * 4);

    for (new i; i < kOrganisation_MaxMembers; ++i)
        gOrganisations[orgID][sOrganisation_OnlineMembers][i] = INVALID_PLAYER_ID;

    gOrganisations[orgID][sOrganisation_OwnerDBID] = kCharacter_InvalidDBID;
    gOrganisations[orgID][sOrganisation_OnlineMembersCount] = 0;
    gOrganisations[orgID][sOrganisation_MembersCount] = 0;
    gOrganisations[orgID][sOrganisation_Warnings] = 0;
    gOrganisations[orgID][sOrganisation_CreationTs] = Now();
    gOrganisations[orgID][sOrganisation_ExpireTs] = Timestamp:0;
    gOrganisations[orgID][sOrganisation_ChestID] = data[sOrganisation_ChestID];
    gOrganisations[orgID][sOrganisation_Money] = 0;

    Organisation_CreateEntities(orgID);

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "INSERT INTO Orgs (ID,Name,Colour,Price,CreationTs,ExpireTs,ExpireDur,Kind,Tasks,ChestID,MenuX,MenuY,MenuZ,SpawnX,SpawnY,SpawnZ,SpawnR,TableX,TableY,TableZ,TableR) " \
        "VALUES (%d,'%e',%d,%d,%d,%d,%d,%d,%d,%d,%f,%f,%f,%f,%f,%f,%f,%f,%f,%f,%f)",

        orgID,
        gOrganisations[orgID][sOrganisation_Name],
        gOrganisations[orgID][sOrganisation_Colour],
        gOrganisations[orgID][sOrganisation_Price],
        _:gOrganisations[orgID][sOrganisation_CreationTs],
        _:gOrganisations[orgID][sOrganisation_ExpireTs],
        _:gOrganisations[orgID][sOrganisation_ExpireDuration],
        gOrganisations[orgID][sOrganisation_Kind],
        gOrganisations[orgID][sOrganisation_Tasks],
        gOrganisations[orgID][sOrganisation_ChestID],
        gOrganisations[orgID][sOrganisation_MenuLocation][0],
        gOrganisations[orgID][sOrganisation_MenuLocation][1],
        gOrganisations[orgID][sOrganisation_MenuLocation][2],
        gOrganisations[orgID][sOrganisation_SpawnLocation][0],
        gOrganisations[orgID][sOrganisation_SpawnLocation][1],
        gOrganisations[orgID][sOrganisation_SpawnLocation][2],
        gOrganisations[orgID][sOrganisation_SpawnLocation][3],
        gOrganisations[orgID][sOrganisation_TableLocation][0],
        gOrganisations[orgID][sOrganisation_TableLocation][1],
        gOrganisations[orgID][sOrganisation_TableLocation][2],
        gOrganisations[orgID][sOrganisation_TableLocation][3]
    );

    mysql_tquery(gDBHandle, gQuery);

    /* -------------------------------- Levels -------------------------------- */

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "INSERT INTO OrgsLevels (ID, Name, Flags) "  \
        "VALUES "                                    \
            "(%d, '%s', %d),"                        \
            "(%d, '%s', %d),"                        \
            "(%d, '%s', %d),"                        \
            "(%d, '%s', %d),"                        \
            "(%d, '%s', %d) ",

        orgID * kOrganisation_MaxLevels + 0,
        gOrganisationsLevels[orgID][0][sOrganisationLevel_Name],
        gOrganisationsLevels[orgID][0][sOrganisationLevel_Flags],

        orgID * kOrganisation_MaxLevels + 1,
        gOrganisationsLevels[orgID][1][sOrganisationLevel_Name],
        gOrganisationsLevels[orgID][1][sOrganisationLevel_Flags],

        orgID * kOrganisation_MaxLevels + 2,
        gOrganisationsLevels[orgID][2][sOrganisationLevel_Name],
        gOrganisationsLevels[orgID][2][sOrganisationLevel_Flags],

        orgID * kOrganisation_MaxLevels + 3,
        gOrganisationsLevels[orgID][3][sOrganisationLevel_Name],
        gOrganisationsLevels[orgID][3][sOrganisationLevel_Flags],

        orgID * kOrganisation_MaxLevels + 4,
        gOrganisationsLevels[orgID][4][sOrganisationLevel_Name],
        gOrganisationsLevels[orgID][4][sOrganisationLevel_Flags]
    );

    mysql_tquery(gDBHandle, gQuery);

    Organisations_UpdateLists();

    return orgID;
}

Organisation_Destroy(orgID) {
    new playerid;

    for (new i; i < kOrganisation_MaxMembers; ++i) {
        playerid = gOrganisations[orgID][sOrganisation_OnlineMembers][i];

        if (playerid == INVALID_PLAYER_ID)
            continue;

        gPlayers[playerid][sPlayer_OrgID] = kOrganisation_InvalidID;
        gPlayers[playerid][sPlayer_OrgLevel] = kOrganisation_InvalidLevelID;
    }

    Organisation_DestroyEntities(orgID);

    if (gOrganisations[orgID][sOrganisation_ChestID] != kChest_InvalidID)
        Chest_Destroy(gOrganisations[orgID][sOrganisation_ChestID]);

    gOrganisations[orgID][sOrganisation_IsActive] = false;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Characters SET OrgID=%d, OrgLevel=%d WHERE OrgID=%d", kOrganisation_InvalidID, kOrganisation_InvalidLevelID, orgID);
    mysql_tquery(gDBHandle, gQuery);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "DELETE FROM Orgs WHERE ID=%d", orgID);
    mysql_tquery(gDBHandle, gQuery);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "DELETE FROM OrgsLevels WHERE ID BETWEEN %d AND %d", orgID * kOrganisation_MaxLevels, orgID * kOrganisation_MaxLevels + kOrganisation_MaxLevels - 1);
    mysql_tquery(gDBHandle, gQuery);

    Pool_Dealloc(gOrganisationsPool, orgID);

    Organisations_UpdateLists();
}

Organisation_Reset(orgID) {
    new playerid;

    for (new i; i < kOrganisation_MaxMembers; ++i) {
        playerid = gOrganisations[orgID][sOrganisation_OnlineMembers][i];

        if (playerid == INVALID_PLAYER_ID)
            continue;

        gPlayers[playerid][sPlayer_OrgID] = kOrganisation_InvalidID;
        gPlayers[playerid][sPlayer_OrgLevel] = kOrganisation_InvalidLevelID;
    }

    gOrganisations[orgID][sOrganisation_OwnerDBID] = kCharacter_InvalidDBID;
    gOrganisations[orgID][sOrganisation_OnlineMembersCount] = 0;
    gOrganisations[orgID][sOrganisation_MembersCount] = 0;
    gOrganisations[orgID][sOrganisation_Warnings] = 0;
    gOrganisations[orgID][sOrganisation_ExpireTs] = Timestamp:0;
    gOrganisations[orgID][sOrganisation_Money] = 0;

    strcopy(gOrganisations[orgID][sOrganisation_OwnerName], "Ninguem");

    if (gOrganisations[orgID][sOrganisation_ChestID] != kChest_InvalidID)
        Chest_Clear(gOrganisations[orgID][sOrganisation_ChestID]);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Characters SET OrgID=%d, OrgLevel=%d WHERE OrgID=%d", kOrganisation_InvalidID, kOrganisation_InvalidLevelID, orgID);
    mysql_tquery(gDBHandle, gQuery);

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "UPDATE Orgs SET Warnings=0, Money=0, ExpireTs=%d, OwnerID=%d WHERE ID=%d",
        _:gOrganisations[orgID][sOrganisation_ExpireTs],
        kCharacter_InvalidDBID,
        orgID
    );

    mysql_tquery(gDBHandle, gQuery);

    Organisation_DestroyMenu(orgID);
    Organisation_CreateMenu(orgID);

    Organisations_UpdateLists();
}

static Organisation_CreateMenu(orgID) {
    gOrganisations[orgID][sOrganisation_MenuPickup] = CreateDynamicPickup(
        1314,
        1,
        gOrganisations[orgID][sOrganisation_MenuLocation][0],
        gOrganisations[orgID][sOrganisation_MenuLocation][1],
        gOrganisations[orgID][sOrganisation_MenuLocation][2],
        0
    );

    format(
        gHugeBuffer,
        kHugeBufferLength,
        "%s {B1B1B1}ID: %d\n{FFFFFF}Dono: {B1B1B1}%s\n{FFFFFF}Pressione {909090}[Y]{FFFFFF} para abrir o menu da %s",
        gOrganisations[orgID][sOrganisation_Name],
        orgID,
        gOrganisations[orgID][sOrganisation_OwnerName],
        OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind]) ? "organização" : "corporação"
    );

    gOrganisations[orgID][sOrganisation_MenuTextLabel] = CreateDynamic3DTextLabel(
        gHugeBuffer,
        gOrganisations[orgID][sOrganisation_Colour],
        gOrganisations[orgID][sOrganisation_MenuLocation][0],
        gOrganisations[orgID][sOrganisation_MenuLocation][1],
        gOrganisations[orgID][sOrganisation_MenuLocation][2],
        5.0,
        .worldid = 0
    );

    Interactable_Register(__addressof(OrganisationMenu_OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gOrganisations[orgID][sOrganisation_MenuTextLabel], orgID);    
}

static Organisation_DestroyMenu(orgID) {
    DestroyDynamicPickup(gOrganisations[orgID][sOrganisation_MenuPickup]);
    DestroyDynamic3DTextLabel(gOrganisations[orgID][sOrganisation_MenuTextLabel]);   
}

Organisation_CreateEntities(orgID) {
    Organisation_CreateMenu(orgID);
    Organisation_CreateTable(orgID);
}

Organisation_DestroyEntities(orgID) {
    Organisation_DestroyMenu(orgID);
    Organisation_DestroyTable(orgID);
}

Organisation_UpdateEntities(orgID) {
    Organisation_DestroyMenu(orgID);
    Organisation_CreateMenu(orgID);
}

Organisation_AddMember(orgID, playerid, levelID) {
    if (gOrganisations[orgID][sOrganisation_MembersCount] == kOrganisation_MaxMembers)
        return 0;

    if (levelID == kOrganisation_MaxLevels) {
        if (gOrganisations[orgID][sOrganisation_OwnerDBID] != kCharacter_InvalidDBID)
            return 0;

        gOrganisations[orgID][sOrganisation_OwnerDBID] = gPlayers[playerid][sPlayer_CharDBID];

        strcopy(gOrganisations[orgID][sOrganisation_OwnerName], gPlayers[playerid][sPlayer_CharName]);

        Organisation_UpdateEntities(orgID);
        Organisations_UpdateLists();

        mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Orgs SET OwnerID=%d WHERE ID=%d", gPlayers[playerid][sPlayer_CharDBID], orgID);
        mysql_tquery(gDBHandle, gQuery);
    }

    for (new i; i < kOrganisation_MaxMembers; ++i) {
        if (gOrganisations[orgID][sOrganisation_OnlineMembers][i] == INVALID_PLAYER_ID) {
            gOrganisations[orgID][sOrganisation_OnlineMembers][i] = playerid;
            break;
        }
    }

    gOrganisations[orgID][sOrganisation_MembersCount] += 1;
    gOrganisations[orgID][sOrganisation_OnlineMembersCount] += 1;

    gPlayers[playerid][sPlayer_OrgID] = orgID;
    gPlayers[playerid][sPlayer_OrgLevel] = levelID;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Characters SET OrgID=%d, OrgLevel=%d WHERE ID=%d", orgID, levelID, gPlayers[playerid][sPlayer_CharDBID]);
    mysql_tquery(gDBHandle, gQuery);

    return 1;
}

Organisation_RemoveMemberDBID(orgID, memberDBID) {
    new playerid;

    for (new i; i < kOrganisation_MaxMembers; ++i) {
        playerid = gOrganisations[orgID][sOrganisation_OnlineMembers][i];

        if (playerid == INVALID_PLAYER_ID || gPlayers[playerid][sPlayer_CharDBID] != memberDBID)
            continue;

        gOrganisations[orgID][sOrganisation_OnlineMembers][i] = INVALID_PLAYER_ID;
        gOrganisations[orgID][sOrganisation_OnlineMembersCount] -= 1;

        gPlayers[playerid][sPlayer_OrgID] = kOrganisation_InvalidID;
        gPlayers[playerid][sPlayer_OrgLevel] = kOrganisation_InvalidLevelID;

        break;
    }

    if (memberDBID == gOrganisations[orgID][sOrganisation_OwnerDBID]) {
        gOrganisations[orgID][sOrganisation_OwnerDBID] = kCharacter_InvalidDBID;

        strcopy(gOrganisations[orgID][sOrganisation_OwnerName], "Ninguem");

        Organisation_UpdateEntities(orgID);
        Organisations_UpdateLists();
    }

    gOrganisations[orgID][sOrganisation_MembersCount] -= 1;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Characters SET OrgID=%d, OrgLevel=%d WHERE ID=%d", kOrganisation_InvalidID, kOrganisation_InvalidLevelID, memberDBID);
    mysql_tquery(gDBHandle, gQuery);
}

Organisation_SendMessageF(orgID, colour, const fmat[], ...) {
    if (YSI_CheckNumargs__(3))
        return Organisation_SendMessage(orgID, colour, fmat);

    format(gHugeBuffer, kHugeBufferLength, fmat, ___(3));
    return Organisation_SendMessage(orgID, colour, gHugeBuffer);
}

Organisation_SendMessage(orgID, colour, const msg[]) {
    new tmp = gOrganisations[orgID][sOrganisation_OnlineMembersCount];

    if (tmp == 0)
        return 1;

    new playerid;

    for (new i; i < kOrganisation_MaxMembers; ++i) {
        playerid = gOrganisations[orgID][sOrganisation_OnlineMembers][i];

        if (playerid == INVALID_PLAYER_ID)
            continue;

        SendClientMessage(playerid, colour, msg);

        if (--tmp == 0)
            break;
    }

    return 1;
}

Organisation_IsLevelAllowedToDo(orgID, levelID, flag) {
    if (levelID == kOrganisation_MaxLevels)
        return 1;

    return (gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Flags] & flag) != 0;
}

Organisation_GetLevelName(orgID, levelID, output[], maxLength = sizeof output) {
    if (levelID >= kOrganisation_MaxLevels)
        strcopy(output, "Lider", maxLength);
    else
        strcopy(output, gOrganisationsLevels[orgID][levelID][sOrganisationLevel_Name], maxLength);
}

OrganisationKind_GetName(kind) {
    static const kNames[][16] = {
        "Polícia",
        "Tático",
        "Operacional",
        "Máfia",
        "Facção",
        "Gangue"
    };

    return kNames[kind];
}

Organisations_UpdateLists() {
    strcopy(gCriminalOrgsListDialogBody, "ID\tNome\tDono\n");
    strcopy(gNonCriminalOrgsListDialogBody, "ID\tNome\tDono\n");

    p1foreach (new orgID : gOrganisationsPool) {
        if (OrganisationKind_IsCriminal(gOrganisations[orgID][sOrganisation_Kind])) {
            strcatf(
                gCriminalOrgsListDialogBody, sizeof gCriminalOrgsListDialogBody,
                "{FFFFFF}%d\t{%06x}%s\t{B1B1B1}%s\n",
                orgID,
                (gOrganisations[orgID][sOrganisation_Colour] >> 8) & 0x00FFFFFF,
                gOrganisations[orgID][sOrganisation_Name],
                gOrganisations[orgID][sOrganisation_OwnerName]
            );
        }
        else {
            strcatf(
                gNonCriminalOrgsListDialogBody, sizeof gNonCriminalOrgsListDialogBody,
                "{FFFFFF}%d\t{%06x}%s\t{B1B1B1}%s\n",
                orgID,
                (gOrganisations[orgID][sOrganisation_Colour] >> 8) & 0x00FFFFFF,
                gOrganisations[orgID][sOrganisation_Name],
                gOrganisations[orgID][sOrganisation_OwnerName]
            );
        }
    }
}

hook OnChangeHour(Timestamp:now, hour) {
    if (hour != 0)
        return;

    p1foreach(new orgID : gOrganisationsPool) {
        if (now < gOrganisations[orgID][sOrganisation_ExpireTs] || gOrganisations[orgID][sOrganisation_ExpireTs] == Timestamp:0)
            continue;

        mysql_format(
            gDBHandle,
            gQuery, sizeof gQuery,
            "UPDATE Characters SET Msg='Sua organização não foi renovada e foi dissolvida' WHERE OrgID=%d AND OrgLevel=%d",
            orgID, kOrganisation_MaxLevels
        );

        mysql_tquery(gDBHandle, gQuery);

        Organisation_SendMessage(orgID, COLOUR_WARNING, "================================================================================================");
        Organisation_SendMessage(orgID, COLOUR_WARNING, "|           A organização em que você está foi dissolvida por não ter sido renovada.           |");
        Organisation_SendMessage(orgID, COLOUR_WARNING, "================================================================================================");

        Organisation_Destroy(orgID);
    }
}

hook OnPlayerCharLoaded(playerid) {
    if (gPlayers[playerid][sPlayer_OrgID] == kOrganisation_InvalidID)
        return 1;

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    for (new i; i < kOrganisation_MaxMembers; ++i) {
        if (gOrganisations[orgID][sOrganisation_OnlineMembers][i] != INVALID_PLAYER_ID)
            continue;

        gOrganisations[orgID][sOrganisation_OnlineMembers][i] = playerid;
        break;
    }

    gOrganisations[orgID][sOrganisation_OnlineMembersCount] += 1;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPlayers[playerid][sPlayer_OrgID] == kOrganisation_InvalidID)
        return 1;

    new orgID = gPlayers[playerid][sPlayer_OrgID];

    for (new i; i < kOrganisation_MaxMembers; ++i) {
        if (gOrganisations[orgID][sOrganisation_OnlineMembers][i] != playerid)
            continue;

        gOrganisations[orgID][sOrganisation_OnlineMembers][i] = INVALID_PLAYER_ID;
        break;
    }

    gOrganisations[orgID][sOrganisation_OnlineMembersCount] -= 1;

    return 1;
}
