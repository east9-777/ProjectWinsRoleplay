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

public OnPlayerCommandReceived(playerid, cmd[], params[], flags) {
    if (gPlayers[playerid][sPlayer_CharDBID] == kCharacter_InvalidDBID) {
        Notification_Show(playerid, eNotificationKind_Error, "NAO E POSSIVEL USAR COMANDOS ATE QUE VOCE FACA LOGIN NA SUA CONTA");
        return 0;
    }

    return 1;
}

public OnPlayerCommandPerformed(playerid, cmd[], params[], result, flags) {
    if (result == -1) {
        Notification_Show(playerid, eNotificationKind_Error, "O COMANDO %s NAO EXISTE", ToUpperCase(cmd));
        return 0;
    }

    return 1;
}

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
