/*---------------------------------------------------------------------------------------------
 *  File: Discord/Discord.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

hook OnGameModeInit() {
    gDCChannelMySQLError = DCC_FindChannelById("1279527522307936359");
    gDCChannelAccVinculation = DCC_FindChannelById("1279520659591925871");

    return 1;
}

#include "source/Discord/Linking.pwn"
