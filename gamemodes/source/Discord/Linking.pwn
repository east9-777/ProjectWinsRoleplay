/*---------------------------------------------------------------------------------------------
 *  File: Discord/Linking.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

CMD:discord(playerid) {
    if (!gPlayers[playerid][sPlayer_IsLogged])
        return 1;

    if (gPlayers[playerid][sPlayer_Discord][0] != EOS)
        return Notification_Show(playerid, eNotificationKind_Error, "SUA CONTA JA ESTA VINCULADA A UM USUARIO DE DISCORD.");

    new code = random(0xFFFF);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE `Players` SET `Code`=%d WHERE `ID`=%d;", code, gPlayers[playerid][sPlayer_DBID]);
    mysql_tquery(gDBHandle, gQuery);

    return SendClientMessage(playerid, COLOUR_WINS, "[WINS Roleplay] {FFFFFF}Digite {909090}!vincular %s %d{FFFFFF} no nosso Discord para vincular sua conta.", Player_GetName(playerid), code);
}

DCMD:vincular(user, channel, params[]) {
    if (channel != gDCChannelAccVinculation)
        return 1;

    new dcUser[DCC_ID_SIZE];
    DCC_GetUserId(user, dcUser);

    new name[MAX_PLAYER_NAME + 1];
    new code;

    if (sscanf(params, "s[*]d", sizeof name, name, code)) {
        new DCC_Embed:embed = DCC_CreateEmbed("WINS Roleplay", "Parametros insuficientes.\nModo de uso correto: !vincular [NOME] [CODIGO]", .color = 0x0E73FE, .thumbnail_url = "https://i.imgur.com/gQKb3F4.png");
        DCC_SendChannelEmbedMessage(gDCChannelAccVinculation, embed);

        return 1;
    }

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "SELECT `ID`, `Discord`, `Code` FROM `Players` WHERE `Name`='%e';", name);
    mysql_tquery(gDBHandle, gQuery, "LinkDiscordAccount", "si", dcUser, code);

    return 1;
}

PUBLIC:LinkDiscordAccount(const dcUser[], code) {
    if (cache_num_rows() < 1) {
        new DCC_Embed:embed = DCC_CreateEmbed("WINS Roleplay", "Nome nao encontrado no banco de dados.\nVerifique se o nome foi digitado corretamente e tente novamente.", .color = 0x0E73FE, .thumbnail_url = "https://i.imgur.com/gQKb3F4.png");
        DCC_SendChannelEmbedMessage(gDCChannelAccVinculation, embed);

        return 1;
    }

    static discordID[DCC_ID_SIZE];
    cache_get_value_name(0, "Discord", discordID);

    new expectedCode;
    cache_get_value_int(0, "Code", expectedCode);

    if (code != expectedCode) {
        new DCC_Embed:embed = DCC_CreateEmbed("WINS Roleplay", "Codigo incorreto.\nConfira o codigo digitado e tente novamente.", .color = 0x0E73FE, .thumbnail_url = "https://i.imgur.com/gQKb3F4.png");
        DCC_SendChannelEmbedMessage(gDCChannelAccVinculation, embed);

        return 1;
    }

    if (discordID[0] != EOS) {
        new DCC_Embed:embed = DCC_CreateEmbed("WINS Roleplay", "Esta conta ja foi verificada.\nNao e necessario repetir o processo de verificacao.", .color = 0x0E73FE, .thumbnail_url = "https://i.imgur.com/gQKb3F4.png");
        DCC_SendChannelEmbedMessage(gDCChannelAccVinculation, embed);

        return 1;
    }

    new accountDBID;
    cache_get_value_int(0, "ID", accountDBID);

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE `Players` SET `Discord`='%e' WHERE `ID`=%d;", dcUser, accountDBID);
    mysql_tquery(gDBHandle, gQuery);

    new DCC_Embed:embed = DCC_CreateEmbed("WINS Roleplay", "Sua conta foi verificada com sucesso.", .color = 0x0E73FE, .thumbnail_url = "https://i.imgur.com/gQKb3F4.png");
    DCC_SendChannelEmbedMessage(gDCChannelAccVinculation, embed);

    return 1;
}
