/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#if !defined FINAL
CMD:wins(playerid) {
    gPlayers[playerid][sPlayer_AdminLevel] = kAdminLevel_CEO;
    Notification_Show(playerid, eNotificationKind_Success, "VOCE RECEBEU O CARGO ADMINISTRATIVO DE FUNDADOR");

    return 1;
}
#endif

CMD:pegarposjk(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;
		
    new Float:XPosSlvJack, Float:YPosSlvJack, Float:ZPosSlvJack, Float:APosSlvJack;
    new InteriorSlvJack, WorldSlvJack;
    new stringMsgSlvJack[144];

    // Obtendo as informações do jogador
    GetPlayerPos(playerid, XPosSlvJack, YPosSlvJack, ZPosSlvJack);
    GetPlayerFacingAngle(playerid, APosSlvJack);
    
    InteriorSlvJack = GetPlayerInterior(playerid);
    WorldSlvJack = GetPlayerVirtualWorld(playerid);

    // Formatando a mensagem para o chat (fácil de copiar do log)
    format(stringMsgSlvJack, sizeof(stringMsgSlvJack), "{836FFF}[POS]: {FFFFFF}%f, %f, %f, %f (Int: %d | VW: %d)", 
        XPosSlvJack, YPosSlvJack, ZPosSlvJack, APosSlvJack, InteriorSlvJack, WorldSlvJack);
    
    SendClientMessage(playerid, -1, stringMsgSlvJack);

    // Imprime no console (Server Log) para facilitar o copiar/colar no script
    printf("POSIÇÃO SALVA: %f, %f, %f, %f // Int: %d, VW: %d", 
        XPosSlvJack, YPosSlvJack, ZPosSlvJack, APosSlvJack, InteriorSlvJack, WorldSlvJack);
    
    return 1;
}

CMD:irlocteste(playerid, params[])
{
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;
		
    new Float:tpX, Float:tpY, Float:tpZ, intIDk9;

    // Ajustado o sscanf para usar os novos nomes
    if (sscanf(params, "fffi", tpX, tpY, tpZ, intIDk9))
    {
        return SendClientMessage(playerid, -1, "USE: /irloca [X] [Y] [Z] [Interior]");
    }

    if (IsPlayerInAnyVehicle(playerid))
    {
        new vehid = GetPlayerVehicleID(playerid);
        SetVehiclePos(vehid, tpX, tpY, tpZ);
        LinkVehicleToInterior(vehid, intIDk9);
        SetPlayerInterior(playerid, intIDk9);
        
        //Se o carro sumir de vista, adicione SetVehicleVirtualWorld aqui também
    }
    else
    {
        SetPlayerPos(playerid, tpX, tpY, tpZ);
        SetPlayerInterior(playerid, intIDk9);
    }

    new msg[128];
    format(msg, sizeof(msg), "Teleportado para: %.2f, %.2f, %.2f (Interior: %d)", tpX, tpY, tpZ, intIDk9);
    SendClientMessage(playerid, 0x00FF00FF, msg);
    
    return 1;
}

CMD:ca(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    SendMessageToAdmins(COLOUR_WHITE, "[Chat Admin] %s {C70E39}%s{FFFFFF}: %s", Admin_GetLevelName(gPlayers[playerid][sPlayer_AdminLevel]), gPlayers[playerid][sPlayer_Name], params);

    return 1;
}

CMD:aa(playerid) {
    if (gPlayers[playerid][sPlayer_AdminLevel] < 1)
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM PERMISSAO");

    AdminHelp_Show(playerid);

    return 1;
}

CMD:fly(playerid) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    Player_ToggleFly(playerid, !Player_IsFlying(playerid));

    return 1;
}

CMD:ls(playerid) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new vehicleid = GetPlayerVehicleID(playerid);

    if (vehicleid != 0) {
        SetVehicleVirtualWorld(vehicleid, 0);

        SetVehiclePos(vehicleid, 1165.252, -1489.292, 22.755);
        SetVehicleZAngle(vehicleid, 86.671);
    }
    else {
        SetPlayerPos(playerid, 1165.252, -1489.292, 22.755);
        SetPlayerFacingAngle(playerid, 86.671);
    }

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    return 1;
}

CMD:lv(playerid) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new vehicleid = GetPlayerVehicleID(playerid);

    if (vehicleid != 0) {
        SetVehicleVirtualWorld(vehicleid, 0);

        SetVehiclePos(vehicleid, 2029.609, 1007.957, 10.820);
        SetVehicleZAngle(vehicleid, 272.317);
    }
    else {
        SetPlayerPos(playerid, 2029.609, 1007.957, 10.820);
        SetPlayerFacingAngle(playerid, 272.317);
    }

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    return 1;
}

CMD:sf(playerid) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new vehicleid = GetPlayerVehicleID(playerid);

    if (vehicleid != 0) {
        SetVehicleVirtualWorld(vehicleid, 0);

        SetVehiclePos(vehicleid, -1707.742, 1336.140, 7.175);
        SetVehicleZAngle(vehicleid, 134.018);
    }
    else {
        SetPlayerPos(playerid, -1707.742, 1336.140, 7.175);
        SetPlayerFacingAngle(playerid, 134.018);
    }

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    return 1;
}

CMD:limparchat(playerid) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    ClearChatForAll();

    return 1;
}

CMD:kick(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /kick [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);
    Kick(targetid);

    return 1;
}

CMD:silenciar(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /silenciar [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    gPlayers[playerid][sPlayer_IsSilenced] = true;

    return Notification_Show(playerid, eNotificationKind_Success, "JOGADOR SILENCIADO");
}

CMD:dessilenciar(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /dessilenciar [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    gPlayers[playerid][sPlayer_IsSilenced] = false;

    return Notification_Show(playerid, eNotificationKind_Success, "JOGADOR DESSILENCIADO");
}

CMD:ir(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /ir [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    new Float:x, Float:y, Float:z;
    GetPlayerPos(targetid, x, y, z);
    SetPlayerPos(playerid, x, y, z);

    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(targetid));
    SetPlayerInterior(playerid, GetPlayerInterior(targetid));

    return 1;
}

CMD:trazer(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /trazer [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    SetPlayerPos(targetid, x, y, z);

    SetPlayerVirtualWorld(targetid, GetPlayerVirtualWorld(playerid));
    SetPlayerInterior(targetid, GetPlayerInterior(playerid));

    return 1;
}

CMD:congelar(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /congelar [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    TogglePlayerControllable(playerid, false);
    Notification_Show(playerid, eNotificationKind_Success, "JOGADOR CONGELADO");

    return 1;
}

CMD:descongelar(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /descongelar [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    TogglePlayerControllable(playerid, true);
    Notification_Show(playerid, eNotificationKind_Success, "JOGADOR DESCONGELADO");

    return 1;
}

CMD:jetpack(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USEJETPACK);

    return 1;
}

CMD:cv(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    new vehicleModel;

    if (sscanf(params, "K<vehicle>(0)", vehicleModel))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /cv [Nome/ID]");

    if (vehicleModel == 0)
        return Notification_Show(playerid, eNotificationKind_Error, "MODELO DE VEICULO INVALIDO");

    new Float:x, Float:y, Float:z, Float:rz;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, rz);

    new vehicleid = Vehicle_CreateTemp(
        vehicleModel,
        x, y, z, rz,
        random(256), random(256),
        playerid,
        kVehicleFlag_DestroyOnExit
    );

    PutPlayerInVehicle(playerid, vehicleid, 0);

    return 1;
}

CMD:tv(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /tv [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    new worldid = GetPlayerVirtualWorld(targetid);
    new interiorid = GetPlayerInterior(targetid);
    new vehicleid = GetPlayerVehicleID(targetid);

    if (GetPlayerVirtualWorld(playerid) != worldid)
        SetPlayerVirtualWorld(playerid, worldid);

    if (GetPlayerInterior(playerid) != interiorid)
        SetPlayerInterior(playerid, interiorid);

    TogglePlayerSpectating(playerid, true);
    PlayerSpectatePlayer(playerid, targetid);

    if (GetPlayerVehicleID(playerid) != vehicleid)
        PlayerSpectateVehicle(playerid, vehicleid);

    new Float:x, Float:y, Float:z, Float:rotZ;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, rotZ);

    SetPVarFloat(playerid, "x", x);
    SetPVarFloat(playerid, "y", y);
    SetPVarFloat(playerid, "z", z);

    return 1;
}

CMD:tvoff(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    TogglePlayerSpectating(playerid, false);

    SetPlayerPos(
        playerid,
        GetPVarFloat(playerid, "x"),
        GetPVarFloat(playerid, "y"),
        GetPVarFloat(playerid, "z")
    );

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    return 1;
}

CMD:reparar(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /reparar [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);

    new vehicleid = GetPlayerVehicleID(targetid);

    if (vehicleid == 0)
        return Notification_Show(playerid, eNotificationKind_Error, "O JOGADOR NAO ESTA EM UM VEICULO");

    RepairVehicle(vehicleid);

    return 1;
}

CMD:adminan(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new message[113];

    if (sscanf(params, "s[*]", sizeof message, message))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /adminan [Mensagem]");

    SendClientMessageToAll(-1, "{FFA500}[Administração] {FFFFFF}%s", message);

    return 1;
}

CMD:matar(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new targetid;

    if (sscanf(params, "r", targetid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /matar [Nome/ID]");

    CHECK_TARGET_ID(playerid, targetid);
    SetPlayerHealth(targetid, 0.0);

    return 1;
}

CMD:clima(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new weatherid;

    if (sscanf(params, "i", weatherid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /clima [Id]");

    if (weatherid < 0 || weatherid > 20)
        return Notification_Show(playerid, eNotificationKind_Error, "ID DE CLIMA INVALIDO");

    SetWeather(weatherid);

    return 1;
}

CMD:hora(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new hour;

    if (sscanf(params, "i", hour))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /hora [Hora]");

    SetWorldTime(hour % 24);

    return 1;
}

CMD:vida(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new targetid, health;

    if (sscanf(params, "ri", targetid, health))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /vida [Nome/ID] [Quantidade]");

    CHECK_TARGET_ID(playerid, targetid);

    SetPlayerHealth(targetid, float(health));
    PlayerHud_UpdateHealthAndArmour(playerid);

    return 1;
}

CMD:colete(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new targetid, armour;

    if (sscanf(params, "ri", targetid, armour))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /colete [Nome/ID] [Quantidade]");

    CHECK_TARGET_ID(playerid, targetid);

    SetPlayerArmour(targetid, float(armour));
    PlayerHud_UpdateHealthAndArmour(playerid);

    return 1;
}

CMD:fome(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new targetid, amount;

    if (sscanf(params, "ri", targetid, amount))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /fome [Nome/ID] [Valor]");

    CHECK_TARGET_ID(playerid, targetid);

    PlayerStats_SetHungerAndThirst(
        playerid,
        amount,
        gPlayers[playerid][sPlayer_Thirst]
    );

    return 1;
}

CMD:sede(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Cordinator))
        return 1;

    new targetid, amount;

    if (sscanf(params, "ri", targetid, amount))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /sede [Nome/ID] [Valor]");

    CHECK_TARGET_ID(playerid, targetid);

    PlayerStats_SetHungerAndThirst(
        playerid,
        gPlayers[playerid][sPlayer_Hunger],
        amount
    );

    return 1;
}

CMD:skin(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Supervisor))
        return 1;

    new targetid, skinid;

    if (sscanf(params, "ri", targetid, skinid))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /skin [Nome/ID] [SKIN]");

    CHECK_TARGET_ID(playerid, targetid);

    SetPlayerSkin(targetid, skinid);
    gPlayers[targetid][sPlayer_Skin] = skinid;

    return 1;
}

CMD:dardinheiro(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid, amount;

    if (sscanf(params, "ri", targetid, amount))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /dardinheiro [Nome/ID] [Quantidade]");

    CHECK_TARGET_ID(playerid, targetid);

    GivePlayerMoney(targetid, amount);

    return 1;
}

CMD:daradmin(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid, level;

    if (sscanf(params, "ri", targetid, level))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /daradmin [Nome/ID] [Nivel (1 - 4)]");

    CHECK_TARGET_ID(playerid, targetid);

    if (level < 1 || level >= gPlayers[playerid][sPlayer_AdminLevel])
        return Notification_Show(playerid, eNotificationKind_Error, "NIVEL INVALIDO");

    gPlayers[targetid][sPlayer_AdminLevel] = level;

    Notification_Show(
        targetid,
        eNotificationKind_Success,
        "VOCE RECEBEU O CARGO ADMINISTRATIVO DE %s",
        Admin_GetLevelName(level)
    );

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Players SET AdminLevel=%d WHERE ID=%d;", level, gPlayers[targetid][sPlayer_DBID]);
    mysql_tquery(gDBHandle, gQuery);

    return 1;
}

CMD:kickall(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    foreach (new i : Player) {
        if (i == playerid)
            continue;

        Kick(i);
    }

    return 1;
}

CMD:trancarsv(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new password[32];

    if (sscanf(params, "s[*]", sizeof password, password))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /trancarsv [Senha]");

    SendRconCommand(va_return("password %s", password));
    Notification_Show(playerid, eNotificationKind_Success, "SERVIDOR TRANCADO");

    return 1;
}

CMD:destrancarsv(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    SendRconCommand("password 0");
    Notification_Show(playerid, eNotificationKind_Success, "SERVIDOR DESTRANCADO");

    return 1;
}

CMD:serveroff(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    CallLocalFunction("SaveAllWithBenchmark");
    SendRconCommand("exit");

    return 1;
}

CMD:saveall(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    CallLocalFunction("SaveAllWithBenchmark");

    return 1;
}

CMD:dardiamantes(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new targetid, amount;

    if (sscanf(params, "ri", targetid, amount))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /dardiamantes [Nome/ID] [Quantidade]");

    CHECK_TARGET_ID(playerid, targetid);
    Player_GiveDiamonds(targetid, amount);

    return 1;
}

CMD:darxp(playerid, const params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid, amount;

    if (sscanf(params, "ri", targetid, amount))
        return SendClientMessage(playerid, COLOUR_ERROR, "[ERRO]{FFFFFF} Use: /darxp [Nome/ID] [Quantidade]");

    CHECK_TARGET_ID(playerid, targetid);

    Player_GiveXP(playerid, amount);

    return 1;
}
