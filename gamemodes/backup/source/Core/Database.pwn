/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

hook OnGameModeInit() {
    gDBHandle = mysql_connect_file("mysql.ini");

    if (mysql_errno() || !gDBHandle) {
        print("Erro na conexao com o banco de dados. Verifique as configuracoes ou a disponibilidade do servidor.");
        print("Desligando o servidor devido ao erro de conexao...");

        SendRconCommand("exit");

        return ~1;
    }

   /* gDBHandle = db_open("servidor.db");
    if (!gDBHandle) {
        print("Erro ao ciar/abrir o arquivo de banco de dados local.");
    return 1;
    }*/
    
    print("Conexao com o banco de dados estabelecida com sucesso.");
    CallLocalFunction("OnDatabaseLoaded");

    return 1;
}

hook OnGameModeExit() {
    mysql_close(gDBHandle);
    return 1;
}

public OnQueryError(errorid, const error[], const callback[], const query[], MySQL:handle) {
    format(gHugeBuffer, kHugeBufferLength, "Ocorreu um erro no banco de dados.\nID: #%d\n```\n%s```", errorid, query);

    new DCC_Embed:embed = DCC_CreateEmbed("Erro no Banco de Dados", gHugeBuffer, .color = 0x0E73FE);
    DCC_SendChannelEmbedMessage(gDCChannelMySQLError, embed, "<@&1279511802488819824>");

    return 1;
}
