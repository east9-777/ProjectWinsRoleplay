/*---------------------------------------------------------------------------------------------
 *  File: Player/Death.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

hook OnPlayerDeath(playerid, killerid, WEAPON:reason) {
    SendClientMessage(playerid, COLOUR_INFO, "TODO: Death Screen");

    return 1;
}
