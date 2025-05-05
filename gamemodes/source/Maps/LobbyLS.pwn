/*---------------------------------------------------------------------------------------------
 *  File: Maps/LobbyLS.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  Map Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

hook OnPlayerLogin(playerid) {
    RemoveBuildingForPlayer(playerid, 1285, 1725.180, -1272.579, 13.125, 0.250);
    RemoveBuildingForPlayer(playerid, 1286, 1725.180, -1271.560, 13.125, 0.250);
    RemoveBuildingForPlayer(playerid, 1287, 1725.180, -1270.589, 13.125, 0.250);
    RemoveBuildingForPlayer(playerid, 1288, 1725.180, -1269.660, 13.125, 0.250);
    RemoveBuildingForPlayer(playerid, 1289, 1725.180, -1268.900, 13.125, 0.250);
    RemoveBuildingForPlayer(playerid, 1215, 1731.959, -1285.050, 13.140, 0.250);

    return 1;
}

hook OnGameModeInit() {
    new tmpobjid, object_world = -1, object_int = -1;
    tmpobjid = CreateDynamicObject(18766, 1725.335571, -1261.292114, 7.794445, 0.000034, 90.000038, 89.999778, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.655883, -1261.292114, 7.794445, 0.000034, 90.000038, 89.999778, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.475708, -1261.071899, 8.104456, 0.000018, 270.000000, 89.999824, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2898, "law_coffintu", "faketurf_law", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.335571, -1260.841674, 7.794445, 0.000041, 90.000038, 89.999740, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.655883, -1260.841674, 7.794445, 0.000041, 90.000038, 89.999740, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.335571, -1281.683593, 7.794445, 0.000040, 90.000038, 89.999755, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.655883, -1281.683593, 7.794445, 0.000040, 90.000038, 89.999755, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.475708, -1281.463378, 8.104456, 0.000025, 270.000000, 89.999801, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2898, "law_coffintu", "faketurf_law", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.335571, -1281.233154, 7.794445, 0.000048, 90.000038, 89.999717, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.655883, -1281.233154, 7.794445, 0.000048, 90.000038, 89.999717, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.335571, -1271.113037, 7.794445, 0.000048, 90.000038, 89.999732, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.655883, -1271.113037, 7.794445, 0.000048, 90.000038, 89.999732, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.475708, -1270.892822, 8.104456, 0.000034, 270.000000, 89.999778, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2898, "law_coffintu", "faketurf_law", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.335571, -1270.662597, 7.794445, 0.000057, 90.000038, 89.999694, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(18766, 1725.655883, -1270.662597, 7.794445, 0.000057, 90.000038, 89.999694, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 2951, "a51_labdoor", "washapartwall1_256", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1718.425537, -1287.062377, 12.392818, -89.999992, 540.000000, -90.000015, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1718.425537, -1284.762329, 12.392818, -89.999992, 540.000000, -90.000015, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1716.765258, -1287.062377, 12.392818, -89.999992, 450.098937, -179.901062, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1716.765258, -1284.762329, 12.392818, -89.999992, 450.098937, -179.901062, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1715.154296, -1287.062377, 12.392818, -89.999992, 405.098999, 135.098999, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1715.154296, -1284.762329, 12.392818, -89.999992, 405.098999, 135.098999, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1713.573852, -1287.062377, 12.392818, -89.999992, 385.596710, 115.596694, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1713.573852, -1284.762329, 12.392818, -89.999992, 385.596710, 115.596694, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1711.932983, -1287.062377, 12.392818, -89.999992, 373.407165, 103.407119, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1711.932983, -1284.762329, 12.392818, -89.999992, 373.407165, 103.407119, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1710.333129, -1287.062377, 12.392818, -89.999992, 366.794128, 96.794067, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1710.333129, -1284.762329, 12.392818, -89.999992, 366.794128, 96.794067, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1720.005737, -1287.062377, 12.392818, -89.999992, 405.098999, 135.098999, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1720.005737, -1284.762329, 12.392818, -89.999992, 405.098999, 135.098999, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1728.700195, -1297.237670, 12.432820, -89.999992, 295.596679, 115.596717, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1726.400146, -1297.237670, 12.432820, -89.999992, 295.596679, 115.596717, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1728.700195, -1298.897949, 12.432820, -89.999992, 299.747589, 119.747604, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1726.400146, -1298.897949, 12.432820, -89.999992, 299.747589, 119.747604, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1728.700195, -1300.508911, 12.432820, -89.999992, 305.956390, 125.956398, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1726.400146, -1300.508911, 12.432820, -89.999992, 305.956390, 125.956398, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1728.700195, -1302.089355, 12.432820, -89.999992, 300.492370, 120.492370, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1726.400146, -1302.089355, 12.432820, -89.999992, 300.492370, 120.492370, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1728.700195, -1303.730224, 12.432820, -89.999992, 297.941650, 117.941612, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1726.400146, -1303.730224, 12.432820, -89.999992, 297.941650, 117.941612, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1728.700195, -1305.330078, 12.432820, -89.999992, 296.717315, 116.717254, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1726.400146, -1305.330078, 12.432820, -89.999992, 296.717315, 116.717254, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1728.700195, -1295.657470, 12.432820, -89.999992, 305.956390, 125.956398, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19327, 1726.400146, -1295.657470, 12.432820, -89.999992, 305.956390, 125.956398, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19482, 1733.810546, -1264.470581, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}A", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1734.421264, -1265.017089, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}P", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1735.002075, -1265.537109, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}A", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1735.687133, -1266.150390, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}R", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1736.349975, -1266.744506, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}T", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1737.012695, -1267.338134, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}A", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1737.794921, -1268.037841, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}M", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1738.502319, -1268.671264, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}E", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1739.150146, -1269.251586, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}N", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1739.820678, -1269.851684, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}T", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 1740.490844, -1270.451416, 19.979145, -0.000022, -0.000019, -131.800018, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}O", 130, "Impact", 150, 1, 0x00000000, 0x00000000, 1);
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    tmpobjid = CreateDynamicObject(1468, 1745.469116, -1277.974121, 13.778185, 0.000000, 0.000000, 70.300018, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1745.197387, -1282.930664, 13.778185, 0.000000, 0.000000, 102.800010, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1745.817382, -1285.661499, 13.778185, 0.000000, 0.000000, 102.800010, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1743.876342, -1288.738281, 13.786486, 0.000000, 0.000000, -168.000015, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1738.803833, -1289.785156, 13.786486, 0.000000, 0.000000, -169.100036, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1733.675537, -1290.396728, 13.786486, 0.000000, 0.000000, -177.000061, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1727.389160, -1258.330566, 13.786486, 0.000000, 0.000000, 2.999938, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1724.776855, -1261.090576, 13.786486, 0.000000, 0.000000, -90.500030, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1724.732177, -1266.241088, 13.786486, 0.000000, 0.000000, -90.500030, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1724.687011, -1271.411010, 13.786486, 0.000000, 0.000000, -90.500030, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1724.641845, -1276.581054, 13.786486, 0.000000, 0.000000, -90.500030, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1468, 1724.597412, -1281.740966, 13.786486, 0.000000, 0.000000, -90.500030, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1341, 1743.140014, -1275.328369, 13.535421, 0.000000, 0.000000, -159.100051, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1342, 1741.849365, -1277.420288, 13.557739, 0.000000, 0.000000, -37.599987, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1256, 1737.066650, -1278.217285, 13.200716, 0.000000, 0.000059, -38.600002, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1256, 1732.661987, -1283.734252, 13.200716, 0.000000, 0.000059, -38.600002, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1432, 1725.954956, -1265.949707, 12.545193, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1432, 1725.964843, -1276.329711, 12.545193, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(638, 1734.832031, -1281.015258, 13.241254, 0.000000, 0.000000, -38.400005, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1223, 1733.760375, -1282.342163, 12.546888, 0.000000, 0.000000, 145.299957, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1223, 1735.741699, -1279.481811, 12.546888, 0.000000, 0.000000, 145.299957, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1256, 1732.217285, -1287.165649, 13.200716, 0.000000, 0.000059, 12.899990, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1368, 1726.505493, -1271.965698, 13.227989, 0.000000, 0.000000, 90.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1368, 1726.505493, -1261.924682, 13.227989, 0.000000, 0.000000, 90.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1368, 1726.505493, -1282.376342, 13.227989, 0.000000, 0.000000, 90.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(792, 1725.461425, -1274.312133, 12.585701, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(792, 1725.461425, -1278.012695, 12.585701, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(792, 1725.461425, -1285.013793, 12.585701, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(792, 1725.461425, -1267.392944, 12.585701, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(792, 1725.461425, -1264.452392, 12.585701, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1287, 1726.514648, -1280.619995, 13.117283, 0.000000, 0.000000, 270.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1288, 1726.514648, -1280.009765, 13.117283, 0.000000, 0.000000, 270.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1285, 1726.514648, -1279.419311, 13.117283, 0.000000, 0.000000, 270.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1216, 1726.498657, -1269.802612, 13.236042, 0.000000, 0.000000, 90.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1244, 1726.561279, -1259.724487, 13.335240, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1258, 1726.440673, -1268.960327, 13.145860, 0.000000, 0.000000, 90.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1346, 1707.266601, -1286.833007, 13.896879, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1257, 1707.053588, -1277.861328, 13.832818, 0.000000, 0.000000, 180.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1722.211914, -1259.737792, 12.792811, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1722.211914, -1265.288574, 12.792811, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1722.211914, -1270.769409, 12.792811, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1722.211914, -1276.279907, 12.792811, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1722.211914, -1282.750610, 12.792811, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(640, 1743.944458, -1289.155273, 13.246351, 0.000000, 0.000000, 101.900009, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(640, 1738.738159, -1290.252197, 13.246351, 0.000000, 0.000000, 101.900009, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(640, 1733.774291, -1290.900756, 13.246351, 0.000000, 0.000000, 92.800018, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1733.239379, -1293.322753, 12.792811, 0.000000, 0.000000, 5.599997, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1738.572143, -1292.785034, 12.792811, 0.000000, 0.000000, 11.499998, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 1743.697021, -1291.742553, 12.792811, 0.000000, 0.000000, 11.499998, object_world, object_int, -1, 300.00, 300.00);

    return 1;
}
