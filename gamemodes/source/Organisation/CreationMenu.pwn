/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gPrototype[sOrganisation];
static bool:gIsSpawnLocationSelected;
static bool:gIsMenuLocationSelected;
static bool:gIsChestLocationSelected;
static bool:gIsTableLocationSelected;
static bool:gIsUniformLocationSelected;
static bool:gIsVehMenuLocationSelected;
static bool:gIsVehSpawnLocationSelected;
static bool:gIsTimeClockLocationSelected;
static bool:gIsColourSelected;
static bool:gIsVehicleModelsDefined;
static Float:gChestLocation[4];
static gPlayerID = INVALID_PLAYER_ID;

static Menu_ShowKindSelector(playerid);
static Menu_ShowMainMenu(playerid);

hook OnPlayerLoginDisconnect(playerid) {
    if (playerid == gPlayerID)
        gPlayerID = INVALID_PLAYER_ID;

    return 1;
}

static ResetPrototype() {
    gPrototype[sOrganisation_Name][0] = EOS;
    gPrototype[sOrganisation_MaxMembersCount] = 32;
    gPrototype[sOrganisation_Price] = 25;
    gPrototype[sOrganisation_ExpireDuration] = Days:30;
    gPrototype[sOrganisation_Tasks] = 0;

    gIsSpawnLocationSelected = false;
    gIsMenuLocationSelected = false;
    gIsChestLocationSelected = false;
    gIsTableLocationSelected = false;
    gIsUniformLocationSelected = false;
    gIsVehMenuLocationSelected = false;
    gIsVehSpawnLocationSelected = false;
    gIsTimeClockLocationSelected = false;
    gIsColourSelected = false;
    gIsVehicleModelsDefined = false;
}

CMD:criarorg(playerid) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_CEO))
        return 1;

    if (Pool_IsFull(gOrganisationsPool))
        return Notification_Show(playerid, eNotificationKind_Error, "O SERVIDOR ATINGIU O LIMITE DE ORGANIZACOES");

    if (gPlayerID == INVALID_PLAYER_ID) {
        gPlayerID = playerid;
        ResetPrototype();
        return Menu_ShowKindSelector(playerid);
    }
    else if (gPlayerID != playerid) {
        return Notification_Show(playerid, eNotificationKind_Error, "UM JOGADOR JA ESTA CRIANDO UMA ORGANIZACAO, AGUARDE ELE TERMINAR");
    }

    return Menu_ShowMainMenu(playerid);
}

/// Returns true if the prototype data is valid.
static bool:CheckPrototype() {
    if (gPrototype[sOrganisation_Name][0] == EOS)
        return false;

    if (gPrototype[sOrganisation_MaxMembersCount] == 0)
        return false;

    if (gPrototype[sOrganisation_Price] == 0)
        return false;

    if (gPrototype[sOrganisation_ExpireDuration] == Days:0)
        return false;

    if (!gIsSpawnLocationSelected || !gIsMenuLocationSelected || !gIsChestLocationSelected || !gIsColourSelected)
        return false;

    if (OrganisationKind_IsCriminal(gPrototype[sOrganisation_Kind])) {
        if (!gIsTableLocationSelected)
            return false;
    }
    else {
        if (!gIsUniformLocationSelected || !gIsVehMenuLocationSelected || !gIsVehSpawnLocationSelected || !gIsTimeClockLocationSelected || !gIsVehicleModelsDefined)
            return false;
    }

    return true;
}

static CreateOrganisation(playerid) {
    if (!CheckPrototype()) {
        Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO COMPLETOU TODOS OS CAMPOS");
        return Menu_ShowMainMenu(playerid);
    }

    new chestID = Chest_Create(eChestOwnerKind_None, 0, 964, gChestLocation[0], gChestLocation[1], gChestLocation[2] - 0.5, gChestLocation[3]);

    if (chestID == kChest_InvalidID) {
        Notification_Show(playerid, eNotificationKind_Error, "O SERVIDOR ATINGIU O LIMITE DE BAUS");
        return Menu_ShowMainMenu(playerid);
    }

    gPrototype[sOrganisation_ChestID] = chestID;

    new orgID = Organisation_Create(gPrototype);

    if (orgID == kOrganisation_InvalidID) {
        Chest_Destroy(chestID);
        Notification_Show(playerid, eNotificationKind_Error, "ACONTECEU UM ERRO INTERNO");
        return Menu_ShowMainMenu(playerid);
    }

    Chest_SetOwner(chestID, eChestOwnerKind_Organisation, orgID);

    gPlayerID = INVALID_PLAYER_ID;
    Notification_Show(playerid, eNotificationKind_Success, "ORGANIZACAO CRIADA COM SUCESSO");

    return 1;
}

DIALOG:OrgCreationMenu_SelectKind(playerid, response, listitem, inputtext[]) {
    if (!response) {
        gPlayerID = INVALID_PLAYER_ID;
        return 1;
    }

    gPrototype[sOrganisation_Kind] = listitem;
    Menu_ShowMainMenu(playerid);

    return 1;
}

DIALOG:OrgCreationMenu_DefineName(playerid, response, listitem, inputtext[]) {
    if (!response)
        return Menu_ShowMainMenu(playerid);

    new nameLength = strlen(inputtext);

    if (nameLength < 2 || nameLength > kOrganisation_MaxNameLen) {
        Notification_Show(playerid, eNotificationKind_Error, "O NOME DEVE TER ENTRE 2 E %d CARACTERES", kOrganisation_MaxNameLen);
        return Menu_ShowMainMenu(playerid);
    }

    strcopy(gPrototype[sOrganisation_Name], inputtext);

    return Menu_ShowMainMenu(playerid);
}

DIALOG:OrgCreationMenu_DefineMaxMembers(playerid, response, listitem, inputtext[]) {
    if (!response)
        return Menu_ShowMainMenu(playerid);

    new maxMembersCount;

    if (sscanf(inputtext, "i", maxMembersCount)) {
        Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");
        return Menu_ShowMainMenu(playerid);
    }

    if (maxMembersCount < 1 || maxMembersCount > kOrganisation_MaxMembers) {
        Notification_Show(playerid, eNotificationKind_Error, "A QUANTIDADE DEVE ESTAR ENTRE 1 E %d", kOrganisation_MaxMembers);
        return Menu_ShowMainMenu(playerid);
    }

    gPrototype[sOrganisation_MaxMembersCount] = maxMembersCount;

    return Menu_ShowMainMenu(playerid);
}

DIALOG:OrgCreationMenu_DefinePrice(playerid, response, listitem, inputtext[]) {
    if (!response)
        return Menu_ShowMainMenu(playerid);

    new price;

    if (sscanf(inputtext, "i", price)) {
        Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");
        return Menu_ShowMainMenu(playerid);
    }

    if (price < 5 || price > 100) {
        Notification_Show(playerid, eNotificationKind_Error, "UNDEFINED NAO PERMITE ESSE VALOR");
        return Menu_ShowMainMenu(playerid);
    }

    gPrototype[sOrganisation_Price] = price;

    return Menu_ShowMainMenu(playerid);
}

DIALOG:OrgCreationMenu_DefineExpireDur(playerid, response, listitem, inputtext[]) {
    if (!response)
        return Menu_ShowMainMenu(playerid);

    new Days:expireDuration;

    if (sscanf(inputtext, "i", _:expireDuration)) {
        Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");
        return Menu_ShowMainMenu(playerid);
    }

    if (expireDuration < Days:1 || expireDuration > Days:(30 * 3)) {
        Notification_Show(playerid, eNotificationKind_Error, "UNDEFINED NAO PERMITE ESSE VALOR");
        return Menu_ShowMainMenu(playerid);
    }

    gPrototype[sOrganisation_ExpireDuration] = expireDuration;

    return Menu_ShowMainMenu(playerid);
}

DIALOG:OrgCreationMenu_DefineColour(playerid, response, listitem, inputtext[]) {
    if (!response)
        return Menu_ShowMainMenu(playerid);

    new colour;

    if (sscanf(inputtext, "m", colour)) {
        Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");
        return Menu_ShowMainMenu(playerid);
    }

    if ((colour & 0xFF) != 0xFF) {
        Notification_Show(playerid, eNotificationKind_Error, "A COR NAO DEVE TER TRANSPARENCIA");
        return Menu_ShowMainMenu(playerid);
    }

    gPrototype[sOrganisation_Colour] = colour;
    gIsColourSelected = true;

    return Menu_ShowMainMenu(playerid);
}

DIALOG:OrgCreationMenu_DefineVehModels(playerid, response, listitem, inputtext[]) {
    if (!response)
        return Menu_ShowMainMenu(playerid);

    new models[kOrganisation_MaxVehicles];

    if (sscanf(inputtext, "A<i>(-1)[" #kOrganisation_MaxVehicles "]", models)) {
        Notification_Show(playerid, eNotificationKind_Error, "ENTRADA INVALIDA");
        return Menu_ShowMainMenu(playerid);
    }

    new count;

    while (count < kOrganisation_MaxVehicles && models[count] != -1) {
        if (models[count] < 400 || models[count] > 605) {
            Notification_Show(playerid, eNotificationKind_Error, "MODELO %d INVALIDO", models[count]);
            return Menu_ShowMainMenu(playerid);
        }

        ++count;
    }

    if (count < 1) {
        Notification_Show(playerid, eNotificationKind_Error, "ENTRADA INVALIDA");
        return Menu_ShowMainMenu(playerid);
    }

    gPrototype[sOrganisation_VehicleModels] = models;
    gPrototype[sOrganisation_VehicleModelsCount] = count;
    gIsVehicleModelsDefined = true;

    return Menu_ShowMainMenu(playerid);
}

DIALOG:OrgCreationMenu_Option(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    switch (listitem) {
        case 0: {
            gPlayerID = INVALID_PLAYER_ID;
            Notification_Show(playerid, eNotificationKind_Info, "CRIACAO DA ORGANIZACAO CANELADA");
        }

        case 1:
            return CreateOrganisation(playerid);

        case 2:
            DialogShow(playerid, OrgCreationMenu_DefineName, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", "Escreva o nome da organização:", "Confirmar", "Fechar");

        case 3:
            DialogShow(playerid, OrgCreationMenu_DefineMaxMembers, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", "Escreva a quantidade máxima de membros da organização:", "Confirmar", "Fechar");

        case 4:
            DialogShow(playerid, OrgCreationMenu_DefinePrice, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", "Digite o preço da organização:", "Confirmar", "Fechar");

        case 5:
            DialogShow(playerid, OrgCreationMenu_DefineExpireDur, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", "Digite o intervalo de validade em dias:", "Confirmar", "Fechar");

        case 6:
            DialogShow(playerid, OrgCreationMenu_DefineColour, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", "Digite o código da cor desejada.\nExemplos: FFFFFF 0x000000 0x010101 #075EE0", "Confirmar", "Fechar");

        case 7: {
            gIsSpawnLocationSelected = true;
            GetPlayerPos(playerid, gPrototype[sOrganisation_SpawnLocation][0], gPrototype[sOrganisation_SpawnLocation][1], gPrototype[sOrganisation_SpawnLocation][2]);
            GetPlayerFacingAngle(playerid, gPrototype[sOrganisation_SpawnLocation][3]);
            Menu_ShowMainMenu(playerid);
        }

        case 8: {
            gIsMenuLocationSelected = true;
            GetPlayerPos(playerid, gPrototype[sOrganisation_MenuLocation][0], gPrototype[sOrganisation_MenuLocation][1], gPrototype[sOrganisation_MenuLocation][2]);
            Menu_ShowMainMenu(playerid);
        }

        case 9: {
            gIsChestLocationSelected = true;
            GetPlayerPos(playerid, gChestLocation[0], gChestLocation[1], gChestLocation[2]);
            GetPlayerFacingAngle(playerid, gChestLocation[3]);
            Menu_ShowMainMenu(playerid);
        }
    }

    if (listitem < 10)
        return 1;

    if (OrganisationKind_IsCriminal(gPrototype[sOrganisation_Kind])) {
        switch (listitem) {
            case 10: {
                gIsTableLocationSelected = true;
                GetPlayerPos(playerid, gPrototype[sOrganisation_TableLocation][0], gPrototype[sOrganisation_TableLocation][1], gPrototype[sOrganisation_TableLocation][2]);
                GetPlayerFacingAngle(playerid, gPrototype[sOrganisation_TableLocation][3]);
                Menu_ShowMainMenu(playerid);
            }

            case 11:
                Menu_ShowTaskSelector(playerid);
        }
    }
    else {
        switch (listitem) {
            case 10:
                DialogShow(playerid, OrgCreationMenu_DefineVehModels, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", "Escreva os modelos dos veículos separados por espaços. Exemplo:\n596 497 523", "Confirmar", "Fechar");

            case 11: {
                gIsTableLocationSelected = true;
                GetPlayerPos(playerid, gPrototype[sOrganisation_EquipmentLocation][0], gPrototype[sOrganisation_EquipmentLocation][1], gPrototype[sOrganisation_EquipmentLocation][2]);
                GetPlayerFacingAngle(playerid, gPrototype[sOrganisation_EquipmentLocation][3]);
                Menu_ShowMainMenu(playerid);
            }

            case 12: {
                gIsTimeClockLocationSelected = true;
                GetPlayerPos(playerid, gPrototype[sOrganisation_TimeClockLoc][0], gPrototype[sOrganisation_TimeClockLoc][1], gPrototype[sOrganisation_TimeClockLoc][2]);
                Menu_ShowMainMenu(playerid);
            }

            case 13: {
                gIsUniformLocationSelected = true;
                GetPlayerPos(playerid, gPrototype[sOrganisation_UniformLoc][0], gPrototype[sOrganisation_UniformLoc][1], gPrototype[sOrganisation_UniformLoc][2]);
                Menu_ShowMainMenu(playerid);
            }

            case 14: {
                gIsVehMenuLocationSelected = true;
                GetPlayerPos(playerid, gPrototype[sOrganisation_VehicleMenuLoc][0], gPrototype[sOrganisation_VehicleMenuLoc][1], gPrototype[sOrganisation_VehicleMenuLoc][2]);
                Menu_ShowMainMenu(playerid);
            }

            case 15: {
                gIsVehSpawnLocationSelected = true;
                GetPlayerPos(playerid, gPrototype[sOrganisation_VehicleSpawnLoc][0], gPrototype[sOrganisation_VehicleSpawnLoc][1], gPrototype[sOrganisation_VehicleSpawnLoc][2]);
                GetPlayerFacingAngle(playerid, gPrototype[sOrganisation_VehicleSpawnLoc][3]);
                Menu_ShowMainMenu(playerid);
            }
        }
    }

    return 1;
}

DIALOG:OrgCreationMenu_SelectTasks(playerid, response, listitem, inputtext[]) {
    if (!response)
        return Menu_ShowMainMenu(playerid);

    new tasks = gPrototype[sOrganisation_Tasks];

    switch (listitem) {
        case 0:
            tasks = ToggleFlag(tasks, kOrganisationTask_MfgWeapons);

        case 1:
            tasks = ToggleFlag(tasks, kOrganisationTask_MfgAmmo);

        case 2:
            tasks = ToggleFlag(tasks, kOrganisationTask_MfgBulletproof);

        case 3:
            tasks = ToggleFlag(tasks, kOrganisationTask_MfgLockpick);

        case 4:
            tasks = ToggleFlag(tasks, kOrganisationTask_MfgDrugs);
    }

    gPrototype[sOrganisation_Tasks] = tasks;

    return Menu_ShowTaskSelector(playerid);
}

static Menu_ShowKindSelector(playerid) {
    static const kDialogBody[] =        \
        "@\t{0086FF}Polícia\t \n"       \
        "@\t{0086FF}Tático\t \n"        \
        "@\t{0086FF}Operacional\t \n"   \
        "@\t{0086FF}Máfia\t \n"         \
        "@\t{0086FF}Facção\t \n"        \
        "@\t{0086FF}Gangue\t "
    ;

    DialogShow(playerid, OrgCreationMenu_SelectKind, DIALOG_STYLE_TABLIST, 6, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", kDialogBody, "Selecionar", "Fechar");

    return 1;
}

static Menu_ShowMainMenu(playerid) {
    static const kDialogBodyTemplate[] =                        \
        "@\t{0086FF}Cancelar\t \n"                              \
        "@\t{0086FF}Finalizar\t \n"                             \
        "@\t{0086FF}Nome\t{B1B1B1}%s\n"                         \
        "@\t{0086FF}Número máximo de membros\t{B1B1B1}%s\n"     \
        "@\t{0086FF}Preço (diamantes)\t{B1B1B1}%s\n"            \
        "@\t{0086FF}Duração do vencimento (Dias)\t{B1B1B1}%s\n" \
        "@\t{0086FF}Cor\t{B1B1B1}%s\n"                          \
        "@\t{0086FF}Local de spawn\t{B1B1B1}%s\n"               \
        "@\t{0086FF}Local do menu\t{B1B1B1}%s\n"                \
        "@\t{0086FF}Local do bau\t{B1B1B1}%s "
    ;

    new elementCount = 10;

    static name[kOrganisation_MaxNameLen + 1];

    if (gPrototype[sOrganisation_Name][0] == EOS)
        strcopy(name, "Clique para definir");
    else
        strcopy(name, gPrototype[sOrganisation_Name]);

    format(
        gHugeBuffer, kHugeBufferLength,
        kDialogBodyTemplate,
        name,
        gPrototype[sOrganisation_MaxMembersCount] == 0 ? "Clique para definir" : IntToStrR(gPrototype[sOrganisation_MaxMembersCount]),
        gPrototype[sOrganisation_Price] == 0 ? "Clique para definir" : IntToStrR(gPrototype[sOrganisation_Price]),
        gPrototype[sOrganisation_ExpireDuration] == Days:0 ? "Clique para definir" : IntToStrR(_:gPrototype[sOrganisation_ExpireDuration]),
        !gIsColourSelected ? "Clique para definir" : "Definido",
        !gIsSpawnLocationSelected ? "Clique para definir" : "Definido",
        !gIsMenuLocationSelected ? "Clique para definir" : "Definido",
        !gIsChestLocationSelected ? "Clique para definir" : "Definido"
    );

    if (OrganisationKind_IsCriminal(gPrototype[sOrganisation_Kind])) {
        strcatf(
            gHugeBuffer, kHugeBufferLength,
            "\n@\t{0086FF}Local da mesa\t{B1B1B1}%s\n" \
            "\n@\t{0086FF}Habilidades\t{B1B1B1}Clique para definir",
            !gIsTableLocationSelected ? "Clique para definir" : "Definido"
        );

        elementCount += 2;
    }
    else {
        strcatf(
            gHugeBuffer, kHugeBufferLength,
            "\n@\t{0086FF}Veiculos\t{B1B1B1}%s\n" \
            "\n@\t{0086FF}Equipar armamento\t{B1B1B1}%s\n" \
            "\n@\t{0086FF}Bater cartão\t{B1B1B1}%s\n"      \
            "\n@\t{0086FF}Equipar farda\t{B1B1B1}%s\n"     \
            "\n@\t{0086FF}Menu de veículos\t{B1B1B1}%s\n"  \
            "\n@\t{0086FF}Spawn de veículos\t{B1B1B1}%s",
            !gIsVehicleModelsDefined ? "Clique para definir" : "Definido",
            !gIsTableLocationSelected ? "Clique para definir" : "Definido",
            !gIsTimeClockLocationSelected ? "Clique para definir" : "Definido",
            !gIsUniformLocationSelected ? "Clique para definir" : "Definido",
            !gIsVehMenuLocationSelected ? "Clique para definir" : "Definido",
            !gIsVehSpawnLocationSelected ? "Clique para definir" : "Definido"
        );

        elementCount += 6;
    }

    DialogShow(playerid, OrgCreationMenu_Option, DIALOG_STYLE_TABLIST, elementCount, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", gHugeBuffer, "Selecionar", "Fechar");

    return 1;
}

static Menu_ShowTaskSelector(playerid) {
    static const kDialogBodyTemplate[] =    \
        "@\t{%s}Fabricar armas\t \n"        \
        "@\t{%s}Fabricar munição\t \n"      \
        "@\t{%s}Fabricar colete\t \n"       \
        "@\t{%s}Fabricar lockpick\t \n"     \
        "@\t{%s}Fabricar drogas\t "
    ;

    new tasks = gPrototype[sOrganisation_Tasks];

    format(
        gHugeBuffer, kHugeBufferLength,
        kDialogBodyTemplate,
        (tasks & kOrganisationTask_MfgWeapons) != 0 ? "00FF00" : "FF0000",
        (tasks & kOrganisationTask_MfgAmmo) != 0 ? "00FF00" : "FF0000",
        (tasks & kOrganisationTask_MfgBulletproof) != 0 ? "00FF00" : "FF0000",
        (tasks & kOrganisationTask_MfgLockpick) != 0 ? "00FF00" : "FF0000",
        (tasks & kOrganisationTask_MfgDrugs) != 0 ? "00FF00" : "FF0000"
    );

    DialogShow(playerid, OrgCreationMenu_SelectTasks, DIALOG_STYLE_TABLIST, 5, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Criar Organização", gHugeBuffer, "Alternar", "Voltar");

    return 1;
}
