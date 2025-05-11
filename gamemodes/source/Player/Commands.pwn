/*---------------------------------------------------------------------------------------------
 *  File: Player/Commands.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Fabricio Nascimento <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gPRequestID[MAX_PLAYERS];

hook OnPlayerLogin(playerid) {
    gPRequestID[playerid] = kRequest_InvalidID;

    return 1;
}

CMD:pos(playerid) {
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    new Float:rz;
    GetPlayerFacingAngle(playerid, rz);

    return SendClientMessage(playerid, COLOUR_SUCCESS, "x: %.2f, y: %.2f, z: %.2f, rz: %.2f", x, y, z, rz);
}

CMD:pagar(playerid, const params[]) {
    new targetid, value;

    if (sscanf(params, "ri", targetid, value))
        return SendClientMessage(playerid, COLOUR_ERROR, "Use: /pagar [Nome/ID] [Valor]");

    if (targetid == playerid)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCÊ NÃO PODE PAGAR A SI MESMO");

    if (value <= 0)
        return Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");

    if (gPlayers[playerid][sPlayer_Money] < value)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DINHEIRO SUFICIENTE");

    if (!IsPlayerConnected(targetid))
        return Notification_Show(playerid, eNotificationKind_Error, "JOGADOR NAO ESTA ONLINE");

    new Float:pos[3];
    GetPlayerPos(playerid, pos[0], pos[1], pos[2]);

    if (!IsPlayerInRangeOfPoint(targetid, 2.5, pos[0], pos[1], pos[2]))
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA PERTO DO JOGADOR");

    SetPVarInt(playerid, "PaymentValue", value);
    SetPVarInt(playerid, "TargetID", targetid);
    SetPVarInt(playerid, "TargetDBID", gPlayers[playerid][sPlayer_CharDBID]);

    gPRequestID[playerid] = SendRequestToPlayer(playerid, va_return("VOCE DESEJA PAGAR %d PARA %s?", value, Character_GetName(targetid)), "CONFIRMACAO DE PAGAMENTO");

    return 1;
}

hook OnPlayerRequestResponse(playerid, requestid, response) {
    if (requestid != gPRequestID[playerid])
        return 1;

    if (response == kRequestResponse_Yes) {
        new value = GetPVarInt(playerid, "PaymentValue");
        new targetid = GetPVarInt(playerid, "TargetID");

        if (gPlayers[targetid][sPlayer_CharDBID] == gPlayers[playerid][sPlayer_CharDBID]) {
            Notification_Show(playerid, eNotificationKind_Error, "O JOGADOR NAO ESTA CONECTADO");
            goto END;
        }

        GivePlayerMoney(targetid, value);
        GivePlayerMoney(playerid, -value);

        Notification_Show(targetid, eNotificationKind_Success, "VOCE RECEBEU %d DE %s", value, Character_GetName(playerid));
        Notification_Show(playerid, eNotificationKind_Success, "PAGAMENTO REALIZADO COM SUCESSO");
    }
    else  {
        Notification_Show(playerid, eNotificationKind_Error, "PAGAMENTO CANCELADO");
    }

END:
    DeletePVar(playerid, "PaymentValue");
    DeletePVar(playerid, "TargetID");
    DeletePVar(playerid, "TargetDBID");

    gPRequestID[playerid] = kRequest_InvalidID;

    return 1;
}
DIALOG:Vehicle_Help(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;
    return 1;
}
CMD:v(playerid, const params[]) {
    new vehicleid;
    vehicleid = GetPlayerVehicleID(playerid);
    new command[32];
    if (vehicleid == INVALID_VEHICLE_ID)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO ESTA EM UM VEICULO");

    if (sscanf(params, "s[*]", sizeof command, command))
        return Notification_Show(playerid, eNotificationKind_Error, "USE: /v [COMANDO] OU /v ajuda");


    if (strcmp(command, "trancar", true) == 0) {
        if (gVehicles[vehicleid][sVehicle_IsLocked])
            return Notification_Show(playerid, eNotificationKind_Error, "VEICULO JA ESTA TRANCADO");

        LockOrUnlockVehicle(playerid, vehicleid);
        return Notification_Show(playerid, eNotificationKind_Success, "VEICULO TRANCADO");
    }

    if (strcmp(command, "destrancar", true) == 0) {
        if (gVehicles[vehicleid][sVehicle_IsLocked])
            return Notification_Show(playerid, eNotificationKind_Error, "VEICULO JA ESTA DESTRANCADO");

        LockOrUnlockVehicle(playerid, vehicleid);
        return Notification_Show(playerid, eNotificationKind_Success, "VEICULO DESTRANCADO");
    }

    if (strcmp(command, "farol", true) == 0) {
        if (gVehicles[vehicleid][sVehicle_IsLightsOn]) {
            new engine, lights, alarm, doors, bonnet, boot, objective;
            lights = false;

            GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
            SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

            gVehicles[vehicleid][sVehicle_IsLightsOn] = false;

            return Notification_Show(playerid, eNotificationKind_Success, "FAROL DESLIGADO");
        }

        gVehicles[vehicleid][sVehicle_IsLightsOn] = true;

        new engine, lights, alarm, doors, bonnet, boot, objective;
        lights = true;

        GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
        SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    
        return Notification_Show(playerid, eNotificationKind_Success, "FAROL LIGADO");
    }
    if (strcmp(command, "portamalas", true) == 0) {
        if (gVehicles[vehicleid][sVehicle_IsTrunkOpen]) {
            new engine, lights, alarm, doors, bonnet, boot, objective;
            boot = false;

            GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
            SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

            gVehicles[vehicleid][sVehicle_IsTrunkOpen] = false;

            return Notification_Show(playerid, eNotificationKind_Success, "PORTA MALAS FECHADO");
        }
        gVehicles[vehicleid][sVehicle_IsTrunkOpen] = true;

        new engine, lights, alarm, doors, bonnet, boot, objective;
        boot = true;

        GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
        SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

        return Notification_Show(playerid, eNotificationKind_Success, "PORTA MALAS ABERTO");
    }
    if (strcmp(command, "capo", true) == 0) {
        if (gVehicles[vehicleid][sVehicle_IsBonnetOpen]) {
            new engine, lights, alarm, doors, bonnet, boot, objective;
            bonnet = false;

            GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
            SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

            gVehicles[vehicleid][sVehicle_IsBonnetOpen] = false;

            return Notification_Show(playerid, eNotificationKind_Success, "CAPO FECHADO");
        }
        gVehicles[vehicleid][sVehicle_IsBonnetOpen] = true;

        new engine, lights, alarm, doors, bonnet, boot, objective;
        bonnet = true;

        GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
        SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

        return Notification_Show(playerid, eNotificationKind_Success, "CAPO ABERTO");
    }

    if (strcmp(command, "ajuda", true) == 0) {
        static const BODY[] =                  \
            " \tAjuda\tComando [/V ajuda]\n"\
            "@\t{0086FF}/v trancar\t{B1B1B1}"\
            "@\t{0086FF}/v destrancar\t{B1B1B1}"\
            "@\t{0086FF}/v cinto\t{B1B1B1}"\
            "@\t{0086FF}/v farol\t{B1B1B1}"  \
            "@\t{0086FF}/v portamalas\t{B1B1B1}"\
            "@\t{0086FF}/v trunk\t{B1B1B1}"\
            "@\t{0086FF}/v capo\t{B1B1B1}"
        ;
        DialogShow(playerid, Vehicle_Help, DIALOG_STYLE_TABLIST_HEADERS, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Ajuda Veiculo", BODY, "Continuar", "Fechar");
    }

    return 1;
}
