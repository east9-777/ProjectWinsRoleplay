/*---------------------------------------------------------------------------------------------
 *  File: Vehicle/Interaction.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static LockOrUnlockVehicle(playerid, vehicleid) {
    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

    if (gVehicles[vehicleid][sVehicle_IsLocked]) {
        gVehicles[vehicleid][sVehicle_IsLocked] = false;
        SetVehicleParamsEx(vehicleid, engine, lights, alarm, false, bonnet, boot, objective);
        Notification_Show(playerid, eNotificationKind_Success, "VEICULO DESTRANCADO");
    }
    else {
        gVehicles[vehicleid][sVehicle_IsLocked] = true;
        SetVehicleParamsEx(vehicleid, engine, lights, alarm, true, bonnet, boot, objective);
        Notification_Show(playerid, eNotificationKind_Success, "VEICULO TRANCADO");
    }
}

hook OnPlayerApproachVehicle(playerid, vehicleid) {
    if (playerid == gVehicles[vehicleid][sVehicle_OwnerID]) {
        if (gVehicles[vehicleid][sVehicle_IsLocked])
            Interactable_AddToMenu(playerid, true, "Destrancar veiculo", __addressof(LockOrUnlockVehicle), vehicleid);
        else
            Interactable_AddToMenu(playerid, true, "Trancar veiculo", __addressof(LockOrUnlockVehicle), vehicleid);
    }
}
