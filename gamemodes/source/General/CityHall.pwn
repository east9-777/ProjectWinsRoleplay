
/*---------------------------------------------------------------------------------------------
 *  File: General/CityHall.pwn
 *  Created at: 01/06/2025 19:14
 *
 *  Code Copyright © Fabricio Nascimento <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static Interaction_EnterExit(playerid, doorID) {
    switch (doorID) {
        case 0: {
            SetPlayerVirtualWorld(playerid, 1);
            SetPlayerPos(playerid, 1471.6448, -1799.1853, 882.8870);
            SetPlayerFacingAngle(playerid, 89.0836);
            SetCameraBehindPlayer(playerid);
        }

        case 1: {
            SetPlayerVirtualWorld(playerid, 0);
            SetPlayerPos(playerid, 1481.0471, -1772.3131, 18.7958);
        }

        case 2: {
            SetPlayerPos(playerid, 1465.5842, -1785.0044, 882.8870);
            SetPlayerFacingAngle(playerid, 360.0);
            SetCameraBehindPlayer(playerid);
        }

        case 3: {
            SetPlayerPos(playerid, 1465.5341, -1808.2484, 882.8870);
            SetPlayerFacingAngle(playerid, 0.0);
            SetCameraBehindPlayer(playerid);
        }

        case 4: {
            SetPlayerPos(playerid, 1465.5952, -1830.3022, 882.8870);
            SetPlayerFacingAngle(playerid, 180.0);
            SetCameraBehindPlayer(playerid);
        }

        case 5: {
            SetPlayerPos(playerid, 1465.6584, -1772.2017, 882.8870);
            SetPlayerFacingAngle(playerid, 180.0);
            SetCameraBehindPlayer(playerid);
        }
    }
}

static OnPlayerApproachEnterExit(playerid, vehicleid, doorID) {
    if (vehicleid != INVALID_VEHICLE_ID) 
        return 1;
    
    static const kDoorsName[][] = {
        "Entrar prefeitura",
        "Sair prefeitura",
        "Entrar #1",
        "Sair #1",
        "Entrar #1.1",
        "Sair #1.1"
    };

    Interactable_AddToMenu(playerid, true, kDoorsName[doorID], __addressof(Interaction_EnterExit), doorID);

    return 1;
}

hook OnGameModeInit() {
    Interactable_Register(
        __addressof(OnPlayerApproachEnterExit),
        STREAMER_TYPE_PICKUP,
        CreateDynamicPickup(kEnExMarkerModel, 1, 1481.0471, -1772.3131, 18.7958, 0),
        0
    );

    Interactable_Register(
        __addressof(OnPlayerApproachEnterExit),
        STREAMER_TYPE_PICKUP,
        CreateDynamicPickup(kEnExMarkerModel, 1, 1472.7590, -1799.1744, 882.8870, 1),
        1
    );

    Interactable_Register(
        __addressof(OnPlayerApproachEnterExit),
        STREAMER_TYPE_PICKUP,
        CreateDynamicPickup(kEnExMarkerModel, 1, 1465.6720, -1809.3610, 882.8870, 1),
        2
    );

    Interactable_Register(
        __addressof(OnPlayerApproachEnterExit),
        STREAMER_TYPE_PICKUP,
        CreateDynamicPickup(kEnExMarkerModel, 1, 1465.5962, -1786.0646, 882.8870, 1),
        3
    );

    Interactable_Register(
        __addressof(OnPlayerApproachEnterExit),
        STREAMER_TYPE_PICKUP,
        CreateDynamicPickup(kEnExMarkerModel, 1, 1465.6428, -1771.0946, 882.8870, 1),
        4
    );

    Interactable_Register(
        __addressof(OnPlayerApproachEnterExit),
        STREAMER_TYPE_PICKUP,
        CreateDynamicPickup(kEnExMarkerModel, 1, 1465.6525, -1829.1571, 882.8870, 1),
        5
    );

    return 1;
}

static IssueDocument(playerid, documentType) {
    switch (documentType) {
        case 0: {
            gPlayers[playerid][sPlayer_HasRG] = true;
            Notification_Show(playerid, eNotificationKind_Success, "VOCE CRIOU SEU RG COM SUCESSO");
        }

        case 1: {
            gPlayers[playerid][sPlayer_HasCNH] = true;
            Notification_Show(playerid, eNotificationKind_Success, "VOCE CRIOU SUA CNH COM SUCESSO");
        }

        default:
            return;
    }

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Characters SET HasRG=%d, HasCNH=%d WHERE ID=%d", gPlayers[playerid][sPlayer_HasRG], gPlayers[playerid][sPlayer_HasCNH], gPlayers[playerid][sPlayer_CharDBID]);
    mysql_tquery(gDBHandle, gQuery);
}

static IssueDocumentProgress(playerid, percent, documentType) {
    if (percent < 100)
        return 1;

    IssueDocument(playerid, documentType);
    
    return 1;
}

DIALOG:CityHall_Menu(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;
    
    if (listitem == 0) {
        if (gPlayers[playerid][sPlayer_HasRG])
            return Notification_Show(playerid, eNotificationKind_Error, "VOCE JA TEM RG");

        GenericProgressBar_Create(playerid, "Emitindo RG...", 5000, __addressof(IssueDocumentProgress), 0);
    }
    else {
        if (gPlayers[playerid][sPlayer_HasCNH])
            return Notification_Show(playerid, eNotificationKind_Error, "VOCE JA TEM CNH");

        GenericProgressBar_Create(playerid, "Emitindo CNH...", 5000, __addressof(IssueDocumentProgress), 1);
    }

    return 1;
}

CMD:prefeitura(playerid) {
    static const kDialogBody[] =    \
        "[1]\t{0086FF}Emitir RG\n"  \
        "[2]\t{0086FF}Emitir CNH"
    ;

    // TODO:
    SendClientMessage(playerid, COLOUR_INFO, "TODO: Use a pickup instead this command.");

    DialogShow(playerid, CityHall_Menu, DIALOG_STYLE_LIST, 2, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Prefeitura", kDialogBody, "Selecionar", "Cancelar");

    return 1;
}
