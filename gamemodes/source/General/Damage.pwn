/*---------------------------------------------------------------------------------------------
 *  File: General/Damage.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Fabricio Nascimento <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

// TODO:

#include <YSI\YSI_Coding\y_hooks>

new PlayerText:DamageInfo[MAX_PLAYERS][1];

hook OnPlayerGiveDamage(playerid, damagedid, Float:amount, weaponid, bodypart) {
    if (damagedid == INVALID_PLAYER_ID)
        return 1;
    
    if (weaponid == 37 && weaponid == 51)
        return 1;

    
    new disperced = Random(5, 15);

    new Float:valueX = 320.0 + disperced;
    new Float:valueY = 240.0 + disperced;

    DamageInfo[playerid][0] = CreatePlayerTextDraw(playerid, valueX, valueY, "-%f", amount);

    if (amount < 21.0) {
        PlayerTextDrawColor(playerid, DamageInfo[playerid][0], 0x00FF00FF);
    } else if (amount < 40.0) {
        PlayerTextDrawColor(playerid, DamageInfo[playerid][0], 0xFFFF00FF);
    } else {
        PlayerTextDrawColor(playerid, DamageInfo[playerid][0], 0xFF0000FF);
    }

    PlayerTextDrawShow(playerid, DamageInfo[playerid][0]);
    SetPreciseTimer("DeleteDamageInfo", 60000, false, "i", playerid);

    new Float:Pos[3];
    GetPlayerPos(playerid, Pos[0], Pos[1], Pos[2]);
    PlayerPlaySound(playerid, 1052, Pos[0], Pos[1], Pos[2]);

    return 1;
}
PUBLIC:DeleteDamageInfo(playerid) {
    PlayerTextDrawDestroy(playerid, DamageInfo[playerid][0]);
    return 1;
}

hook OnPlayerDamage(playerid, issuerid, Float:amount, weaponid, bodypart) {
    if (issuerid == INVALID_PLAYER_ID)
        return 1;

    if (bodypart == 9)
        amount = 50.0;
    

    if (playerid == issuerid)
        return 1;

    Notification_Show(playerid, eNotificationKind_Info, "VOCE FOI ATINGIDO POR %s", UpperCaseLenght(Character_GetName(issuerid)));
    return 1;
}
