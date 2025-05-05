/*---------------------------------------------------------------------------------------------
 *  File: General/RentBike.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static gPBike[MAX_PLAYERS];

DIALOG:RentBike_Buy(playerid, response, listitem, inputtext[]) {
    static const kModels[] = {
        509, 481, 510
    };

    static const kPrices[] = {
        500, 1200, 2500
    };

    if (!response)
        return 1;

    if (gPlayers[playerid][sPlayer_Money] < kPrices[listitem])
        return Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO TEM DINHEIRO");

    GivePlayerMoney(playerid, -kPrices[listitem]);

    if (gPBike[playerid] != INVALID_VEHICLE_ID)
        Vehicle_Destroy(gPBike[playerid]);

    new Float:x, Float:y, Float:z;
    new Float:rZ;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, rZ);

    new vehicleid = Vehicle_CreateTemp(kModels[listitem], x, y, z, rZ, random(256), random(256), playerid);
    SetVehiclePos(vehicleid, 1722.4, -1290.0, 13.0);
    SetVehicleZAngle(vehicleid, 136.0);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    gPBike[playerid] = vehicleid;

    return 1;
}

static ShowBikeMenu(playerid) {
    DialogShow(playerid, RentBike_Buy, DIALOG_STYLE_TABLIST, 3, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Alugar Bike", "{FFFFFF}@\t{0E73FE}Comum\t{B1B1B1}R$ 500\n{FFFFFF}@\t{0E73FE}BMX\t{B1B1B1}R$ 1.200\n{FFFFFF}@\t{0E73FE}Mountain Bike\t{B1B1B1}R$ 2.500", "Alugar", "Cancelar");
}

static OnPlayerApproachIntbl(playerid, vehicleid) {
    if (vehicleid != INVALID_VEHICLE_ID && vehicleid == gPBike[playerid]) {
        Vehicle_Destroy(gPBike[playerid]);
        gPBike[playerid] = INVALID_VEHICLE_ID;
    }
    else {
        Interactable_AddToMenu(playerid, true, "Alugar bike", __addressof(ShowBikeMenu), 0);
    }
}

hook OnGameModeInit() {
    CreateDynamicActor(5, 1740.0, -1271.5, 13.5, 145.0);

    new intblLabel = CreateDynamic3DTextLabel(
        "Pressione {909090}[Y]{FFFFFF} para alugar uma bike",
        COLOUR_WHITE,
        1740.0, -1271.5, 13.5,
        10.0,
        .worldid = 0
    );

    CreateDynamic3DTextLabel(
        "Aluguel de Bikes",
        COLOUR_WINS,
        1740.0, -1271.5, 15.0,
        20.0,
        .worldid = 0
    );

    Interactable_Register(__addressof(OnPlayerApproachIntbl), STREAMER_TYPE_3D_TEXT_LABEL, intblLabel, 0);

    return 1;
}

hook OnPlayerCharLoaded(playerid) {
    gPBike[playerid] = INVALID_VEHICLE_ID;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPBike[playerid] != INVALID_VEHICLE_ID)
        Vehicle_Destroy(gPBike[playerid]);

    return 1;
}
