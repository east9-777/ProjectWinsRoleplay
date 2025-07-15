/*---------------------------------------------------------------------------------------------
 *  File: Item/Vehicle.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

ItemVehicle_Use(playerid, itemID, amount, callerID, callerData) {
    #pragma unused amount
    #pragma unused callerData

    if (IsPlayerInAnyVehicle(playerid)) {
        Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PODE PEGAR UM VEICULO ENQUANTO ESTIVER EM UM");
        return 0;
    }

    new Float:x, Float:y, Float:z, Float:rotZ;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, rotZ);

    new vehicleid = Vehicle_CreateTemp(itemID, x, y, z, rotZ, random(255), random(255), playerid, kVehicleFlag_DestroyOnExit);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    if (callerID == 1)
        Inventory_Close(playerid, false);

    return 0;
}

ItemVehicle_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = itemID;
    rx = 0.0;
    ry = 0.0;
    rz = 60.0;
    zoom = 1.0;
}

ItemVehicle_GetObjModel(itemID) {
    return itemID;
}

ItemVehicle_GetName(itemID, name[], maxLength) {
    strcopy(name, kVehiclesName[itemID - 400], maxLength);
}

#if !defined FINAL
CMD:darveiculo(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid;
    new vehicleModel;

    if (sscanf(params, "rK<vehicle>(-1)", targetid, vehicleModel))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /DARVEICULO [NOME/ID DO JOGADOR] [MODELO]");

    if (vehicleModel == -1)
        return Notification_Show(playerid, eNotificationKind_Error, "MODELO INVALIDO");

    return TryToAddItemToInventory(playerid, targetid, eItemClassID_Vehicle, vehicleModel, 1);
}
#endif
