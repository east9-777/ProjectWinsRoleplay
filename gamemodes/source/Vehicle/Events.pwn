/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

hook OnDatabaseLoaded() {
    mysql_query_file(gDBHandle, "SQL/Vehicle.sql", false);

    MemSet(gPVehicleID, INVALID_VEHICLE_ID);

    SetPreciseTimer("Vehicles_Update", 900000, true);
    SetPreciseTimer("Vehicles_UpdateStats", 500, true);

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    new oldstate = GetPlayerState(playerid);

    if (oldstate == PLAYER_STATE_DRIVER)
        OnOldPlayerStateEqDriver(playerid);
    else if (oldstate == PLAYER_STATE_PASSENGER)
        OnOldPlayerStateEqPassenger(playerid);

    gPVehicleID[playerid] = INVALID_VEHICLE_ID;

    foreach (new i : Vehicle) {
        if (gVehicles[i][sVehicle_OwnerKind] != eVehicleOwnerKind_Player)
            continue;

        if (playerid == gVehicles[i][sVehicle_OwnerID])
            Vehicle_Destroy(i);
    }

    return 1;
}

hook OnPlayerStateChange(playerid, PLAYER_STATE:newstate, PLAYER_STATE:oldstate) {
    if (newstate == PLAYER_STATE_DRIVER)
        OnNewPlayerStateEqDriver(playerid);
    else if (oldstate == PLAYER_STATE_DRIVER)
        OnOldPlayerStateEqDriver(playerid);
    else if (newstate == PLAYER_STATE_PASSENGER)
        OnNewPlayerStateEqPassenger(playerid);
    else if (oldstate == PLAYER_STATE_PASSENGER)
        OnOldPlayerStateEqPassenger(playerid);

    return 1;
}

hook OnPlayerKeyStateChange(playerid, KEY:newkeys, KEY:oldkeys) {
    if (gPVehicleID[playerid] == INVALID_VEHICLE_ID)
        return 1;

    if (!PRESSED(KEY_YES))
        return 1;

    new vehicleid = gPVehicleID[playerid];

    if (gVehicles[vehicleid][sVehicle_Fuel] == 0) {
        Notification_Show(playerid, eNotificationKind_Info, "VEICULO SEM GASOLINA");
    }
    else if (gVehicles[vehicleid][sVehicle_IsEngineOn]) {
        gVehicles[vehicleid][sVehicle_IsEngineOn] = false;
        SetVehicleEngineState(vehicleid, false);
        Notification_Show(playerid, eNotificationKind_Success, "VEICULO DESLIGADO");
    }
    else {
        gVehicles[vehicleid][sVehicle_IsEngineOn] = true;
        SetVehicleEngineState(vehicleid, true);
        Notification_Show(playerid, eNotificationKind_Success, "VEICULO LIGADO");
    }

    return 1;
}

hook OnVehicleDeath(vehicleid, killerid) {
    // TODO:
    // Vehicle_Destroy(vehicleid);

    return 1;
}

hook OnPlayerEnterVehicleW(playerid, vehicleid, bool:isDriver) {
    if (!isDriver)
        return 1;

    SetVehicleEngineState(vehicleid, gVehicles[vehicleid][sVehicle_IsEngineOn]);

    if (!gVehicles[vehicleid][sVehicle_IsEngineOn])
        Notification_Show(playerid, eNotificationKind_Info, "PRESSIONE Y PARA LIGAR O VEICULO.");

    return 1;
}

PUBLIC:Vehicles_Update() {
    new now = gettime();

    foreach (new vehicleid : Vehicle) {
        if (gVehicles[vehicleid][sVehicle_DriverID] != INVALID_PLAYER_ID)
            continue;

        if ((gVehicles[vehicleid][sVehicle_Flags] & kVehicleFlag_IsTemp) == 0)
            continue;

        if (now >= gVehicles[vehicleid][sVehicle_LastDriverTime] + 1800)
            Vehicle_Destroy(vehicleid);
    }
}

PUBLIC:Vehicles_UpdateStats() {
    foreach (new vehicleid : Vehicle) {
        Vehicle_UpdateStats(vehicleid);
    }
}

PUBLIC:Vehicle_UpdateStats(vehicleid) {
    new Float:x, Float:y, Float:z;
    GetVehiclePos(vehicleid, x, y, z);

    new distanceFromTheLastPoint = floatround(
        GetVehicleDistanceFromPoint(
            vehicleid,
            gVehicles[vehicleid][sVehicle_LastPosX],
            gVehicles[vehicleid][sVehicle_LastPosY],
            0.0
        ),
        floatround_floor
    );

    gVehicles[vehicleid][sVehicle_LastPosX] = x;
    gVehicles[vehicleid][sVehicle_LastPosY] = y;
    gVehicles[vehicleid][sVehicle_DistanceTraveled] += distanceFromTheLastPoint;

    if (gVehicles[vehicleid][sVehicle_DistanceTraveled] >= gVehicles[vehicleid][sVehicle_NextKM]) {
        gVehicles[vehicleid][sVehicle_NextKM] = gVehicles[vehicleid][sVehicle_DistanceTraveled] + 1000;
        gVehicles[vehicleid][sVehicle_Fuel] -= 1;

        if (gVehicles[vehicleid][sVehicle_Fuel] < 1) {
            gVehicles[vehicleid][sVehicle_Fuel] = 0;
            SetVehicleEngineState(vehicleid, false);
        }

        new driverID = gVehicles[vehicleid][sVehicle_DriverID];

        if (driverID != INVALID_PLAYER_ID)
            VehicleHud_UpdateFuel(driverID, vehicleid);
    }
}

static OnNewPlayerStateEqDriver(playerid) {
    static sCallback = 0;

    if (sCallback == 0)
        sCallback = GetPublicAddressFromName("OnPlayerEnterVehicleW");

    new vehicleid = GetPlayerVehicleID(playerid);
    gPVehicleID[playerid] = vehicleid;

    if (playerid != gVehicles[vehicleid][sVehicle_OwnerID] && gVehicles[vehicleid][sVehicle_IsLocked]) {
        RemovePlayerFromVehicle(playerid, true);
        Notification_Show(playerid, eNotificationKind_Error, "VEICULO TRANCADO.");

        return;
    }

    gVehicles[vehicleid][sVehicle_DriverID] = playerid;

    __emit(
        PUSH.C 1, // true
        PUSH.S vehicleid,
        PUSH.S playerid,
        PUSH.C 12,
        DYN_CALL(sCallback)
    );
}

static OnOldPlayerStateEqDriver(playerid) {
    static sCallback = 0;

    if (sCallback == 0)
        sCallback = GetPublicAddressFromName("OnPlayerExitVehicleW");

    new vehicleid = gPVehicleID[playerid];

    __emit(
        PUSH.C 1, // true
        PUSH.S vehicleid,
        PUSH.S playerid,
        PUSH.C 12,
        DYN_CALL(sCallback)
    );

    if ((gVehicles[vehicleid][sVehicle_Flags] & kVehicleFlag_DestroyOnExit) == 0) {
        gVehicles[vehicleid][sVehicle_DriverID] = INVALID_PLAYER_ID;
        gVehicles[vehicleid][sVehicle_LastDriverTime] = gettime();
    }
    else {
        Vehicle_Destroy(vehicleid);
    }

    gPVehicleID[playerid] = INVALID_VEHICLE_ID;
}

static OnNewPlayerStateEqPassenger(playerid) {
    static sCallback = 0;

    if (sCallback == 0)
        sCallback = GetPublicAddressFromName("OnPlayerEnterVehicleW");

    new vehicleid = GetPlayerVehicleID(playerid);
    gPVehicleID[playerid] = vehicleid;

    __emit(
        PUSH.C 0, // false
        PUSH.S vehicleid,
        PUSH.S playerid,
        PUSH.C 12,
        DYN_CALL(sCallback)
    );
}

static OnOldPlayerStateEqPassenger(playerid) {
    static sCallback = 0;

    if (sCallback == 0)
        sCallback = GetPublicAddressFromName("OnPlayerExitVehicleW");

    new vehicleid = gPVehicleID[playerid];

    __emit(
        PUSH.C 0, // false
        PUSH.S vehicleid,
        PUSH.S playerid,
        PUSH.C 12,
        DYN_CALL(sCallback)
    );

    gPVehicleID[playerid] = INVALID_VEHICLE_ID;
}
