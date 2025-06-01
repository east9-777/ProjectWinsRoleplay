/*---------------------------------------------------------------------------------------------
 *  File: House/Interaction.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static EnterOrLeaveHouse(playerid, houseID) {
    if (World_GetHouseIDFromWorldID(GetPlayerVirtualWorld(playerid)) != kHouse_InvalidID) {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        format(gHugeBuffer, kHugeBufferLength, "* %s saiu da casa.", gPlayers[playerid][sPlayer_CharName]);
        Chat_SendLocal(COLOUR_WINS, gHugeBuffer, x, y, z, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));

        return RemovePlayerFromHouse(playerid);
    }

    if (gPlayers[playerid][sPlayer_CharDBID] != gHouses[houseID][sHouse_CharacterDBID] && gHouses[houseID][sHouse_IsLocked])
        return Notification_Show(playerid, eNotificationKind_Error, "A CASA ESTA TRANCADA");

    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        format(gHugeBuffer, kHugeBufferLength, "* %s entrou na casa.", gPlayers[playerid][sPlayer_CharName]);
        Chat_SendLocal(COLOUR_WINS, gHugeBuffer, x, y, z, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
    }

    return PutPlayerInHouse(playerid, houseID);
}

static BuyHouse(playerid, houseID) {
    if (gPlayers[playerid][sPlayer_HouseID] != kHouse_InvalidID)
        Notification_Show(playerid, eNotificationKind_Error, "VOCE JA TEM UMA CASA NO SEU NOME");

    if (gPlayers[playerid][sPlayer_Money] < gHouses[houseID][sHouse_Price]) {
        PlayerPlaySound(playerid, 1055);
        Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DINHEIRO SUFICIENTE PARA COMPRAR A CASA");
    
        return;
    }

    GivePlayerMoney(playerid, -gHouses[houseID][sHouse_Price]);

    House_SetOwner(houseID, playerid);
    gPlayers[playerid][sPlayer_HouseID] = houseID;

    PlayerPlaySound(playerid, 1054);
    Notification_Show(playerid, eNotificationKind_Success, "CASA COMPRADA");
}

static LockOrUnlockHouse(playerid, houseID) {
    if (gHouses[houseID][sHouse_IsLocked]) {
        Notification_Show(playerid, eNotificationKind_Success, "CASA DESTRANCADA");
        gHouses[houseID][sHouse_IsLocked] = false;
    }
    else {
        Notification_Show(playerid, eNotificationKind_Success, "CASA TRANCADA");
        gHouses[houseID][sHouse_IsLocked] = true;
    }
}

House_OnPlayerApproachIntbl(playerid, vehicleid, houseID) {
    if (vehicleid != INVALID_VEHICLE_ID)
        return;

    if (World_GetHouseIDFromWorldID(GetPlayerVirtualWorld(playerid)) == kHouse_InvalidID)
        Interactable_AddToMenu(playerid, true, "Entrar casa", __addressof(EnterOrLeaveHouse), houseID);
    else
        Interactable_AddToMenu(playerid, true, "Sair casa", __addressof(EnterOrLeaveHouse), houseID);

    if (gHouses[houseID][sHouse_CharacterDBID] == gPlayers[playerid][sPlayer_CharDBID]) {
        if (gHouses[houseID][sHouse_IsLocked])
            Interactable_AddToMenu(playerid, true, "Destrancar casa", __addressof(LockOrUnlockHouse), houseID);
        else
            Interactable_AddToMenu(playerid, true, "Trancar casa", __addressof(LockOrUnlockHouse), houseID);
    }
    else if (gHouses[houseID][sHouse_CharacterDBID] == kCharacter_InvalidDBID) {
        Interactable_AddToMenu(playerid, true, "Comprar casa", __addressof(BuyHouse), houseID);
    }
}
