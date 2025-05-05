/*---------------------------------------------------------------------------------------------
 *  File: Maps/WpnMaterialRoute.pwn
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

hook OnGameModeInit() {
    new tmpobjid, object_world = -1, object_int = -1;
    tmpobjid = CreateDynamicObject(1558, 1652.096679, 733.307800, 10.400305, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1653.046386, 733.307800, 10.400305, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1652.566284, 733.307800, 11.430316, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1329.522827, 1086.806396, 10.385308, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1330.472534, 1086.806396, 10.385308, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1329.992431, 1086.806396, 11.415319, 0.000000, 0.000007, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2364.265380, 2567.507812, 10.395307, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2365.215087, 2567.507812, 10.395307, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2364.735107, 2567.507812, 11.425318, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -155.152206, 2764.126708, 62.194347, 0.000009, -0.000004, 142.800003, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -155.908676, 2764.700927, 62.194347, 0.000009, -0.000004, 142.800003, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -155.526260, 2764.410644, 63.224357, 0.000009, -0.000004, 142.800003, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -732.261840, 2754.729736, 46.781543, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -731.312133, 2754.729736, 46.781543, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -731.792236, 2754.729736, 47.811553, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -829.412414, 1553.131225, 26.702184, -0.000007, -0.000000, -90.000015, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -829.412414, 1552.181518, 26.702184, -0.000007, -0.000000, -90.000015, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -829.412414, 1552.661621, 27.732194, -0.000007, -0.000000, -90.000015, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -137.676696, 1164.202636, 19.304985, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -136.726989, 1164.202636, 19.304985, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -137.207092, 1164.202636, 20.334995, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -100.516349, 1367.981811, 9.838433, 0.000000, 0.000007, 98.899925, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -100.663276, 1368.920043, 9.838433, 0.000000, 0.000007, 98.899925, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -100.589004, 1368.445800, 10.868444, 0.000000, 0.000007, 98.899925, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2047.265502, 149.795211, 28.400934, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2046.315795, 149.795211, 28.400934, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2046.795898, 149.795211, 29.430944, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2141.408935, -271.030578, 34.905288, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2140.459228, -271.030578, 34.905288, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2140.939208, -271.030578, 35.935298, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2514.318115, -662.124267, 138.885269, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2514.318115, -661.174560, 138.885269, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2514.318115, -661.654541, 139.915267, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -1851.781738, -1626.235717, 21.530254, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -1850.832031, -1626.235717, 21.530254, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -1851.312133, -1626.235717, 22.560264, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2072.032470, -2248.708251, 31.352342, -0.000012, 0.000026, -36.600021, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2071.269775, -2249.274658, 31.352342, -0.000012, 0.000026, -36.600021, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -2071.655517, -2248.988281, 32.382354, -0.000012, 0.000026, -36.600021, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -1552.324584, -2724.566162, 48.112422, 0.000000, 0.000007, -34.599964, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -1551.542846, -2725.105224, 48.112422, 0.000000, 0.000007, -34.599964, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -1551.937988, -2724.832763, 49.142433, 0.000000, 0.000007, -34.599964, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -278.748718, -2154.310058, 28.115215, 0.000000, 0.000007, -63.100082, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -278.319030, -2155.157226, 28.115215, 0.000000, 0.000007, -63.100082, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, -278.536254, -2154.729003, 29.145225, 0.000000, 0.000007, -63.100082, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1695.861816, -2012.046752, 13.707709, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1695.861816, -2011.097045, 13.707709, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 1695.861816, -2011.577148, 14.737720, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2077.981201, -2085.335693, 13.131871, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2078.930908, -2085.335693, 13.131871, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2078.450927, -2085.335693, 14.161882, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2450.710693, -958.212707, 79.617538, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2451.660400, -958.212707, 79.617538, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2451.180419, -958.212707, 80.647552, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2317.536376, -53.824520, 26.049371, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2317.536376, -52.874813, 26.049371, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2317.536376, -53.354793, 27.079381, 0.000015, 0.000007, 89.999923, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2864.761474, 891.307067, 10.332793, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2865.711181, 891.307067, 10.332793, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(1558, 2865.231201, 891.307067, 11.362804, 0.000000, 0.000015, 0.000000, object_world, object_int, -1, 100.00, 100.00);

    return 1;
}
