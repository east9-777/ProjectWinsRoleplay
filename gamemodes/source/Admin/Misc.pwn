/*---------------------------------------------------------------------------------------------
 *  File: Admin/Misc.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

stock SendMessageToAdmins(colour, const fmat[], ...) {
    if (YSI_CheckNumargs__(2)) {
        foreach (new i : Player) {
            if (Player_GetAdminLevel(i) < 1)
                continue;

            SendClientMessage(i, colour, fmat);
        }

        return 1;
    }

    format(gHugeBuffer, kHugeBufferLength, fmat, ___(2));

    foreach (new i : Player) {
        if (Player_GetAdminLevel(i) < 1)
            continue;

        SendClientMessage(i, colour, gHugeBuffer);
    }

    return 1;
}

static const PAGES[5][] = {
    "Comando\tDescrição\tParâmetros\n"                                                                      \
    "ca\t{0086FF}Chat administrativo\t{B1B1B1}[Mensagem]\n"                                                 \
    "aa\t{0086FF}Ajuda admin\t \n"                                                                          \
    "ls\t{0086FF}Teleporta para Los Santos\t \n"                                                            \
    "lv\t{0086FF}Teleporta para Las Venturas\t \n"                                                          \
    "sf\t{0086FF}Teleporta para San Fierro\t \n"                                                            \
    "kick\t{0086FF}Expulsa um jogador do servidor\t{B1B1B1}[Nome/ID]\n"                                     \
    "silenciar\t{0086FF}Silencia um jogador\t{B1B1B1}[Nome/ID]\n"                                           \
    "dessilenciar\t{0086FF}Retira o silencio de um jogador\t{B1B1B1}[Nome/ID]\n"                            \
    "ir\t{0086FF}Teleporta para o local do jogador\t{B1B1B1}[Nome/ID]\n"                                    \
    "trazer\t{0086FF}Traz o jogador para onde voce esta\t{B1B1B1}[Nome/ID]\n"                               \
    "congelar\t{0086FF}Congela um jogador\t{B1B1B1}[Nome/ID]\n"                                             \
    "descongelar\t{0086FF}Descongela um jogador\t{B1B1B1}[Nome/ID]\n"                                       \
    "jetpack\t{0086FF}Pega um jetpack\t \n"                                                                 \
    "cv\t{0086FF}Cria um veiculo\t{B1B1B1}[Nome/ID do Veiculo]",

    "Comando\tDescrição\tParâmetros\n"                                                                      \
    "limparchat\t{0086FF}Limpa o chat do servidor\t \n"                                                     \
    "tv\t{0086FF}Entra em modo espectador para observar o jogador\t{B1B1B1}[Nome/ID]\n"                     \
    "tvoff\t{0086FF}Para de observar o jogador\t \n"                                                        \
    "reparar\t{0086FF}Repara o veiculo de um jogador\t{B1B1B1}[Nome/ID]\n"                                  \
    "adminan\t{0086FF}Envia uma mensagem administrativa para todos\t{B1B1B1}[Mensagem]\n"                   \
    "matar\t{0086FF}Mata um jogador\t{B1B1B1}[Nome/ID]\n"                                                   \
    "clima\t{0086FF}Altera o clima do servidor\t{B1B1B1}[ID do Clima]\n"                                    \
    "hora\t{0086FF}Altera a hora do servidor\t{B1B1B1}[Hora]\n"                                             \
    "vida\t{0086FF}Define a vida de um jogador\t{B1B1B1}[Nome/ID] [Quantidade]\n"                           \
    "colete\t{0086FF}Define o colete de um jogador\t{B1B1B1}[Nome/ID] [Quantidade]",

    "Comando\tDescrição\tParâmetros\n",

    "Comando\tDescrição\tParâmetros\n"                                                                      \
    "daradmin\t{0086FF}Da um cargo admin para um jogador\t{B1B1B1}[Nome/ID] [Cargo]\n"                      \
    "kickall\t{0086FF}Expulsa todos os jogadores\t \n"                                                      \
    "trancarsv\t{0086FF}Tranca o servidor\t{B1B1B1}[Senha]\n"                                               \
    "destrancarsv\t{0086FF}Destranca o servidor\t \n"                                                       \
    "serveroff\t{0086FF}Desliga o servidor\t ",

    "Comando\tDescrição\tParâmetros\n"                                                                      \
    "skin\t{0086FF}Altera a skin do jogador\t{B1B1B1}[Nome/ID] [Skin]\n"                                    \
    "dardinheiro\t{0086FF}Da dinheiro para um jogador\t{B1B1B1}[Nome/ID] [Quantidade]\n"                    \
    "darveiculo\t{0086FF}Da um veiculo para o jogador\t{B1B1B1}[Nome/ID] [Nome/ID do Veiculo]\n"            \
    "darskin\t{0086FF}Da uma skin para o jogador\t{B1B1B1}[Nome/ID] [ID da Skin]\n"                         \
    "dararma\t{0086FF}Da uma arma para o jogador\t{B1B1B1}[Nome/ID] [Nome/ID da Arma] [Quantiade]\n"        \
    "darmovel\t{0086FF}Da um movel para o jogador\t{B1B1B1}[Nome/ID] [ID do Movel]\n"                       \
    "criarcasa\t{0086FF}Cria uma nova casa\t{B1B1B1}[Interior] [Preco]\n"                                   \
    "delcasa\t{0086FF}Deleta uma casa\t{B1B1B1}[ID da Casa]\n"                                              \
    "criargaragem\t{0086FF}Cria uma garagem\t{B1B1B1}...\n"                                                 \
    "delgaragem\t{0086FF}Deleta uma garagem\t{B1B1B1}[ID da Garagem]\n"                                     \
    "dardiamantes\t{0086FF}Da diamantes para um jogador\t{B1B1B1}[Nome/ID] [Quantidade]\n"                  \
    "darxp\t{0086FF}Da XP para um jogador\t{B1B1B1}[Nome/ID] [Quantidade]\n"                                \
    "criarorg\t{0086FF}Abre o menu de criação da organização\t \n"                                          \
    "saveall\t{0086FF}Salva todos os dados do servidor\t "
};

DIALOG:AdminHelp_Page(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    AdminHelp_Show(playerid);

    return 1;
}

DIALOG:AdminHelp_SelectPage(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    DialogShow(playerid, AdminHelp_Page, DIALOG_STYLE_TABLIST_HEADERS, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Ajuda Admin", PAGES[listitem], "Voltar", "Fechar");

    return 1;
}

AdminHelp_Show(playerid) {
    static const BODY[] =                                                                                        \
        " \tCargo\tFunção\n"                                                                                     \
        "@\t{0086FF}Moderador\t{B1B1B1}Ajuda jogadores com duvidas ou bugs\n"                                    \
        "@\t{0086FF}Administrador\t{B1B1B1}Gerencia aspectos administrativos e toma decisoes sobre punicoes\n"   \
        "@\t{0086FF}Supervisor\t{B1B1B1}Supervisiona a equipe e a execucao de tarefas\n"                         \
        "@\t{0086FF}Diretor\t{B1B1B1}Responsavel por gerenciar e garantir a estabilidade do servidor\n"          \
        "@\t{0086FF}CEO\t{B1B1B1}Lider maximo, responsavel por todas as decisoes e direcao do servidor"
    ;

    DialogShow(playerid, AdminHelp_SelectPage, DIALOG_STYLE_TABLIST_HEADERS, sizeof PAGES, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Ajuda Admin", BODY, "Selecionar", "Fechar");
}

DIALOG:Admin_Teleport(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new vehicleid = GetPlayerVehicleID(playerid);

    if (vehicleid != 0) {
        SetVehiclePos(
            vehicleid,
            GetPVarFloat(playerid, "x"),
            GetPVarFloat(playerid, "y"),
            GetPVarFloat(playerid, "z")
        );
    }
    else {
        SetPlayerPos(
            playerid,
            GetPVarFloat(playerid, "x"),
            GetPVarFloat(playerid, "y"),
            GetPVarFloat(playerid, "z")
        );
    }

    return 1;
}

hook OnPlayerClickMap(playerid, Float:fX, Float:fY, Float:fZ) {
    if (!gPlayers[playerid][sPlayer_IsInAdminMode])
        return 1;

    SetPVarFloat(playerid, "x", fX);
    SetPVarFloat(playerid, "y", fY);
    SetPVarFloat(playerid, "z", fZ);

    DialogShow(playerid, Admin_Teleport, DIALOG_STYLE_MSGBOX, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Teleporte", "Voce deseja se teletransportar para a posicao marcada no mapa?", "Sim", "Nao");

    return 1;
}
