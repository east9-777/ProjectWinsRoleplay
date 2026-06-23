
/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Fabricio Nascimento <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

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
