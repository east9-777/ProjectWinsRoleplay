/*---------------------------------------------------------------------------------------------
 *  File: Maps/DrugMaterialRoute.pwn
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
    tmpobjid = CreateDynamicObject(3632, 1460.342041, 1098.107299, 10.290306, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 2803.264892, 891.072937, 10.217803, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 2395.641357, 2760.417236, 10.290321, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -1565.027587, 2706.048828, 55.295902, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -23.584461, 1347.783691, 8.641878, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -1676.118164, 434.211456, 6.659693, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -2541.826171, -613.047729, 132.190811, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -2083.054931, -2512.250000, 30.085741, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -2199.270263, -2339.108642, 30.095006, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -89.228263, -1596.020507, 2.100719, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 1729.116821, -2068.468261, 12.978005, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 2771.733886, -2380.192626, 13.102817, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 2509.111816, -964.363586, 81.774215, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 2354.313720, -651.209350, 127.534729, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 2331.705810, 9.748427, 25.946578, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 1489.057128, 360.179595, 18.864822, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 1336.595458, 398.103179, 19.024690, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 306.582458, 47.371665, 2.250610, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, 39.521900, -248.884155, 1.243968, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);
    tmpobjid = CreateDynamicObject(3632, -2509.071289, 2370.592529, 4.456993, 0.000000, 0.000000, 0.000000, object_world, object_int, -1, 100.00, 100.00);

    return 1;
}
