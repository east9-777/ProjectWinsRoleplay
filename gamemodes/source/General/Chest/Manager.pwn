/*---------------------------------------------------------------------------------------------
 *  File: General/Chest/Manager.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gPEditingChestID[MAX_PLAYERS];

static ChestInteractaction_OpenMenu(playerid, chestID) {
    switch (gChests[chestID][sChest_OwnerKind]) {
        case eChestOwnerKind_None:
            return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");

        case eChestOwnerKind_Character: {
            if (gChests[chestID][sChest_OwnerDBID] != gPlayers[playerid][sPlayer_CharDBID])
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");
        }

        case eChestOwnerKind_Organisation: {
            new orgID = gPlayers[playerid][sPlayer_OrgID];

            if (orgID == kOrganisation_InvalidID || orgID != gChests[chestID][sChest_OwnerDBID])
                return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");
        }

        case eChestOwnerKind_All: {}
    }

    Chest_OpenMenu(playerid, chestID);

    return 1;
}

static ChestInteractaction_Edit(playerid, chestID) {
    EditDynamicObject(playerid, gChests[chestID][sChest_Object]);
    gPEditingChestID[playerid] = chestID;
}

static ChestInteractaction_Delete(playerid, chestID) {
    Chest_Destroy(chestID);
    Streamer_Update(playerid);

    if (gChests[chestID][sChest_OwnerKind] == eChestOwnerKind_Organisation) {
        p1foreach (new orgID : gOrganisationsPool) {
            if (gOrganisations[orgID][sOrganisation_ChestID] != chestID)
                continue;

            gOrganisations[orgID][sOrganisation_ChestID] = kChest_InvalidID;

            mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Orgs SET ChestID=%d WHERE ID=%d", kChest_InvalidID, orgID);
            mysql_tquery(gDBHandle, gQuery);

            break;
        }
    }
}

static OnPlayerApproachIntbl(playerid, vehicleid, chestID) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    Interactable_AddToMenu(playerid, true, "Abrir bau", __addressof(ChestInteractaction_OpenMenu), chestID);

    if (gPlayers[playerid][sPlayer_AdminLevel] == kAdminLevel_CEO && gPlayers[playerid][sPlayer_IsInAdminMode]) {
        Interactable_AddToMenu(playerid, true, "Editar bau", __addressof(ChestInteractaction_Edit), chestID);
        Interactable_AddToMenu(playerid, true, "Deletar bau", __addressof(ChestInteractaction_Delete), chestID);
    }
}

static LoadChest(chestID, bool:advance) {
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT * FROM Chests WHERE ID=%d", chestID);
    mysql_tquery(gDBHandle, gQuery, "Chest_OnLoaded", "ii", chestID, advance);
}

PUBLIC:Chest_OnLoaded(chestID, bool:advance) {
    if (advance) {
        if (chestID + 1 < kChest_MaxCount)
            LoadChest(chestID + 1, true);
    }

    if (cache_num_rows() == 0)
        return;
    if (Pool_Alloc(gChestsPool, chestID) == POOL_INVALID_VAL) {
        printf("ERROR: Pool_Alloc(gChestsPool, %d) == POOL_INVALID_VAL", chestID);
        return;
    }

    new model;
    new Float:x, Float:y, Float:z, Float:r;

    cache_get_value_int(0, "Model", model);
    cache_get_value_int(0, "OwnerKind", _:gChests[chestID][sChest_OwnerKind]);
    cache_get_value_int(0, "OwnerID", gChests[chestID][sChest_OwnerDBID]);
    cache_get_value_float(0, "X", x);
    cache_get_value_float(0, "Y", y);
    cache_get_value_float(0, "Z", z);
    cache_get_value_float(0, "R", r);

    gChests[chestID][sChest_Object] = CreateDynamicObject(model, x, y, z, 0.0, 0.0, r, 0, 0);
    gChests[chestID][sChest_Label] = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} para abrir o bau", COLOUR_WHITE, x, y, z, 5.0, .worldid = 0);

    for (new i, j = 8; i < kChest_SlotCount; ++i, ++j)
        cache_get_value_index_int(0, j, gChests[chestID][sChest_Items][i]);

    for (new i, j = 8 + kChest_SlotCount; i < kChest_SlotCount; ++i, ++j)
        cache_get_value_index_int(0, j, gChests[chestID][sChest_Amount][i]);

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gChests[chestID][sChest_Label], chestID);
}

Chest_Create(eChestOwnerKind:ownerKind, ownerDBID, model, Float:x, Float:y, Float:z, Float:r) {
    new chestID = Pool_Alloc(gChestsPool);

    if (chestID == POOL_INVALID_VAL)
        return kChest_InvalidID;

    gChests[chestID][sChest_Object] = CreateDynamicObject(model, x, y, z, 0.0, 0.0, r, 0, 0);
    gChests[chestID][sChest_Label] = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} para abrir o bau", COLOUR_WHITE, x, y, z, 5.0, .worldid = 0);

    gChests[chestID][sChest_OwnerKind] = ownerKind;
    gChests[chestID][sChest_OwnerDBID] = ownerDBID;

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gChests[chestID][sChest_Label], chestID);

    for (new i; i < kChest_SlotCount; ++i) {
        gChests[chestID][sChest_Items][i] = kItem_None;
        gChests[chestID][sChest_Amount][i] = 0;
    }

    mysql_format(
        gDBHandle, gQuery, sizeof gQuery,
        "INSERT INTO Chests (ID,Model,OwnerKind,OwnerID,X,Y,Z,R) VALUES (%d, %d, %d, %d, %f, %f, %f, %f)",
        chestID, model, _:ownerKind, ownerDBID, x, y, z, r
    );

    mysql_tquery(gDBHandle, gQuery);

    return chestID;
}

Chest_Destroy(chestID) {
    DestroyDynamicObject(gChests[chestID][sChest_Object]);
    DestroyDynamic3DTextLabel(gChests[chestID][sChest_Label]);

    Pool_Dealloc(gChestsPool, chestID);
    
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "DELETE FROM Chests WHERE ID=%d", chestID);
    mysql_tquery(gDBHandle, gQuery);
}

Chest_Clear(chestID) {
    for (new i; i < kChest_SlotCount; ++i) {
        gChests[chestID][sChest_Items][i] = kItem_None;
        gChests[chestID][sChest_Amount][i] = 0;
    }

    Chest_SaveItems(chestID);
}

Chest_SetOwner(chestID, eChestOwnerKind:ownerKind, ownerDBID) {
    gChests[chestID][sChest_OwnerKind] = ownerKind;
    gChests[chestID][sChest_OwnerDBID] = ownerDBID;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Chests SET OwnerKind=%d, OwnerID=%d WHERE ID=%d", _:ownerKind, ownerDBID, chestID);
    mysql_tquery(gDBHandle, gQuery);
}

Chest_SaveItems(chestID) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "UPDATE Chests SET " \
            "I0=%d, A0=%d," \
            "I1=%d, A1=%d," \
            "I2=%d, A2=%d," \
            "I3=%d, A3=%d," \
            "I4=%d, A4=%d," \
            "I5=%d, A5=%d," \
            "I6=%d, A6=%d," \
            "I7=%d, A7=%d," \
            "I8=%d, A8=%d," \
            "I9=%d, A9=%d," \
            "I10=%d, A10=%d," \
            "I11=%d, A11=%d," \
            "I12=%d, A12=%d," \
            "I13=%d, A13=%d," \
            "I14=%d, A14=%d," \
            "I15=%d, A15=%d," \
            "I16=%d, A16=%d," \
            "I17=%d, A17=%d," \
            "I18=%d, A18=%d," \
            "I19=%d, A19=%d " \
        "WHERE ID=%d",

        gChests[chestID][sChest_Items][0], gChests[chestID][sChest_Amount][0],
        gChests[chestID][sChest_Items][1], gChests[chestID][sChest_Amount][1],
        gChests[chestID][sChest_Items][2], gChests[chestID][sChest_Amount][2],
        gChests[chestID][sChest_Items][3], gChests[chestID][sChest_Amount][3],
        gChests[chestID][sChest_Items][4], gChests[chestID][sChest_Amount][4],
        gChests[chestID][sChest_Items][5], gChests[chestID][sChest_Amount][5],
        gChests[chestID][sChest_Items][6], gChests[chestID][sChest_Amount][6],
        gChests[chestID][sChest_Items][7], gChests[chestID][sChest_Amount][7],
        gChests[chestID][sChest_Items][8], gChests[chestID][sChest_Amount][8],
        gChests[chestID][sChest_Items][9], gChests[chestID][sChest_Amount][9],
        gChests[chestID][sChest_Items][10], gChests[chestID][sChest_Amount][10],
        gChests[chestID][sChest_Items][11], gChests[chestID][sChest_Amount][11],
        gChests[chestID][sChest_Items][12], gChests[chestID][sChest_Amount][12],
        gChests[chestID][sChest_Items][13], gChests[chestID][sChest_Amount][13],
        gChests[chestID][sChest_Items][14], gChests[chestID][sChest_Amount][14],
        gChests[chestID][sChest_Items][15], gChests[chestID][sChest_Amount][15],
        gChests[chestID][sChest_Items][16], gChests[chestID][sChest_Amount][16],
        gChests[chestID][sChest_Items][17], gChests[chestID][sChest_Amount][17],
        gChests[chestID][sChest_Items][18], gChests[chestID][sChest_Amount][18],
        gChests[chestID][sChest_Items][19], gChests[chestID][sChest_Amount][19],
        chestID
    );

    mysql_tquery(gDBHandle, gQuery);
}

hook OnDatabaseLoaded() {
    mysql_query_file(gDBHandle, "SQL/Chest.sql", false);
    Pool_Init(gChestsPool);
    LoadChest(0, true);

    return 1;
}

hook SaveAll() {
    p1foreach(new chestID : gChestsPool)
        Chest_SaveItems(chestID);

    return 1;
}

hook OnPlayerConnect(playerid) {
    gPEditingChestID[playerid] = kChest_InvalidID;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    gPEditingChestID[playerid] = kChest_InvalidID;

    return 1;
}

hook OnPlayerEditDynamicObject(playerid, objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz) {
    if (gPEditingChestID[playerid] == kChest_InvalidID || response != EDIT_RESPONSE_FINAL)
        return 1;

    new chestID = gPEditingChestID[playerid];
    gPEditingChestID[playerid] = kChest_InvalidID;

    SetDynamicObjectPos(gChests[chestID][sChest_Object], x, y, z);
    SetDynamicObjectRot(gChests[chestID][sChest_Object], 0.0, 0.0, rz);

    DestroyDynamic3DTextLabel(gChests[chestID][sChest_Label]);
    gChests[chestID][sChest_Label] = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} para abrir o bau", COLOUR_WHITE, x, y, z, 5.0, .worldid = 0);

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gChests[chestID][sChest_Label], chestID);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Chests SET X=%f,Y=%f,Z=%f,R=%f WHERE ID=%d", x, y, z, rz, chestID);
    mysql_tquery(gDBHandle, gQuery);

    Streamer_Update(playerid);

    return 1;
}
