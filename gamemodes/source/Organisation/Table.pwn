/*---------------------------------------------------------------------------------------------
 *  File: Organisation/Table.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gCraftEditObj[MAX_PLAYERS] = { INVALID_STREAMER_ID, ... };
static gCraftEditOrgID[MAX_PLAYERS] = { kOrganisation_InvalidID, ... };

hook OnPlayerCharUnloaded(playerid) {
    if (gCraftEditObj[playerid] != INVALID_STREAMER_ID) {
        DestroyDynamicObject(gCraftEditObj[playerid]);

        gCraftEditObj[playerid] = INVALID_STREAMER_ID;
        gCraftEditOrgID[playerid] = kOrganisation_InvalidID;
    }

    return 1;
}

static OnPlayerRequestToUseTheTable(playerid, orgID) {
    if (gPlayers[playerid][sPlayer_OrgID] != orgID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PERTENCE A ESTA ORGANIZACAO/CORPORACAO");

    Craft_Open(playerid);

    return 1;
}

static OnPlayerRequestToEditTheTable(playerid, orgID) {
    gCraftEditOrgID[playerid] = orgID;

    gCraftEditObj[playerid] = CreateDynamicObject(
        19976,
        gOrganisations[orgID][sOrganisation_TableLocation][0],
        gOrganisations[orgID][sOrganisation_TableLocation][1],
        gOrganisations[orgID][sOrganisation_TableLocation][2],
        0.0,
        0.0,
        gOrganisations[orgID][sOrganisation_TableLocation][3]
    );

    EditDynamicObject(playerid, gCraftEditObj[playerid]);
}

static OnPlayerApproachTable(playerid, vehicleid, orgID) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    Interactable_AddToMenu(playerid, true, "Usar mesa", __addressof(OnPlayerRequestToUseTheTable), orgID);

    if (gPlayers[playerid][sPlayer_AdminLevel] == kAdminLevel_CEO && gPlayers[playerid][sPlayer_IsInAdminMode])
        Interactable_AddToMenu(playerid, true, "Editar mesa", __addressof(OnPlayerRequestToEditTheTable), orgID);
}

hook OnPlayerEditDynamicObject(playerid, objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz) {
    if (gCraftEditObj[playerid] == INVALID_STREAMER_ID || response == EDIT_RESPONSE_UPDATE)
        return 1;

    if (response == EDIT_RESPONSE_FINAL) {
        new orgID = gCraftEditOrgID[playerid];

        Organisation_DestroyTable(orgID);

        gOrganisations[orgID][sOrganisation_TableLocation][0] = x;
        gOrganisations[orgID][sOrganisation_TableLocation][1] = y;
        gOrganisations[orgID][sOrganisation_TableLocation][2] = z;
        gOrganisations[orgID][sOrganisation_TableLocation][3] = rz;

        Organisation_CreateTable(orgID);

        mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Orgs SET TableX=%f, TableY=%f, TableZ=%f, TableR=%f WHERE ID=%d", x, y, z, rz, orgID);
        mysql_tquery(gDBHandle, gQuery);
    }

    DestroyDynamicObject(gCraftEditObj[playerid]);

    gCraftEditObj[playerid] = INVALID_STREAMER_ID;
    gCraftEditOrgID[playerid] = kOrganisation_InvalidID;

    return 1;
}

Organisation_CreateTable(orgID) {
    gOrganisations[orgID][sOrganisation_TableLabel] = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} para abrir o menu",
        COLOUR_WHITE,
        gOrganisations[orgID][sOrganisation_TableLocation][0],
        gOrganisations[orgID][sOrganisation_TableLocation][1],
        gOrganisations[orgID][sOrganisation_TableLocation][2],
        10.0,
        .worldid = 0
    );

    Interactable_Register(__addressof(OnPlayerApproachTable), STREAMER_TYPE_3D_TEXT_LABEL, gOrganisations[orgID][sOrganisation_TableLabel], orgID);

    gOrganisations[orgID][sOrganisation_TableObjs][0] = CreateDynamicObject(19444, 1371.486328, 1561.052368, 10.772480, 0.000007, 0.000000, 89.999977, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][0], 0, 3881, "apsecurity_sfxrf", "ws_altz_wall10", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][1] = CreateDynamicObject(19444, 1370.306640, 1561.053344, 10.772480, 0.000007, 0.000000, 89.999977, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][1], 0, 3881, "apsecurity_sfxrf", "ws_altz_wall10", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][2] = CreateDynamicObject(2256, 1371.204467, 1561.156372, 11.582501, 0.000000, 0.000000, 180.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][2], 0, 18062, "ab_sfammuitems01", "ammu_gunboard2", 0x00000000);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][2], 1, 18062, "ab_sfammuitems01", "ammu_gunboard2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][3] = CreateDynamicObject(2256, 1370.613891, 1561.157348, 11.582501, 0.000000, 0.000000, 180.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][3], 0, 18062, "ab_sfammuitems01", "ammu_gunboard2", 0x00000000);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][3], 1, 18062, "ab_sfammuitems01", "ammu_gunboard2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][4] = CreateDynamicObject(19940, 1371.268310, 1561.373901, 10.832509, 0.000000, 0.000000, 90.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][4], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][5] = CreateDynamicObject(19940, 1370.517578, 1561.373901, 10.833510, 0.000000, 0.000000, 90.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][5], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][6] = CreateDynamicObject(19940, 1371.268310, 1561.814208, 10.832509, 0.000007, 0.000000, 89.999977, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][6], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][7] = CreateDynamicObject(19940, 1370.517578, 1561.814208, 10.833510, 0.000007, 0.000000, 89.999977, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][7], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][8] = CreateDynamicObject(1897, 1372.168945, 1561.880615, 9.702500, 0.000000, 0.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][8], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][9] = CreateDynamicObject(1897, 1369.588012, 1561.880615, 9.702500, 0.000000, 0.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][9], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][10] = CreateDynamicObject(19940, 1371.268310, 1561.373901, 10.302504, 0.000007, 0.000000, 89.999977, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][10], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][11] = CreateDynamicObject(19940, 1370.517578, 1561.373901, 10.303503, 0.000007, 0.000000, 89.999977, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][11], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][12] = CreateDynamicObject(19940, 1371.268310, 1561.714111, 10.303503, 0.000022, 0.000000, 89.999931, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][12], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][13] = CreateDynamicObject(19940, 1370.517578, 1561.714111, 10.304505, 0.000022, 0.000000, 89.999931, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][13], 0, 3629, "arprtxxref_las", "dirtywhite", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][14] = CreateDynamicObject(1897, 1371.167968, 1561.090332, 12.462497, 0.000000, 90.000007, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][14], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][15] = CreateDynamicObject(1897, 1370.617431, 1561.091308, 12.438500, 0.000000, 270.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][15], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][16] = CreateDynamicObject(1897, 1372.259033, 1561.090332, 11.392499, 0.000000, 180.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][16], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][17] = CreateDynamicObject(1897, 1372.259033, 1561.090332, 9.162501, 0.000000, 180.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][17], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][18] = CreateDynamicObject(1897, 1369.567749, 1561.090332, 11.392499, 0.000000, 180.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][18], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][19] = CreateDynamicObject(1897, 1369.567749, 1561.090332, 9.162501, 0.000000, 180.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][19], 0, 9514, "711_sfw", "ws_carpark2", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][20] = CreateDynamicObject(2196, 1369.755615, 1562.080444, 10.862496, 0.000000, 0.000000, 43.900005, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][20], 0, 10101, "2notherbuildsfe", "Bow_Abpave_Gen", 0x00000000);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][20], 1, 10101, "2notherbuildsfe", "Bow_church_grass_alt", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][21] = CreateDynamicObject(2057, 1370.787841, 1561.521972, 10.472502, 0.000000, 0.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][21], 0, 10101, "2notherbuildsfe", "Bow_church_grass_alt", 0x00000000);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][21], 1, 10101, "2notherbuildsfe", "Bow_church_grass_alt", 0x00000000);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][21], 2, 10101, "2notherbuildsfe", "Bow_church_grass_alt", 0x00000000);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][21], 3, 10101, "2notherbuildsfe", "Bow_church_grass_alt", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][22] = CreateDynamicObject(19579, 1372.060546, 1561.820312, 10.822504, 0.000000, 0.000000, -14.699995, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][22], 0, 10101, "2notherbuildsfe", "Bow_church_grass_alt", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][23] = CreateDynamicObject(19579, 1371.891357, 1561.648193, 10.822504, 0.000000, 0.000000, -14.699995, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][23], 0, 10101, "2notherbuildsfe", "Bow_church_grass_alt", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][24] = CreateDynamicObject(19893, 1370.486083, 1561.432128, 10.832508, 0.000000, 0.000000, 167.699981, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][24], 1, 16640, "a51", "a51_monitors", 0x00000000);
    gOrganisations[orgID][sOrganisation_TableObjs][25] = CreateDynamicObject(19421, 1369.802368, 1561.907104, 10.852511, 0.000000, 0.000000, 153.800064, 0, 0, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(gOrganisations[orgID][sOrganisation_TableObjs][25], 0, 14652, "ab_trukstpa", "wood01", 0x00000000);
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    gOrganisations[orgID][sOrganisation_TableObjs][26] = CreateDynamicObject(2061, 1371.938598, 1561.402099, 11.112505, 0.000000, 0.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][27] = CreateDynamicObject(2358, 1371.619384, 1561.649291, 10.422511, 0.000000, 0.000000, 180.000000, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][28] = CreateDynamicObject(1672, 1371.605712, 1561.451660, 10.932509, 0.000000, 0.000000, 86.500000, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][29] = CreateDynamicObject(19942, 1371.303710, 1561.420043, 10.872510, 270.000000, 90.000000, -104.500045, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][30] = CreateDynamicObject(19942, 1371.160522, 1561.385498, 10.872510, 270.000000, 90.000000, -104.500045, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][31] = CreateDynamicObject(1665, 1370.076171, 1561.358886, 10.862502, 0.000000, 0.000000, 0.000000, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][32] = CreateDynamicObject(2044, 1370.190551, 1561.745117, 10.872502, 0.000000, 0.000000, 163.599945, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][33] = CreateDynamicObject(2035, 1371.159423, 1561.746948, 10.872509, 0.000000, 0.000000, -168.100036, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][34] = CreateDynamicObject(2036, 1371.512329, 1561.279907, 11.432189, -2.799998, -77.100021, -97.699981, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][35] = CreateDynamicObject(1242, 1370.907836, 1561.385498, 11.012508, 0.000000, 0.000000, 7.199934, 0, 0, -1, 300.00, 300.00);
    gOrganisations[orgID][sOrganisation_TableObjs][36] = CreateDynamicObject(1578, 1369.984497, 1561.582153, 10.282509, 0.000000, 0.000000, -9.699999, 0, 0, -1, 300.00, 300.00);

    Map_TeleportObjects(
        gOrganisations[orgID][sOrganisation_TableObjs],
        37,
        gOrganisations[orgID][sOrganisation_TableLocation][0],
        gOrganisations[orgID][sOrganisation_TableLocation][1],
        gOrganisations[orgID][sOrganisation_TableLocation][2]
    );

    Map_RotateObjects(
        gOrganisations[orgID][sOrganisation_TableObjs],
        37,
        0.0,
        0.0,
        gOrganisations[orgID][sOrganisation_TableLocation][3]
    );
}

Organisation_DestroyTable(orgID) {
    DestroyDynamic3DTextLabel(gOrganisations[orgID][sOrganisation_TableLabel]);

    for (new i; i < 37; ++i)
        DestroyDynamicObject(gOrganisations[orgID][sOrganisation_TableObjs][i]);
}
