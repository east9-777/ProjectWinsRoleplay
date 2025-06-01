/*---------------------------------------------------------------------------------------------
 *  File: General/CityHall.pwn
 *  Created at: 01/06/2025 19:14
 *
 *  Code Copyright © Switch Developer <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>



static InteractionCityHall(playerid, bool:enter) {
    if (enter) {
        SetPlayerInterior(playerid, 18);
        SetPlayerPos(playerid, 1727.28,-1642.94,20.22);
    }
    else {
        SetPlayerInterior(playerid, 0);
        SetPlayerPos(playerid, 1481.0471,-1772.3131,18.7958);
    }
}

static OnPlayerApproachIntbl(playerid, vehicleid, bool:enter) {
    if (vehicleid != INVALID_VEHICLE_ID) 
        return 1;
    
    if (enter)
        Interactable_AddToMenu(playerid, true, "Entrar Prefeitura", __addressof(InteractionCityHall), true);
    else
        Interactable_AddToMenu(playerid, true, "Sair Prefeitura", __addressof(InteractionCityHall), false);

    return 1;
}

hook OnGameModeInit() {
    format(gHugeBuffer, kHugeBufferLength, "{0086FF}Clique {FFFFFF}'Y' {0086FF}Para Entrar na Prefeitura");
    new enterLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1481.0471, -1772.3131, 18.7958, 15.0, .worldid = 0);

    format(gHugeBuffer, kHugeBufferLength, "{0086FF}Clique {FFFFFF}'Y' {0086FF}Para Sair da Prefeitura");
    new leaveLabel = CreateDynamic3DTextLabel(gHugeBuffer, 0xFFFFFFFF, 1727.28, -1642.94, 20.22, 15.0, .worldid = 0);

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, enterLabel, true);
    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, leaveLabel, false);
    
    return 1;
}

static DocumentRegisterProgress(playerid, percent, rg) {
    if (percent < 100)
        return 1;
    
    if (rg) {
        gPlayers[playerid][sPlayer_HasRG] = true;
        Notification_Show(playerid, eNotificationKind_Success, "VOCE CRIOU SEU RG COM SUCESSO");
    }
    else {
        gPlayers[playerid][sPlayer_HasCNH] = true;
        Notification_Show(playerid, eNotificationKind_Success, "VOCE CRIOU SUA CNH COM SUCESSO");
    }
    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Players SET hasRG=%d, HasCNH=%d WHERE ID=%d;", gPlayers[playerid][sPlayer_HasRG], gPlayers[playerid][sPlayer_HasCNH], gPlayers[playerid][sPlayer_DBID]);
    mysql_tquery(gDBHandle, gQuery);
    return 1;
}

DIALOG:CityHall_Main(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;
    
    if (listitem == 0) {
        if (gPlayers[playerid][sPlayer_HasRG])
            return SendClientMessage(playerid, COLOUR_ERROR, "VOCE JA TEM RG");

        GenericProgressBar_Create(playerid, "Emitindo RG...", 5000, __addressof(DocumentRegisterProgress), 0);
    } else if (listitem == 1) {
        if (gPlayers[playerid][sPlayer_HasCNH])
            return SendClientMessage(playerid, COLOUR_ERROR, "VOCE JA TEM CNH");

        GenericProgressBar_Create(playerid, "Emitindo CNH...", 5000, __addressof(DocumentRegisterProgress), 1);
    }
    return 0;
}

CMD:prefeitura(playerid) {
    static const kDialogBody[] =           \
        "1. {0086FF}Criar RG\n"          \
        "2. {0086FF}Criar CNH"
    ;
    DialogShow(playerid, CityHall_Main, DIALOG_STYLE_LIST, 2, COLOUR_WINS_CODE "Wins Roleplay {FFFFFF}- Menu", kDialogBody, "Selecionar", "Voltar");
    return 1;
}
