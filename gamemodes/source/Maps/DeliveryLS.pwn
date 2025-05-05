/*---------------------------------------------------------------------------------------------
 *  File: Maps/DeliveryLS.pwn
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
    RemoveBuildingForPlayer(playerid, 3624, 2788.159, -2455.879, 16.726, 0.250);
    RemoveBuildingForPlayer(playerid, 3710, 2788.159, -2455.879, 16.726, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2783.780, -2448.479, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2791.949, -2448.479, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2797.520, -2448.340, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2791.949, -2463.820, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2783.780, -2463.820, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3624, 2788.159, -2493.979, 16.726, 0.250);
    RemoveBuildingForPlayer(playerid, 3710, 2788.159, -2493.979, 16.726, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2791.949, -2501.840, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2783.780, -2501.840, 14.695, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2783.780, -2486.959, 14.656, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2797.520, -2486.830, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2791.949, -2486.959, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3624, 2788.159, -2417.790, 16.726, 0.250);
    RemoveBuildingForPlayer(playerid, 3710, 2788.159, -2417.790, 16.726, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2797.520, -2410.080, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2791.949, -2410.209, 14.656, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2791.949, -2425.350, 14.671, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2783.780, -2425.350, 14.632, 0.250);
    RemoveBuildingForPlayer(playerid, 3761, 2783.780, -2410.209, 14.671, 0.250);
    RemoveBuildingForPlayer(playerid, 3626, 2746.409, -2453.479, 14.078, 0.250);
    RemoveBuildingForPlayer(playerid, 3770, 2746.409, -2453.479, 14.078, 0.250);

    return 1;
}

hook OnGameModeInit() {
    new tmpobjid, object_world = -1, object_int = -1;
    tmpobjid = CreateDynamicObject(19376, 2775.180419, -2441.561523, 7.401391, 0.000006, 0.000003, 57.099998, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2775.211425, -2447.057373, 7.401391, 0.000006, 0.000003, 57.099998, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2775.083496, -2451.819335, 7.401391, 0.000006, 0.000003, 57.099998, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2775.217529, -2436.995849, 7.401391, 0.000006, 0.000003, 57.099998, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2803.032958, -2452.614257, 7.401391, 0.000009, -0.000001, -122.899978, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2803.001953, -2447.118408, 7.401391, 0.000009, -0.000001, -122.899978, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2803.129882, -2442.356445, 7.401391, 0.000009, -0.000001, -122.899978, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2802.995849, -2457.179931, 7.401391, 0.000009, -0.000001, -122.899978, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2803.032958, -2472.935302, 7.401391, 0.000003, -0.000006, -122.899955, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2803.001953, -2467.439453, 7.401391, 0.000003, -0.000006, -122.899955, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2803.129882, -2462.677490, 7.401391, 0.000003, -0.000006, -122.899955, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19376, 2802.995849, -2477.500976, 7.401391, 0.000003, -0.000006, -122.899955, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterial(tmpobjid, 0, 18996, "mattextures", "sampwhite", 0x00000000);
    tmpobjid = CreateDynamicObject(19482, 2789.688476, -2434.250000, 18.372360, -0.000037, 0.000000, -89.999885, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{000000}Ls", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2790.918701, -2434.250000, 18.372360, -0.000037, 0.000000, -89.999885, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{000000}Delivery", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2789.688476, -2434.270019, 18.372360, -0.000052, 0.000000, -89.999839, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}Ls", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2790.918701, -2434.270019, 18.372360, -0.000052, 0.000000, -89.999839, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}Delivery", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2789.688476, -2434.239990, 18.372360, -0.000045, 0.000000, -89.999862, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{000000}Ls", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2790.918701, -2434.239990, 18.372360, -0.000045, 0.000000, -89.999862, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{000000}Delivery", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2789.688476, -2434.219970, 18.372360, -0.000045, 0.000000, -89.999862, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{000000}Ls", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2790.918701, -2434.219970, 18.372360, -0.000045, 0.000000, -89.999862, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{000000}Delivery", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2794.711425, -2434.250000, 18.372360, -0.000037, 0.000000, -89.999885, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}--------", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2793.400878, -2434.250000, 18.372360, -0.000037, 0.000000, -89.999885, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}--------", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2792.340576, -2434.250000, 18.372360, -0.000037, 0.000000, -89.999885, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}-----", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2786.579833, -2434.250000, 18.372360, -0.000029, 0.000007, 90.000030, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}--------", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2787.890380, -2434.250000, 18.372360, -0.000029, 0.000007, 90.000030, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}--------", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    tmpobjid = CreateDynamicObject(19482, 2788.950683, -2434.250000, 18.372360, -0.000029, 0.000007, 90.000030, object_world, object_int, -1, 300.00, 300.00);
    SetDynamicObjectMaterialText(tmpobjid, 0, "{FFFFFF}-----", 120, "Impact", 60, 1, 0x00000000, 0x00000000, 1);
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    tmpobjid = CreateDynamicObject(3624, 2790.724853, -2420.205078, 16.726600, 0.000000, 0.000007, 89.999969, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3761, 2783.014892, -2410.844970, 14.632800, 0.000000, 0.000007, 89.999969, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3761, 2783.144775, -2416.415039, 14.656294, 0.000000, 0.000007, 89.999969, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3761, 2798.284912, -2416.415039, 14.671895, 0.000000, 0.000007, 89.999969, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3761, 2798.284912, -2424.584960, 14.632800, 0.000000, 0.000007, 89.999969, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3761, 2783.144775, -2424.584960, 14.671895, 0.000000, 0.000007, 89.999969, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3626, 2772.643310, -2461.850585, 14.078100, 0.000000, 0.000000, 270.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(19875, 2771.060791, -2458.985595, 12.868568, 0.000000, 0.000000, 1170.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1967, 2778.361572, -2408.620117, 14.367800, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1967, 2778.361572, -2408.560546, 14.367800, 0.000000, -0.000007, 179.999954, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1967, 2803.148925, -2408.620117, 14.367800, 0.000000, 0.000022, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1967, 2803.148925, -2408.560546, 14.367800, 0.000000, -0.000022, 179.999862, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2991, 2790.755126, -2407.579589, 13.272747, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(19638, 2791.715332, -2408.786621, 12.882276, 51.899959, 0.000012, -0.000072, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(19638, 2792.255371, -2408.786621, 12.882276, 51.899959, 0.000012, -0.000072, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(19636, 2792.525634, -2408.104248, 13.902515, 0.000000, 0.000000, 18.199998, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(19636, 2792.525634, -2408.104248, 14.042510, 0.000000, 0.000000, 15.099988, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(19636, 2792.525634, -2408.104248, 14.202514, 0.000000, 0.000000, 24.199993, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3015, 2792.914794, -2406.815673, 12.732310, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3015, 2793.365234, -2406.815673, 12.732310, 0.000000, 0.000000, 8.300000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2789.162353, -2406.579101, 14.262517, 270.000000, 360.000000, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2789.842773, -2406.579101, 14.262517, 270.000000, 360.000000, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2790.511962, -2406.579101, 14.262517, 270.000000, 360.000000, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2791.201904, -2406.579101, 14.262517, 270.000000, 360.000000, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2791.901367, -2406.579101, 14.262517, 270.000000, 360.000000, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2791.901367, -2406.579101, 14.962521, 270.000000, 5.200006, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2791.143798, -2406.510742, 14.962521, 270.000000, 0.600006, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(2912, 2790.452880, -2406.503906, 14.962521, 270.000000, 0.600006, 540.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(917, 2789.009033, -2408.344970, 14.033242, 0.000000, 0.000000, -27.399997, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(917, 2789.338378, -2408.100341, 14.033242, 0.000000, 0.000000, -27.399997, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3014, 2788.377197, -2406.852294, 12.883282, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3014, 2788.377197, -2407.452392, 12.883282, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3014, 2787.806640, -2406.851806, 12.883282, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3014, 2787.806884, -2407.452392, 12.883282, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3014, 2788.086914, -2407.161865, 13.343291, 0.000000, 0.000000, -18.499998, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1292, 2801.479003, -2413.751953, 13.181733, 0.000000, 0.000000, 270.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1292, 2801.479003, -2414.831542, 13.181733, 0.000000, 0.000000, 270.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1256, 2801.610595, -2411.641845, 13.228260, 0.000007, -0.000045, 359.999572, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(3577, 2799.932617, -2435.806640, 13.314819, 0.000000, 0.000000, 180.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(1442, 2720.230712, -2405.346923, 13.165772, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2768.653564, -2425.971191, 12.724361, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2768.653564, -2434.421875, 12.724361, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2768.653564, -2441.982910, 12.724361, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2768.653564, -2450.433593, 12.724361, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2768.653564, -2472.374023, 12.724361, 0.000000, 0.000014, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2768.653564, -2480.824707, 12.724361, 0.000000, 0.000014, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2425.971191, 12.724361, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2434.421875, 12.724361, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2441.982910, 12.724361, 0.000000, 0.000014, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2450.433593, 12.724361, 0.000000, 0.000014, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2472.374023, 12.724361, 0.000000, 0.000022, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2480.824707, 12.724361, 0.000000, 0.000022, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2456.542724, 12.724361, 0.000000, 0.000022, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(738, 2753.760986, -2464.993408, 12.724361, 0.000000, 0.000022, 0.000000, object_world, object_int, -1, 300.00, 300.00);
    tmpobjid = CreateDynamicObject(18688, 2720.184814, -2405.434326, 12.080945, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 300.00, 300.00);

    return 1;
}
