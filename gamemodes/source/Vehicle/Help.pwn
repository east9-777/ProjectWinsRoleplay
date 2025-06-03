/*---------------------------------------------------------------------------------------------
 *  File: Vehicle/Help.pwn
 *  Created at: 03/06/2025 12:29
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

DIALOG:Vehicle_Help(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new vehicleid = GetPlayerVehicleID(playerid);

    if (vehicleid == 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA EM UM VEICULO");

    if (GetPlayerVehicleSeat(playerid) != 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA DIRIGINDO O VEICULO");

    HandleVAlt(playerid, vehicleid, listitem + 1);

    return 1;
}

static ShowHelpDialog(playerid) {
    static const kHelpDialogBody[] =    \
        "[1]\t{0086FF}/v trancar\n"     \
        "[2]\t{0086FF}/v destrancar\n"  \
        "[3]\t{0086FF}/v cinto\n"       \
        "[4]\t{0086FF}/v farol\n"       \
        "[5]\t{0086FF}/v portamalas\n"  \
        "[6]\t{0086FF}/v trunk\n"       \
        "[7]\t{0086FF}/v capo\n"
    ;

    DialogShow(playerid, Dummy, DIALOG_STYLE_TABLIST, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- /v", kHelpDialogBody, "Executar", "Fechar");
}

CMD:v(playerid, params[]) {
    new vehicleid = GetPlayerVehicleID(playerid);

    if (vehicleid == 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA EM UM VEICULO");

    if (GetPlayerVehicleSeat(playerid) != 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA DIRIGINDO O VEICULO");

    if (vehicleid == INVALID_VEHICLE_ID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA EM UM VEICULO");

    new alt;

    if (sscanf(params, "'trancar'|'destrancar'|'farol'|'portamalas'|'capo'|'ajuda'", alt))
        return Notification_Show(playerid, eNotificationKind_Error, "USE: /V [COMANDO] OU /V AJUDA");

    HandleVAlt(playerid, vehicleid, alt);

    return 1;
}

static HandleVAlt(playerid, vehicleid, alt) {
    switch (alt) {
        case 1: {
            if (gVehicles[vehicleid][sVehicle_IsLocked])
                return Notification_Show(playerid, eNotificationKind_Error, "O VEICULO JA ESTA TRANCADO");

            gVehicles[vehicleid][sVehicle_IsLocked] = true;
            SetVehicleParamsForPlayer(vehicleid, playerid, false, true);

            Notification_Show(playerid, eNotificationKind_Success, "VEICULO TRANCADO");
        }

        case 2: {
            if (!gVehicles[vehicleid][sVehicle_IsLocked])
                return Notification_Show(playerid, eNotificationKind_Error, "O VEICULO JA ESTA DESTRANCADO");

            gVehicles[vehicleid][sVehicle_IsLocked] = false;
            SetVehicleParamsForPlayer(vehicleid, playerid, false, false);

            Notification_Show(playerid, eNotificationKind_Success, "VEICULO DESTRANCADO");
        }

        case 3: {
            if (gVehicles[vehicleid][sVehicle_IsLightsOn]) {
                new engine, lights, alarm, doors, bonnet, boot, objective;

                GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
                SetVehicleParamsEx(vehicleid, engine, false, alarm, doors, bonnet, boot, objective);

                gVehicles[vehicleid][sVehicle_IsLightsOn] = false;
                Notification_Show(playerid, eNotificationKind_Success, "FAROL DESLIGADO");
            }
            else {
                new engine, lights, alarm, doors, bonnet, boot, objective;

                GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
                SetVehicleParamsEx(vehicleid, engine, true, alarm, doors, bonnet, boot, objective);

                gVehicles[vehicleid][sVehicle_IsLightsOn] = true;
                Notification_Show(playerid, eNotificationKind_Success, "FAROL LIGADO");
            }
        }

        case 4: {
            if (gVehicles[vehicleid][sVehicle_IsTrunkOpen]) {
                new engine, lights, alarm, doors, bonnet, boot, objective;

                GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
                SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, false, objective);

                gVehicles[vehicleid][sVehicle_IsTrunkOpen] = false;
                Notification_Show(playerid, eNotificationKind_Success, "PORTA MALAS FECHADO");
            }
            else {
                new engine, lights, alarm, doors, bonnet, boot, objective;

                GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
                SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, true, objective);

                gVehicles[vehicleid][sVehicle_IsTrunkOpen] = true;
                Notification_Show(playerid, eNotificationKind_Success, "PORTA MALAS ABERTO");
            }
        }

        case 5: {
            if (gVehicles[vehicleid][sVehicle_IsBonnetOpen]) {
                new engine, lights, alarm, doors, bonnet, boot, objective;

                GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
                SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, false, boot, objective);

                gVehicles[vehicleid][sVehicle_IsBonnetOpen] = false;
                Notification_Show(playerid, eNotificationKind_Success, "CAPO FECHADO");
            }
            else {
                new engine, lights, alarm, doors, bonnet, boot, objective;

                GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
                SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, true, boot, objective);

                gVehicles[vehicleid][sVehicle_IsBonnetOpen] = true;
                Notification_Show(playerid, eNotificationKind_Success, "CAPO ABERTO");
            }
        }

        default:
            ShowHelpDialog(playerid);
    }

    return 1;
}
