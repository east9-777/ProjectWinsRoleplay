/*---------------------------------------------------------------------------------------------
 *  File: Item/Food.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static enum sFood {
    sFood_Model,
    sFood_Name[16 + 1],
    bool:sFood_IsDrink,
    sFood_EnergyValue,
}

static const kFoods[][sFood] = {
    { 19835, "Cafe", true, 1 },
    { 19580, "Pizza", false, 12 },
    { 19582, "Carne", false, 10 },
    { 2703, "Hamburguer", false, 14 },
    { 19578, "Banana", false, 4 },
    { 19576, "Maca verde", false, 4 },
    { 19575, "Maca", false, 4 },
    { 19574, "Laranja", false, 3 },
    { 19570, "Leite", true, 6 },
    { 19568, "Sorvete", false, 8 },
    { 19564, "Suco de maca", true, 5 },
    { 19563, "Suco de laranja", true, 5 },
    { 2769, "Burrito", false, 18 },
    { 2647, "Coca Cola", true, 6 }
};

ItemFood_Use(playerid, itemID, amount, callerID, callerData) {
    #pragma unused callerID
    #pragma unused callerData

    new energyValue = kFoods[itemID][sFood_EnergyValue] * amount;

    if (kFoods[itemID][sFood_IsDrink]) {
        if (gPlayers[playerid][sPlayer_Thirst] + energyValue >= 100) {
            Notification_Show(playerid, eNotificationKind_Info, "VOCE JA ESTA SATISFEITO");
            return 0;
        }

        if (gPlayers[playerid][sPlayer_Thirst] + energyValue > 100)
            energyValue = energyValue - 100 - gPlayers[playerid][sPlayer_Thirst];

        ApplyAnimation(playerid, "BAR", "dnk_stndM_loop", 4.1, false, false, false, false, 0);

        PlayerStats_SetHungerAndThirst(
            playerid,
            gPlayers[playerid][sPlayer_Hunger],
            gPlayers[playerid][sPlayer_Thirst] + energyValue
        );

        new Float:health;
        GetPlayerHealth(playerid, health);

        if (health < 100.0) {
            SetPlayerHealth(playerid, health + energyValue / 3);
            PlayerHud_UpdateHealthAndArmour(playerid);
        }

        PlayerHud_UpdateHungerAndThirst(playerid);
    }
    else {
        if (gPlayers[playerid][sPlayer_Hunger] + energyValue >= 100) {
            Notification_Show(playerid, eNotificationKind_Info, "VOCE JA ESTA SATISFEITO");
            return 0;
        }

        if (gPlayers[playerid][sPlayer_Hunger] + energyValue > 100)
            energyValue = energyValue - 100 - gPlayers[playerid][sPlayer_Hunger];

        ApplyAnimation(playerid, "FOOD", "EAT_Burger", 4.1, false, false, false, false, 0);

        PlayerStats_SetHungerAndThirst(
            playerid,
            (gPlayers[playerid][sPlayer_Hunger] + energyValue) % 101,
            gPlayers[playerid][sPlayer_Thirst]
        );

        new Float:health;
        GetPlayerHealth(playerid, health);

        if (health < 100.0) {
            SetPlayerHealth(playerid, health + energyValue / 2);
            PlayerHud_UpdateHealthAndArmour(playerid);
        }

        PlayerHud_UpdateHungerAndThirst(playerid);
    }

    return amount;
}

ItemFood_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = kFoods[itemID][sFood_Model];

    if (itemID == kItemFood_Pizza || itemID == kItemFood_Meat)
        rx = -90.0;
    else
        rx = 0.0;

    ry = 0.0;
    rz = 0.0;
    zoom = 1.0;
}

ItemFood_GetObjModel(itemID) {
    return kFoods[itemID][sFood_Model];
}

ItemFood_GetName(itemID, name[], maxLength) {
    strcopy(name, kFoods[itemID][sFood_Name], maxLength);
}

#if !defined FINAL
CMD:darcomida(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid;
    new foodID;
    new amount;

    if (sscanf(params, "rdd", targetid, foodID, amount))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /DARPIECE [NOME/ID DO JOGADOR] [ID] [QUANTIDADE]");

    if (foodID < 0 || foodID >= sizeof kFoods)
        return Notification_Show(playerid, eNotificationKind_Error, "ID INVALIDO");

    return TryToAddItemToInventory(playerid, targetid, eItemClassID_Food, foodID, amount);
}
#endif
