/*---------------------------------------------------------------------------------------------
 *  File: House/Main.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

hook OnDatabaseLoaded() {
    Pool_Init(gHousesPool);

    // Load the houses from the DB.

    mysql_query_file(gDBHandle, "SQL/House.sql", false);

    for (new i; i < kHouse_Max; i += 16 + 1)
        LoadFragmentFromDB(i, i + 16);

    return 1;
}

static CreateEntities(houseID, const ownerName[]) {
    new interiorID = gHouses[houseID][sHouseData_InteriorID];
    new Float:x = gHouses[houseID][sHouseData_PosX];
    new Float:y = gHouses[houseID][sHouseData_PosY];
    new Float:z = gHouses[houseID][sHouseData_PosZ];

    gHouses[houseID][sHouseData_Pickup] = CreateDynamicPickup(
        gHouses[houseID][sHouseData_CharacterDBID] ? 19522 : 1273, 1, x, y, z, 0);

    gHouses[houseID][sHouseData_LeaveArea] = CreateDynamicCircle(
        kHouse_Interiors[interiorID][sHouseInterior_PosX],
        kHouse_Interiors[interiorID][sHouseInterior_PosY],
        0.0,
        World_GetIDForHouse(houseID),
        kHouse_Interiors[interiorID][sHouseInterior_ID]
    );

    format(
        gHugeBuffer, kHugeBufferLength,
        "ID: %d\nDono Atual: %s\nPreço: R$ %s\n%s",
        houseID,
        ownerName,
        FormatNumberWithDots(gHouses[houseID][sHouseData_Price]),
        gHouses[houseID][sHouseData_CharacterDBID] ? "" : "{09FF00}Vende-se"
    );

    gHouses[houseID][sHouseData_TextLabel] = CreateDynamic3DTextLabel(
        gHugeBuffer, -1, x, y, z, 5.0, .worldid = 0);

    Interactable_Register(__addressof(House_OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, gHouses[houseID][sHouseData_TextLabel], houseID);
    Interactable_Register(__addressof(House_OnPlayerApproachIntbl), STREAMER_TYPE_AREA, gHouses[houseID][sHouseData_LeaveArea], houseID);
}

static DestroyEntities(houseID) {
    DestroyDynamicPickup(gHouses[houseID][sHouseData_Pickup]);
    DestroyDynamicArea(gHouses[houseID][sHouseData_LeaveArea]);
    DestroyDynamic3DTextLabel(gHouses[houseID][sHouseData_TextLabel]);
}

static LoadFragmentFromDB(startID, endID) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "SELECT H.*, C.Name OwnerName FROM Houses H LEFT JOIN Characters C ON H.CharOwner = C.ID WHERE H.ID BETWEEN %d and %d;",
        startID, endID
    );

    new Cache:cache = mysql_query(gDBHandle, gQuery, true);

    new rowsCount;
    cache_get_row_count(rowsCount);

    for (new i; i < rowsCount; ++i) {
        new houseID;
        cache_get_value_index_int(i, 0, houseID);

        Pool_Alloc(gHousesPool, houseID);

        gHouses[houseID][sHouseData_Exists] = true;

        cache_get_value_int(i, "CharOwner", gHouses[houseID][sHouseData_CharacterDBID]);
        cache_get_value_int(i, "IsLocked", _:gHouses[houseID][sHouseData_IsLocked]);
        cache_get_value_int(i, "Interior", _:gHouses[houseID][sHouseData_InteriorID]);
        cache_get_value_int(i, "Price", _:gHouses[houseID][sHouseData_Price]);
        cache_get_value_float(i, "PosX", gHouses[houseID][sHouseData_PosX]);
        cache_get_value_float(i, "PosY", gHouses[houseID][sHouseData_PosY]);
        cache_get_value_float(i, "PosZ", gHouses[houseID][sHouseData_PosZ]);

        if (gHouses[houseID][sHouseData_CharacterDBID] != kCharacter_InvalidDBID)
            cache_get_value(i, "OwnerName", gHugeBuffer);
        else
            strcopy(gHugeBuffer, "Ninguem");

        CreateEntities(houseID, gHugeBuffer);

        if (houseID > gHousesLargerID)
            gHousesLargerID = houseID;
    }

    cache_delete(cache);
}

House_Create(interiorID, price, Float:x, Float:y, Float:z) {
    new houseID = Pool_Alloc(gHousesPool);

    if (houseID == POOL_INVALID_VAL)
        return kHouse_InvalidID;

    // Initialise the fields.
    gHouses[houseID][sHouseData_Exists] = true;
    gHouses[houseID][sHouseData_CharacterDBID] = kCharacter_InvalidDBID;
    gHouses[houseID][sHouseData_IsLocked] = true;
    gHouses[houseID][sHouseData_InteriorID] = interiorID;
    gHouses[houseID][sHouseData_Price] = price;
    gHouses[houseID][sHouseData_PosX] = x;
    gHouses[houseID][sHouseData_PosY] = y;
    gHouses[houseID][sHouseData_PosZ] = z;

    // Create the pickups, text labels, etc.
    CreateEntities(houseID, "Ninguem");

    // Save it into the DB.
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "INSERT INTO `Houses` (ID, Interior, Price, PosX, PosY, PosZ) " \
        "VALUES (%d, %d, %d, %f, %f, %f);",

        houseID, interiorID, price, x, y, z
    );

    mysql_tquery(gDBHandle, gQuery);

    if (houseID > gHousesLargerID)
        gHousesLargerID = houseID;

    return houseID;
}

House_Destroy(houseID) {
    DestroyEntities(houseID);
    Pool_Dealloc(gHousesPool, houseID);

    // Delete it from the DB.
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "DELETE FROM `Houses` WHERE ID=%d;",
        houseID
    );

    mysql_tquery(gDBHandle, gQuery);
}

House_SetOwner(houseID, playerid) {
    gHouses[houseID][sHouseData_CharacterDBID] = gPlayers[playerid][sPlayer_CharDBID];

    // Update the entities.
    DestroyEntities(houseID);
    CreateEntities(houseID, gPlayers[playerid][sPlayer_CharName]);

    // Update the data in the DB.
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,

        "UPDATE `Houses` SET "    \
            "`CharOwner`=%d "     \
        "WHERE `ID`=%d;`",

        gHouses[houseID][sHouseData_CharacterDBID],
        houseID
    );

    mysql_tquery(gDBHandle, gQuery);
}

// House_SaveAll(houseID) {
//     mysql_format(
//         gDBHandle,
//         gQuery, sizeof gQuery,

//         "UPDATE `Houses` SET "    \
//             "`CharOwner`=%d,"     \
//             "`IsLocked`=%d,"      \
//             "`Interior`=%d,"      \
//             "`Price`=%d,"         \
//             "`PosX`=%f,"          \
//             "`PosY`=%f,"          \
//             "`PosZ`=%f "          \
//         "WHERE `ID`=%d;`",

//         gHouses[houseID][sHouseData_CharacterDBID],
//         _:gHouses[houseID][sHouseData_IsLocked],
//         gHouses[houseID][sHouseData_InteriorID],
//         gHouses[houseID][sHouseData_PosX],
//         gHouses[houseID][sHouseData_PosY],
//         gHouses[houseID][sHouseData_PosZ],
//         houseID
//     );

//     mysql_tquery(gDBHandle, gQuery);
// }

PutPlayerInHouse(playerid, houseID) {
    new interiorID = gHouses[houseID][sHouseData_InteriorID];

    SetPlayerVirtualWorld(playerid, World_GetIDForHouse(houseID));

    SetPlayerInterior(
        playerid,
        kHouse_Interiors[interiorID][sHouseInterior_ID]
    );

    SetPlayerPos(
        playerid,
        kHouse_Interiors[interiorID][sHouseInterior_PosX],
        kHouse_Interiors[interiorID][sHouseInterior_PosY],
        kHouse_Interiors[interiorID][sHouseInterior_PosZ]
    );

    return 1;
}

RemovePlayerFromHouse(playerid) {
    new houseID = World_GetHouseIDFromWorldID(GetPlayerVirtualWorld(playerid));

    if (houseID == kHouse_InvalidID)
        return 0;

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    SetPlayerPos(
        playerid,
        gHouses[houseID][sHouseData_PosX],
        gHouses[houseID][sHouseData_PosY],
        gHouses[houseID][sHouseData_PosZ]
    );

    return 1;
}

stock GetRandomHouse() {
    if (gHousesLargerID < 0)
        return kHouse_InvalidID;

    new houseID = random(gHousesLargerID + 1);

    while(!gHouses[houseID][sHouseData_Exists])
        houseID = random(gHousesLargerID + 1);

    return houseID;
}
