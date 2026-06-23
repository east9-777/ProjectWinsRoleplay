/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

stock HasPlayerPermissionToUseVehicle(playerid, vehicleid) {
    switch (gVehicles[vehicleid][sVehicle_OwnerKind]) {
        case eVehicleOwnerKind_Player:
            return gVehicles[vehicleid][sVehicle_OwnerID] == playerid;

        case eVehicleOwnerKind_Organisation:
            return gVehicles[vehicleid][sVehicle_OwnerID] == gPlayers[playerid][sPlayer_OrgID];

        default:
            return 0;
    }

    return 0;
}

static ShowHelpDialog(playerid) {
    static const kHelpDialogBody[] =                    \
        " \tComando\tParâmetros\n"                      \
        "[1]\t{0086FF}/v trancar\t \n"                  \
        "[2]\t{0086FF}/v destrancar\t \n"               \
        "[3]\t{0086FF}/v farol\t \n"                    \
        "[4]\t{0086FF}/v portamalas\t \n"               \
        "[5]\t{0086FF}/v capo\t \n"                     \
        "[6]\t{0086FF}/v ejetar\t{B1B1B1}[Nome/ID]\n"
    ;

    DialogShow(playerid, Dummy, DIALOG_STYLE_TABLIST_HEADERS, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- /v", kHelpDialogBody, "Ok", "");
}

CMD:v(playerid, params[]) {
    static subcmd[24 + 1];

    new vehicleid = GetPlayerVehicleID(playerid);

    if (vehicleid == 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA EM UM VEICULO");

    if (GetPlayerVehicleSeat(playerid) != 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA DIRIGINDO O VEICULO");

    new paramsIndex;

    while (params[paramsIndex] != ' ' && params[paramsIndex] != EOS) {
        if (paramsIndex + 1 >= sizeof subcmd)
            break;

        subcmd[paramsIndex] = params[paramsIndex];
        paramsIndex += 1;
    }

    subcmd[paramsIndex] = EOS;

    if (strcmp(subcmd, "trancar") == 0) {
        if (gVehicles[vehicleid][sVehicle_IsLocked])
            return Notification_Show(playerid, eNotificationKind_Error, "O VEICULO JA ESTA TRANCADO");

        gVehicles[vehicleid][sVehicle_IsLocked] = true;
        SetVehicleParamsForPlayer(vehicleid, playerid, false, true);

        Notification_Show(playerid, eNotificationKind_Success, "VEICULO TRANCADO");
    }
    else if (strcmp(subcmd, "destrancar") == 0) {
        if (!gVehicles[vehicleid][sVehicle_IsLocked])
            return Notification_Show(playerid, eNotificationKind_Error, "O VEICULO JA ESTA DESTRANCADO");

        gVehicles[vehicleid][sVehicle_IsLocked] = false;
        SetVehicleParamsForPlayer(vehicleid, playerid, false, false);

        Notification_Show(playerid, eNotificationKind_Success, "VEICULO DESTRANCADO");
    }
    else if (strcmp(subcmd, "farol") == 0) {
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
    else if (strcmp(subcmd, "portamalas") == 0) {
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
    else if (strcmp(subcmd, "capo") == 0) {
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
    else if (strcmp(subcmd, "ejetar") == 0) {
        new ejectID;

        if (sscanf(params[paramsIndex], "r", ejectID))
            return Notification_Show(playerid, eNotificationKind_Error, "USE: /V EJETAR [ID DO JOGADOR]");

        CHECK_TARGET_ID(playerid, ejectID);

        if (!IsPlayerInVehicle(ejectID, vehicleid))
            return Notification_Show(playerid, eNotificationKind_Error, "O JOGADOR NAO ESTA NESTE VEICULO");

        RemovePlayerFromVehicle(ejectID, true);
    }
    else {
        ShowHelpDialog(playerid);
    }

    return 1;
}

hook OnPlayerEnterVehicleW(playerid, vehicleid, bool:isDriver) {
    if (!isDriver)
        return 1;

    SendClientMessage(playerid, COLOUR_INFO, "[INFO]{FFFFFF} Pressione {909090}[Y]{FFFFFF} para ligar o motor do veículo ou digite /v para ver os comandos.");

    return 1;
}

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
    if (HasPlayerPermissionToUseVehicle(playerid, vehicleid)) {
        if (gVehicles[vehicleid][sVehicle_IsLocked])
            Interactable_AddToMenu(playerid, true, "Destrancar veiculo", __addressof(LockOrUnlockVehicle), vehicleid);
        else
            Interactable_AddToMenu(playerid, true, "Trancar veiculo", __addressof(LockOrUnlockVehicle), vehicleid);
    }
}
