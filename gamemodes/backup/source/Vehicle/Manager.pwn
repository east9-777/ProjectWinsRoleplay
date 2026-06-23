/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

Vehicle_DefaultData(vehicleid, model) {
    gVehicles[vehicleid][sVehicle_DBID] = kVehicle_InvalidDBID;
    gVehicles[vehicleid][sVehicle_Flags] = 0;
    gVehicles[vehicleid][sVehicle_OwnerKind] = eVehicleOwnerKind_None;
    gVehicles[vehicleid][sVehicle_OwnerDBID] = kPlayer_InvalidDBID;
    gVehicles[vehicleid][sVehicle_OwnerID] = INVALID_PLAYER_ID;
    gVehicles[vehicleid][sVehicle_Model] = GetVehicleModel(vehicleid);
    gVehicles[vehicleid][sVehicle_DriverID] = INVALID_PLAYER_ID;
    gVehicles[vehicleid][sVehicle_Fuel] = 100;
    gVehicles[vehicleid][sVehicle_DistanceTraveled] = 0;
    gVehicles[vehicleid][sVehicle_NextKM] = 1000;
    gVehicles[vehicleid][sVehicle_LastDriverTime] = gettime();
    gVehicles[vehicleid][sVehicle_IsEngineOn] = false;
    gVehicles[vehicleid][sVehicle_IsLocked] = false;
    gVehicles[vehicleid][sVehicle_IsBonnetOpen] = false;
    gVehicles[vehicleid][sVehicle_IsTrunkOpen] = false;
    gVehicles[vehicleid][sVehicle_IsLightsOn] = false;
    gVehicles[vehicleid][sVehicle_IsHudVisible] = true;
    gVehicles[vehicleid][sVehicle_LastPosX] = 0.0;
    gVehicles[vehicleid][sVehicle_LastPosY] = 0.0;

    // Set "inifite" fuel for bikes and hide the hud.
    if (model == 481 || model == 509 || model == 510) {
        gVehicles[vehicleid][sVehicle_Fuel] = 2147473647;
        gVehicles[vehicleid][sVehicle_IsHudVisible] = false;
    }
}

stock Vehicle_CreateTemp(modelid, Float:x, Float:y, Float:z, Float:angle, colour1, colour2, ownerID, extraFlags = 0, bool:addSiren = false) {
    new vehicleid = CreateVehicle(modelid, x, y, z, angle, colour1, colour2, -1, addSiren);

    if (vehicleid == INVALID_VEHICLE_ID)
        return INVALID_VEHICLE_ID;

    Vehicle_DefaultData(vehicleid, modelid);

    SetVehicleNumberPlate(vehicleid, "WINS-TMP");
    SetVehicleParamsEx(vehicleid, false, false, false, true, false, false, false);

    gVehicles[vehicleid][sVehicle_Flags] = kVehicleFlag_IsTemp | extraFlags;
    gVehicles[vehicleid][sVehicle_OwnerKind] = eVehicleOwnerKind_Player;
    gVehicles[vehicleid][sVehicle_OwnerID] = ownerID;
    gVehicles[vehicleid][sVehicle_LastPosX] = x;
    gVehicles[vehicleid][sVehicle_LastPosY] = y;

    return vehicleid;
}

stock Vehicle_CreateOnlyInDB(callback, userData, eVehicleOwnerKind:ownerKind, ownerDBID, model, fuel, colour1, colour2) {
    mysql_tquery(gDBHandle, "SELECT ID FROM Vehicles WHERE IsActive=0 LIMIT 1", "_Vehicle_CreateOnlyInDB@1", "iiiiiiii", callback, userData, ownerKind, ownerDBID, model, fuel, colour1, colour2);
}

PUBLIC:_Vehicle_CreateOnlyInDB@1(callback, userData, eVehicleOwnerKind:ownerKind, ownerDBID, model, fuel, colour1, colour2) {
    static dbidValue[12];

    if (cache_num_rows() != 0) {
        new dbid;
        cache_get_value_index_int(0, 0, dbid);

        format(dbidValue, sizeof dbidValue, "%d", dbid);

        mysql_format(gDBHandle, gQuery, sizeof gQuery, "DELETE FROM Vehicles WHERE ID=%d", dbid);
        mysql_tquery(gDBHandle, gQuery);
    }
    else {
        strcopy(dbidValue, "DEFAULT");
    }

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "INSERT INTO Vehicles (ID, OwnerKind, Owner, Model, Fuel, Col1, Col2) " \
        "VALUES (%s, %d, %d, %d, %d, %d, %d)",

        dbidValue, _:ownerKind, ownerDBID,
        model, fuel, colour1, colour2
    );

    mysql_tquery(gDBHandle, gQuery, "_Vehicle_CreateOnlyInDB_2", "ii", callback, userData);
}

PUBLIC:_Vehicle_CreateOnlyInDB_2(callback, userData) {
    new dbid = cache_insert_id();

    __emit(
        PUSH.S userData,
        PUSH.S dbid,
        PUSH.C 8,
        DYN_CALL_S(callback)
    );
}

stock Vehicle_LoadFromDB(callback, userData, vehicleDBID, Float:x, Float:y, Float:z, Float:angle) {
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT * FROM Vehicles WHERE ID=%d", vehicleDBID);
    mysql_tquery(gDBHandle, gQuery, "_Vehicle_LoadFromDB_1", "iiffff", callback, userData, x, y, z, angle);
}

PUBLIC:_Vehicle_LoadFromDB_1(callback, userData, Float:x, Float:y, Float:z, Float:angle) {
    if (cache_num_rows() < 1)
        goto LOAD_ERROR;

    new model;
    new colour1, colour2;

    cache_get_value_int(0, "Model", model);
    cache_get_value_int(0, "Col1", colour1);
    cache_get_value_int(0, "Col2", colour2);

    new vehicleid = CreateVehicle(model, x, y, z, angle, colour1, colour2, -1, false);

    if (vehicleid == INVALID_VEHICLE_ID)
        goto LOAD_ERROR;

    Vehicle_DefaultData(vehicleid, model);

    gVehicles[vehicleid][sVehicle_LastPosX] = x;
    gVehicles[vehicleid][sVehicle_LastPosY] = y;

    cache_get_value_int(0, "ID", gVehicles[vehicleid][sVehicle_DBID]);
    cache_get_value_int(0, "OwnerKind", _:gVehicles[vehicleid][sVehicle_OwnerKind]);
    cache_get_value_int(0, "Owner", gVehicles[vehicleid][sVehicle_OwnerDBID]);
    cache_get_value_int(0, "Fuel", gVehicles[vehicleid][sVehicle_Fuel]);
    cache_get_value_int(0, "DistTraveled", gVehicles[vehicleid][sVehicle_DistanceTraveled]);
    cache_get_value_int(0, "IsLocked", gVehicles[vehicleid][sVehicle_IsLocked]);

    new Float:health;
    cache_get_value_float(0, "Health", health);

    new panels, doors, lights, tyres;
    cache_get_value_int(0, "Panels", panels);
    cache_get_value_int(0, "Doors", doors);
    cache_get_value_int(0, "Lights", lights);
    cache_get_value_int(0, "Tyres", tyres);

    SetVehicleHealth(vehicleid, health);
    UpdateVehicleDamageStatus(vehicleid, panels, doors, lights, tyres);

    format(gHugeBuffer, kHugeBufferLength, "WINS-%04d", gVehicles[vehicleid][sVehicle_DBID]);
    SetVehicleNumberPlate(vehicleid, gHugeBuffer);

    if (gVehicles[vehicleid][sVehicle_IsLocked])
        SetVehicleParamsEx(vehicleid, false, false, false, true, false, false, false);

    __emit(
        PUSH.S vehicleid,
        PUSH.S userData,
        PUSH.C 8,
        DYN_CALL_S(callback)
    );

    return;

LOAD_ERROR:
    __emit(
        PUSH.C INVALID_VEHICLE_ID,
        PUSH.S userData,
        PUSH.C 8,
        DYN_CALL_S(callback)
    );
}

Vehicle_SaveData(vehicleid) {
    new panels, doors, lights, tyres;
    GetVehicleDamageStatus(vehicleid, panels, doors, lights, tyres);

    new Float:health;
    GetVehicleHealth(vehicleid, health);

    new colour1, colour2;
    GetVehicleColours(vehicleid, colour1, colour2);

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "UPDATE Vehicles SET Fuel=%d, DistTraveled=%d, IsLocked=%d, Health=%f, Panels=%d, Doors=%d, Lights=%d, Tyres=%d, Col1=%d, Col2=%d WHERE ID=%d",
        gVehicles[vehicleid][sVehicle_Fuel],
        gVehicles[vehicleid][sVehicle_DistanceTraveled],
        gVehicles[vehicleid][sVehicle_IsLocked],
        health,
        panels, doors, lights, tyres,
        colour1, colour2,
        gVehicles[vehicleid][sVehicle_DBID]
    );

    mysql_tquery(gDBHandle, gQuery);
}

Vehicle_Destroy(vehicleid) {
    if (gVehicles[vehicleid][sVehicle_DBID] != kVehicle_InvalidDBID)
        Vehicle_SaveData(vehicleid);

    DestroyVehicle(vehicleid);
}

hook SaveAll() {
    foreach (new vehicleid : Vehicle) {
        if (gVehicles[vehicleid][sVehicle_DBID] != kVehicle_InvalidDBID)
            Vehicle_SaveData(vehicleid);
    }

    return 1;
}
