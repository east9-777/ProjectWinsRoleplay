/*---------------------------------------------------------------------------------------------
 *  File: General/GaragePoint.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static OnPlayerInteractOnFoot(playerid, garageid) {
    Garage_OpenMenu(playerid, garageid);
}

static OnPlayerInteractWithVehicle(playerid, vehicleid) {
    Vehicle_Destroy(vehicleid);
    Notification_Show(playerid, eNotificationKind_Success, "VEICULO GUARDADO");

    gPlayers[playerid][sPlayer_VehiclesSpawnedCount] -= 1;
}

static OnPlayerApproachIntbl(playerid, vehicleid, garageid) {
    if (vehicleid != INVALID_VEHICLE_ID) {
        if (gVehicles[vehicleid][sVehicle_OwnerID] == playerid && gVehicles[vehicleid][sVehicle_DBID] != kVehicle_InvalidDBID)
            Interactable_AddToMenu(playerid, true, "Guardar veiculo", __addressof(OnPlayerInteractWithVehicle), vehicleid);
    }
    else if (gPlayers[playerid][sPlayer_VehicleCount] != 0) {
        Interactable_AddToMenu(playerid, true, "Garagem", __addressof(OnPlayerInteractOnFoot), garageid);
    }
    else {
        Notification_Show(playerid, eNotificationKind_Info, "VOCE NAO TEM VEICULOS");
    }
}

hook OnDatabaseLoaded() {
    mysql_query_file(gDBHandle, "SQL/Garage.sql", false);
    LoadPointsFromDB();

    return 1;
}

static InitPoint(garageid, Float:x, Float:y, Float:z, Float:spawnX, Float:spawnY, Float:spawnZ, Float:spawnR) {
    format(gHugeBuffer, kHugeBufferLength, COLOUR_WINS_CODE "Garagem {FFFFFF}ID: %d\nPressione {909090}[Y]{FFFFFF} para abrir a garagem", garageid);

    gGaragePoints[garageid][sGaragePoint_IsActive] = true;
    gGaragePoints[garageid][sGaragePoint_TextLabel] = CreateDynamic3DTextLabel(gHugeBuffer, COLOUR_WHITE, x, y, z, 20.0, .worldid = 0);
    gGaragePoints[garageid][sGaragePoint_Object] = CreateDynamicObject(1316, x, y, z - 1.0, 0.0, 0.0, 0.0, .worldid = 0);
    gGaragePoints[garageid][sGaragePoint_SpawnX] = spawnX;
    gGaragePoints[garageid][sGaragePoint_SpawnY] = spawnY;
    gGaragePoints[garageid][sGaragePoint_SpawnZ] = spawnZ;
    gGaragePoints[garageid][sGaragePoint_SpawnR] = spawnR;

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gGaragePoints[garageid][sGaragePoint_TextLabel], garageid);
}

static stock SavePointIntoDB(garageid) {
    new Float:x, Float:y, Float:z;
    Streamer_GetItemPos(STREAMER_TYPE_3D_TEXT_LABEL, gGaragePoints[garageid][sGaragePoint_TextLabel], x, y, z);

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "INSERT INTO Garages (ID, X, Y, Z, SpwnX, SpwnY, SpwnZ, SpwnR) VALUES (%d, %f, %f, %f, %f, %f, %f, %f)",
        garageid,
        x, y, z,
        gGaragePoints[garageid][sGaragePoint_SpawnX],
        gGaragePoints[garageid][sGaragePoint_SpawnY],
        gGaragePoints[garageid][sGaragePoint_SpawnZ],
        gGaragePoints[garageid][sGaragePoint_SpawnR]
    );

    mysql_tquery(gDBHandle, gQuery);
}

static stock DeletePoint(garageid) {
    DestroyDynamic3DTextLabel(gGaragePoints[garageid][sGaragePoint_TextLabel]);
    DestroyDynamicObject(gGaragePoints[garageid][sGaragePoint_Object]);

    gGaragePoints[garageid][sGaragePoint_IsActive] = false;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "DELETE FROM Garages WHERE ID=%d", garageid);
    mysql_tquery(gDBHandle, gQuery);
}

static LoadPointsFromDB() {
    new Cache:cache = mysql_query(gDBHandle, "SELECT * FROM Garages", true);

    new count;
    cache_get_row_count(count);

    new id;
    new Float:x, Float:y, Float:z;
    new Float:spawnX, Float:spawnY, Float:spawnZ, Float:spawnR;

    for (new i; i < count; ++i) {
        cache_get_value_index_int(i, 0, id);
        cache_get_value_index_float(i, 1, x);
        cache_get_value_index_float(i, 2, y);
        cache_get_value_index_float(i, 3, z);
        cache_get_value_index_float(i, 4, spawnX);
        cache_get_value_index_float(i, 5, spawnY);
        cache_get_value_index_float(i, 6, spawnZ);
        cache_get_value_index_float(i, 7, spawnR);

        InitPoint(id, x, y, z, spawnX, spawnY, spawnZ, spawnR);
    }

    cache_delete(cache);

    for (new i = count; i < kGarage_MaxPoints; ++i)
        gGaragePoints[i][sGaragePoint_IsActive] = false;
}

// TODO:
// CMD:criargaragem(playerid) {
//     // ----------------------------------------------------------------
//     // dt_push_pos    -    Position.
//     // dt_push_pos    -    Vehicle spawn position.
//     // dt_push_zrot   -    Vehicle spawn facing angle.
//     // ----------------------------------------------------------------

//     if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
//         return 1;

//     if (!IsPlayerUsingDevTools(playerid) || Stack_GetLength(g_devToolsStack) < 7)
//         return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Uso invalido");

//     new Float:srz = Stack_PopFloat(g_devToolsStack);
//     new Float:sz = Stack_PopFloat(g_devToolsStack);
//     new Float:sy = Stack_PopFloat(g_devToolsStack);
//     new Float:sx = Stack_PopFloat(g_devToolsStack);
//     new Float:z = Stack_PopFloat(g_devToolsStack);
//     new Float:y = Stack_PopFloat(g_devToolsStack);
//     new Float:x = Stack_PopFloat(g_devToolsStack);

//     new garageid = -1;

//     for (new i; i < kGarage_MaxPoints; ++i) {
//         if (gGaragePoints[i][sGaragePoint_IsActive])
//             continue;

//         garageid = i;
//         break;
//     }

//     if (garageid == -1)
//         return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} O servidor atingiu seu limite de garagens.");

//     InitPoint(garageid, x, y, z, sx, sy, sz, srz);
//     SavePointIntoDB(garageid);

//     return 1;
// }

// CMD:delgaragem(playerid, params[]) {
//     // ----------------------------------------------------------------
//     // dt_push_int    -    Garage ID.
//     // ----------------------------------------------------------------

//     if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
//         return 1;

//     if (!IsPlayerUsingDevTools(playerid) || Stack_GetLength(g_devToolsStack) < 1)
//         return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Uso invalido");

//     new garageid = Stack_PopInt(g_devToolsStack);

//     if (garageid < 0 || garageid >= kGarage_MaxPoints || !gGaragePoints[garageid][sGaragePoint_IsActive])
//         return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} ID Invalido");

//     DeletePoint(garageid);

//     return 1;
// }
