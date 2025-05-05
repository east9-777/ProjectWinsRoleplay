/*---------------------------------------------------------------------------------------------
 *  File: Vehicle/Hud.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static PlayerText:gPTDs[MAX_PLAYERS][27];

static gVVelocity[MAX_VEHICLES];
static bool:gVIsGoingBackward[MAX_VEHICLES];

VehicleHud_Update(playerid, vehicleid) {
    new Float:velX, Float:velY, Float:velZ;
    GetVehicleVelocity(vehicleid, velX, velY, velZ);

    new newVelocity = GetSpeedInKMsPerHour(velX, velY, velZ);
    new maxVelocity = kVehiclesVelocity[gVehicles[vehicleid][sVehicle_Model] - 400];

    PlayerTextDrawSetString(playerid, gPTDs[playerid][0], "%03d", newVelocity);

    PlayerTextDrawHide(playerid, gPTDs[playerid][24]);
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][24], 58.6 * newVelocity / maxVelocity, 3.400);
    PlayerTextDrawShow(playerid, gPTDs[playerid][24]);

    if (newVelocity != 0) {
        new KEY:keys, updown, leftright;
        GetPlayerKeys(playerid, keys, updown, leftright);

        if ((keys & KEY_JUMP) == 0) {
            if (!gVIsGoingBackward[vehicleid])
                PlayerTextDrawSetString(playerid, gPTDs[playerid][26], "%d", 1 + newVelocity * 4 / (maxVelocity - 40));
            else if (keys & KEY_SPRINT)
                gVIsGoingBackward[vehicleid] = false;
        }
        else if (!gVIsGoingBackward[vehicleid] && newVelocity > gVVelocity[vehicleid]) {
            gVIsGoingBackward[vehicleid] = true;
            PlayerTextDrawSetString(playerid, gPTDs[playerid][26], "R");
        }
    }
    else {
        PlayerTextDrawSetString(playerid, gPTDs[playerid][26], "N");
    }

    gVVelocity[vehicleid] = newVelocity;
}

VehicleHud_UpdateFuel(playerid, vehicleid) {
    if (!gVehicles[vehicleid][sVehicle_IsHudVisible])
        return;

    new Float:velX, Float:velY, Float:velZ;
    GetVehicleVelocity(vehicleid, velX, velY, velZ);

    new fuel = gVehicles[vehicleid][sVehicle_Fuel];

    if (fuel > 100)
        fuel = 100;

    new index;

    for (new j; j < fuel; j += 10, ++index) {
        if (PlayerTextDrawGetColour(playerid, gPTDs[playerid][12 + index]) == 242482943)
            continue;

        PlayerTextDrawHide(playerid, gPTDs[playerid][12 + index]);
        PlayerTextDrawColour(playerid, gPTDs[playerid][12 + index], 242482943);
        PlayerTextDrawShow(playerid, gPTDs[playerid][12 + index]);
    }

    for (; index < 10; ++index) {
        if (PlayerTextDrawGetColour(playerid, gPTDs[playerid][12 + index]) == 0)
            continue;

        PlayerTextDrawHide(playerid, gPTDs[playerid][12 + index]);
        PlayerTextDrawColour(playerid, gPTDs[playerid][12 + index], 0);
        PlayerTextDrawShow(playerid, gPTDs[playerid][12 + index]);
    }

    PlayerTextDrawSetString(playerid, gPTDs[playerid][22], "%dL", gVehicles[vehicleid][sVehicle_Fuel]);
}

PUBLIC:VehiclesHud_UpdateAll() {
    foreach (new i : Vehicle) {
        new playerid = gVehicles[i][sVehicle_DriverID];

        if (playerid != INVALID_PLAYER_ID && gVehicles[i][sVehicle_IsHudVisible])
            VehicleHud_Update(playerid, i);
    }
}

hook OnGameModeInit() {
    SetPreciseTimer("VehiclesHud_UpdateAll", 200, true);

    return 1;
}

hook OnPlayerLogin(playerid) {
    CreateTDs(playerid);

    return 1;
}

hook OnPlayerEnterVehicleW(playerid, vehicleid, bool:isDriver) {
    if (!isDriver)
        return 1;

    PlayerHud_Hide(playerid);

    if (gVehicles[vehicleid][sVehicle_IsHudVisible]) {
        for (new i; i < sizeof gPTDs[]; ++i)
            PlayerTextDrawShow(playerid, gPTDs[playerid][i]);

        VehicleHud_Update(playerid, vehicleid);
        VehicleHud_UpdateFuel(playerid, vehicleid);
    }

    return 1;
}

hook OnPlayerExitVehicleW(playerid, vehicleid, bool:isDriver) {
    if (!isDriver)
        return 1;

    if (gVehicles[vehicleid][sVehicle_IsHudVisible]) {
        for (new i; i < sizeof gPTDs[]; ++i)
            PlayerTextDrawHide(playerid, gPTDs[playerid][i]);
    }

    PlayerHud_Show(playerid);

    return 1;
}

static CreateTDs(playerid) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, 471.000, 339.000, "078");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][0], 0.578, 2.759);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 507.000, 355.500, "KMh");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][1], 0.149, 0.749);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 471.200, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][2], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 476.700, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][3], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 482.501, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][4], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 488.299, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 494.399, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 500.600, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 506.401, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][8], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 512.700, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 518.801, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 524.901, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][11], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 471.200, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][12], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], true);

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 476.700, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][13], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 482.501, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][14], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 488.299, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][15], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 494.399, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][16], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 500.600, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][17], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 506.401, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][18], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 512.700, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 518.801, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 524.901, 372.799, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][21], 4.400, 10.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], true);

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 531.598, 377.600, "80#");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][22], 0.149, 0.749);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], -103);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 471.000, 365.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][23], 58.598, 3.400);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 471.000, 365.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][24], 0.199, 3.400);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 507.699, 344.600, "LD_NONE:light");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][25], 8.498, 9.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], 153);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 510.498, 345.600, "1");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][26], 0.138, 0.768);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);
}
