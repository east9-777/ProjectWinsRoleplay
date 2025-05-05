/*---------------------------------------------------------------------------------------------
 *  File: House/Commands.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

CMD:criarcasa(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new interiorID;
    new price;

    if (sscanf(params, "ii", interiorID, price))
        return Notification_Show(playerid, eNotificationKind_Error, "USE: /CRIARCASA [INTERIOR] [PRECO]");

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    new houseID = House_Create(interiorID, price, x, y, z);

    if (houseID == kHouse_InvalidID)
        return Notification_Show(playerid, eNotificationKind_Error, "O SERVIDOR ATINGIU O LIMITE MAXIMO DE CASAS");

    return Notification_Show(playerid, eNotificationKind_Success, "CASA CRIADA COM EXITO");
}

CMD:delcasa(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    new houseID;

    if (sscanf(params, "i", houseID))
        return SendClientMessage(playerid, COLOUR_ERROR, "Use: /delcasa [ID]");

    if (houseID < 0 || houseID >= kHouse_Max || !gHouses[houseID][sHouseData_Exists])
        return Notification_Show(playerid, eNotificationKind_Error, "ID INVALIDO");

    House_Destroy(houseID);

    return Notification_Show(playerid, eNotificationKind_Success, "CASA DELETADA");
}
