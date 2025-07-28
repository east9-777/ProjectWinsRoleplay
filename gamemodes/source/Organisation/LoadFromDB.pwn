/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

hook OnDatabaseLoaded() {
    Pool_Init(gOrganisationsPool);

    mysql_query_file(gDBHandle, "SQL/Organisation.sql", false);
    LoadOrganisation(0);

    return 1;
}

static LoadOrganisation(orgID) {
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT O.*, C.Name OwnerName FROM Orgs O LEFT JOIN Characters C ON C.ID=O.OwnerID WHERE O.ID=%d", orgID);
    mysql_tquery(gDBHandle, gQuery, "Organisation_OnLoaded", "i", orgID);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT Name, Flags FROM OrgsLevels WHERE ID BETWEEN %d AND %d ORDER BY ID ASC", orgID * kOrganisation_MaxLevels, orgID * kOrganisation_MaxLevels + kOrganisation_MaxLevels - 1);
    mysql_tquery(gDBHandle, gQuery, "Organisation_OnLevelsLoaded", "i", orgID);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT * FROM OrgEquipment WHERE ID=%d", orgID);
    mysql_tquery(gDBHandle, gQuery, "Organisation_OnEquipmentLoaded", "i", orgID);
}

PUBLIC:Organisation_OnLoaded(orgID) {
    if (cache_num_rows() == 0) {
        if (orgID + 1 < kOrganisation_MaxCount)
            LoadOrganisation(orgID + 1);
        else
            Organisations_UpdateLists();

        return;
    }

    if (Pool_Alloc(gOrganisationsPool, orgID) == POOL_INVALID_VAL) {
        printf("ERROR: Pool_Alloc(gOrganisationsPool, %d) == POOL_INVALID_VAL", orgID);
        return;
    }

    cache_get_value(0, "Name", gOrganisations[orgID][sOrganisation_Name]);
    cache_get_value_int(0, "OwnerID", gOrganisations[orgID][sOrganisation_OwnerDBID]);
    cache_get_value_int(0, "Colour", gOrganisations[orgID][sOrganisation_Colour]);
    cache_get_value_int(0, "Warnings", gOrganisations[orgID][sOrganisation_Warnings]);
    cache_get_value_int(0, "Money", gOrganisations[orgID][sOrganisation_Money]);
    cache_get_value_int(0, "Price", gOrganisations[orgID][sOrganisation_Price]);
    cache_get_value_int(0, "CreationTs", _:gOrganisations[orgID][sOrganisation_CreationTs]);
    cache_get_value_int(0, "ExpireTs", _:gOrganisations[orgID][sOrganisation_ExpireTs]);
    cache_get_value_int(0, "ExpireDur", _:gOrganisations[orgID][sOrganisation_ExpireDuration]);
    cache_get_value_int(0, "Kind", gOrganisations[orgID][sOrganisation_Kind]);
    cache_get_value_int(0, "Tasks", gOrganisations[orgID][sOrganisation_Tasks]);
    cache_get_value_float(0, "MenuX", gOrganisations[orgID][sOrganisation_MenuLocation][0]);
    cache_get_value_float(0, "MenuY", gOrganisations[orgID][sOrganisation_MenuLocation][1]);
    cache_get_value_float(0, "MenuZ", gOrganisations[orgID][sOrganisation_MenuLocation][2]);
    cache_get_value_float(0, "SpawnX", gOrganisations[orgID][sOrganisation_SpawnLocation][0]);
    cache_get_value_float(0, "SpawnY", gOrganisations[orgID][sOrganisation_SpawnLocation][1]);
    cache_get_value_float(0, "SpawnZ", gOrganisations[orgID][sOrganisation_SpawnLocation][2]);
    cache_get_value_float(0, "SpawnR", gOrganisations[orgID][sOrganisation_SpawnLocation][3]);
    cache_get_value_float(0, "TableX", gOrganisations[orgID][sOrganisation_TableLocation][0]);
    cache_get_value_float(0, "TableY", gOrganisations[orgID][sOrganisation_TableLocation][1]);
    cache_get_value_float(0, "TableZ", gOrganisations[orgID][sOrganisation_TableLocation][2]);
    cache_get_value_float(0, "TableR", gOrganisations[orgID][sOrganisation_TableLocation][3]);
    cache_get_value_float(0, "VehMenuX", gOrganisations[orgID][sOrganisation_VehicleMenuLoc][0]);
    cache_get_value_float(0, "VehMenuY", gOrganisations[orgID][sOrganisation_VehicleMenuLoc][1]);
    cache_get_value_float(0, "VehMenuZ", gOrganisations[orgID][sOrganisation_VehicleMenuLoc][2]);
    cache_get_value_float(0, "VehSpawnX", gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][0]);
    cache_get_value_float(0, "VehSpawnY", gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][1]);
    cache_get_value_float(0, "VehSpawnZ", gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][2]);
    cache_get_value_float(0, "VehSpawnR", gOrganisations[orgID][sOrganisation_VehicleSpawnLoc][3]);
    cache_get_value_float(0, "TimeClockX", gOrganisations[orgID][sOrganisation_TimeClockLoc][0]);
    cache_get_value_float(0, "TimeClockY", gOrganisations[orgID][sOrganisation_TimeClockLoc][1]);
    cache_get_value_float(0, "TimeClockZ", gOrganisations[orgID][sOrganisation_TimeClockLoc][2]);
    cache_get_value_float(0, "UniformX", gOrganisations[orgID][sOrganisation_UniformLoc][0]);
    cache_get_value_float(0, "UniformY", gOrganisations[orgID][sOrganisation_UniformLoc][1]);
    cache_get_value_float(0, "UniformZ", gOrganisations[orgID][sOrganisation_UniformLoc][2]);

    if (gOrganisations[orgID][sOrganisation_OwnerDBID] != kCharacter_InvalidDBID)
        cache_get_value(0, "OwnerName", gOrganisations[orgID][sOrganisation_OwnerName]);
    else
        strcopy(gOrganisations[orgID][sOrganisation_OwnerName], "Ninguem");

    static vehicleModelsStr[128];
    cache_get_value(0, "VehModels", vehicleModelsStr);

    gOrganisations[orgID][sOrganisation_VehicleModelsCount] = DeserializeArrayFromString(
        gOrganisations[orgID][sOrganisation_VehicleModels],
        vehicleModelsStr,
        kOrganisation_MaxVehicles
    );

    assert gOrganisations[orgID][sOrganisation_VehicleModelsCount] >= 0;

    for (new i; i < kOrganisation_MaxMembers; ++i)
        gOrganisations[orgID][sOrganisation_OnlineMembers][i] = INVALID_PLAYER_ID;

    gOrganisations[orgID][sOrganisation_IsActive] = true;
    gOrganisations[orgID][sOrganisation_OnlineMembersCount] = 0;
    gOrganisations[orgID][sOrganisation_MembersCount] = 0;

    Organisation_CreateEntities(orgID);

    if (orgID + 1 < kOrganisation_MaxCount)
        LoadOrganisation(orgID + 1);
}

PUBLIC:Organisation_OnLevelsLoaded(orgID) {
    new rows;
    cache_get_row_count(rows);

    if (rows == 0)
        return;

    for (new i; i < kOrganisation_MaxLevels; ++i) {
        cache_get_value_index(i, 0, gOrganisationsLevels[orgID][i][sOrganisationLevel_Name]);
        cache_get_value_index_int(i, 1, gOrganisationsLevels[orgID][i][sOrganisationLevel_Flags]);
    }
}

PUBLIC:Organisation_OnEquipmentLoaded(orgID) {
    new rows;
    cache_get_row_count(rows);

    if (rows == 0)
        return;

    new count;

    for (new i; i < kOrganisation_MaxEquipments; ++i)
        cache_get_value_index_int(0, 1 + i, gOrganisationsEquipment[orgID][i][0]);

    for (new i; i < kOrganisation_MaxEquipments; ++i) {
        cache_get_value_index_int(0, 1 + kOrganisation_MaxEquipments + i, gOrganisationsEquipment[orgID][i][1]);

        if (gOrganisationsEquipment[orgID][i][1] != 0)
            ++count;
    }

    gOrganisationsEquipmentCount[orgID] = count;
}
