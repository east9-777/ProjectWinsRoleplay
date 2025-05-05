/*---------------------------------------------------------------------------------------------
 *  File: House/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kHouse_Max          512
#define kHouse_InvalidID    -1

enum sHouseData {
    sHouseData_Next,
    sHouseData_Previous,
    bool:sHouseData_Exists,

    sHouseData_CharacterDBID,
    bool:sHouseData_IsLocked,

    sHouseData_InteriorID,
    sHouseData_Price,

    Float:sHouseData_PosX,
    Float:sHouseData_PosY,
    Float:sHouseData_PosZ,

    sHouseData_Pickup,
    sHouseData_LeaveArea,
    sHouseData_TextLabel,
}

new gHouses[kHouse_Max][sHouseData];
new Pool:gHousesPool<kHouse_Max>;

new gHousesLargerID = -1;

enum sHouseInterior {
    sHouseInterior_ID,
    Float:sHouseInterior_PosX,
    Float:sHouseInterior_PosY,
    Float:sHouseInterior_PosZ,
}

new const kHouse_Interiors[][sHouseInterior] = {
    { 5, 1260.64, -785.37, 1091.91 },
    { 5, 140.17, 1366.07, 1083.65 },
    { 12, 2324.53, -1149.54, 1050.71 },
    { 7, 225.68, 1021.45, 1084.02 },
    { 6, 234.19, 1063.73, 1084.21 },
    { 5, 226.30, 1114.24, 1080.99 },
    { 3, 235.34, 1186.68, 1080.26 },
    { 2, 491.07, 1398.50, 1080.26 },
    { 10, 24.04, 1340.17, 1084.38 },
    { 15, -283.44, 1470.93, 1084.38 },
    { 4, -260.49, 1456.75, 1084.37 },
    { 9, 83.03, 1322.28, 1083.87 },
    { 9, 2317.89, -1026.76, 1050.22 },
    { 3, 2495.98, -1692.08, 1014.74 },
    { 8, 2807.48, -1174.76, 1025.57 },
    { 6, 2196.85, -1204.25, 1049.02 },
    { 15, 377.15, 1417.41, 1081.33 },
    { 10, 2270.38, -1210.35, 1047.56 },
    { 2, 446.99, 1397.07, 1084.30 },
    { 15, 387.22, 1471.70, 1080.19 },
    { 5, 22.88, 1403.33, 1084.44 },
    { 8, 2365.31, -1135.60, 1050.88 },
    { 2, 2237.59, -1081.64, 1049.02 },
    { 15, 295.04, 1472.26, 1080.26 },
    { 4, 261.12, 1284.30, 1080.26 },
    { 4, 221.92, 1140.20, 1082.61 },
    { 6, -68.81, 1351.21, 1080.21 },
    { 9, 260.85, 1237.24, 1084.26 },
    { 2, 2468.84, -1698.24, 1013.51 },
    { 1, 223.20, 1287.08, 1082.14 },
    { 11, 2283.04, -1140.28, 1050.90 },
    { 15, 328.05, 1477.73, 1084.44 },
    { 1, 223.20, 1287.08, 1082.14 },
    { 8, -42.59, 1405.47, 1084.43 },
    { 12, 446.90, 506.35, 1001.42 },
    { 4, 299.78, 309.89, 1003.30 },
    { 6, 2308.77, -1212.94, 1049.02 },
    { 5, 2233.64, -1115.26, 1050.88 },
    { 1, 2218.40, -1076.18, 1050.48 },
    { 2, 266.50, 304.90, 999.15 },
    { 1, 243.72, 304.91, 999.15 },
    { 6, 343.81, 304.86, 999.15 },
    { 10, 2259.38, -1135.77, 1050.64 }
};
