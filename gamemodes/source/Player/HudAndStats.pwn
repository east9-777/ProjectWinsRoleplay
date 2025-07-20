/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static Text:gLogoTDs[2];

static PlayerText:gPStatsTDs[MAX_PLAYERS][34];
static PlayerText:gPGeneralInfoTDs[MAX_PLAYERS][10];
static bool:gPForceHide[MAX_PLAYERS];

CMD:hud(playerid) {
    if (gPlayers[playerid][sPlayer_IsHudVisible]) {
        PlayerHud_Hide(playerid);
        gPForceHide[playerid] = true;
    }
    else {
        PlayerHud_Show(playerid);
        gPForceHide[playerid] = false;
    }

    return 1;
}

PlayerHud_Show(playerid) {
    if (gPForceHide[playerid])
        return;

    new hour, minute;
    gettime(hour, minute);

    PlayerTextDrawSetString(playerid, gPGeneralInfoTDs[playerid][0], "%02d:%02d", hour, minute);

    for (new i; i < sizeof gPStatsTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPStatsTDs[playerid][i]);

    for (new i; i < sizeof gPGeneralInfoTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPGeneralInfoTDs[playerid][i]);

    gPlayers[playerid][sPlayer_IsHudVisible] = true;

    PlayerHud_UpdateHealthAndArmour(playerid);
    PlayerHud_UpdateHungerAndThirst(playerid);
}

PlayerHud_Hide(playerid) {
    if (!gPlayers[playerid][sPlayer_IsHudVisible])
        return;

    for (new i; i < sizeof gPGeneralInfoTDs[]; ++i)
        PlayerTextDrawHide(playerid, gPGeneralInfoTDs[playerid][i]);

    for (new i; i < sizeof gPStatsTDs[]; ++i)
        PlayerTextDrawHide(playerid, gPStatsTDs[playerid][i]);

    gPlayers[playerid][sPlayer_IsHudVisible] = false;
}

PlayerHud_SetDiamonds(playerid, amount) {
    PlayerTextDrawSetString(playerid, gPGeneralInfoTDs[playerid][9], "D$ %d", amount);
}

PlayerHud_SetXP(playerid, xp) {
    PlayerTextDrawSetString(
        playerid,
        gPGeneralInfoTDs[playerid][1],
        "XP %02d/%02d - LEVEL %02d",
        xp % kCharacter_XPPerLevel,
        kCharacter_XPPerLevel,
        xp / kCharacter_XPPerLevel
    );
}

PlayerHud_UpdateHealthAndArmour(playerid) {
    new Float:health;
    GetPlayerHealth(playerid, health);

    new Float:armour;
    GetPlayerArmour(playerid, armour);

    if (health > 100.0)
        health = 100.0;

    if (armour > 100.0)
        armour = 100.0;

    PlayerTextDrawSetString(playerid, gPStatsTDs[playerid][0], "%.0f%", health);
    PlayerTextDrawSetString(playerid, gPStatsTDs[playerid][1], "%.0f%", armour);
}

PlayerHud_UpdateHungerAndThirst(playerid) {
    PlayerTextDrawSetString(playerid, gPStatsTDs[playerid][2], "%d%", gPlayers[playerid][sPlayer_Hunger]);
    PlayerTextDrawSetString(playerid, gPStatsTDs[playerid][3], "%d%", gPlayers[playerid][sPlayer_Thirst]);
}

PlayerStats_SetHungerAndThirst(playerid, hunger, thirst) {
    gPlayers[playerid][sPlayer_Hunger] = hunger;
    gPlayers[playerid][sPlayer_Thirst] = thirst;

    if (gPlayers[playerid][sPlayer_Hunger] < 0) {
        gPlayers[playerid][sPlayer_Hunger] = 0;
        SetPlayerDrunkLevel(playerid, GetPlayerDrunkLevel(playerid) + 1000);

        new Float:health;
        GetPlayerHealth(playerid, health);
        SetPlayerHealth(playerid, health - 25.0);
    }

    if (gPlayers[playerid][sPlayer_Thirst] < 0) {
        gPlayers[playerid][sPlayer_Thirst] = 0;
        SetPlayerDrunkLevel(playerid, GetPlayerDrunkLevel(playerid) + 1500);

        new Float:health;
        GetPlayerHealth(playerid, health);
        SetPlayerHealth(playerid, health - 35.0);
    }

    PlayerHud_UpdateHungerAndThirst(playerid);
}

hook OnGameModeInit() {
    SetPreciseTimer("PlayerHud_ProcessHealthAndArmourForAll", 150, true);
    SetPreciseTimer("PlayerStats_ProcessHungerAndThirstForAll", 180_000, true);

    gLogoTDs[0] = TextDrawCreate(317.799, 14.000, "WINS");
    TextDrawLetterSize(gLogoTDs[0], 0.468, 1.778);
    TextDrawAlignment(gLogoTDs[0], TEXT_DRAW_ALIGN_CENTER);
    TextDrawColour(gLogoTDs[0], -128);
    TextDrawSetShadow(gLogoTDs[0], 0);
    TextDrawSetOutline(gLogoTDs[0], 0);
    TextDrawBackgroundColour(gLogoTDs[0], 150);
    TextDrawFont(gLogoTDs[0], TEXT_DRAW_FONT_3);
    TextDrawSetProportional(gLogoTDs[0], true);

    gLogoTDs[1] = TextDrawCreate(318.200, 30.0, "R_O_L_E_P_L_A_Y");
    TextDrawLetterSize(gLogoTDs[1], 0.13, 0.61);
    TextDrawAlignment(gLogoTDs[1], TEXT_DRAW_ALIGN_CENTER);
    TextDrawColour(gLogoTDs[1], -128);
    TextDrawSetShadow(gLogoTDs[1], 0);
    TextDrawSetOutline(gLogoTDs[1], 0);
    TextDrawBackgroundColour(gLogoTDs[1], 150);
    TextDrawFont(gLogoTDs[1], TEXT_DRAW_FONT_1);
    TextDrawSetProportional(gLogoTDs[1], true);

    return 1;
}

hook OnPlayerLogin(playerid) {
    CreateStatsTDs(playerid);
    CreateGeneralInfoTDs(playerid);

    gPForceHide[playerid] = false;
    gPlayers[playerid][sPlayer_IsHudVisible] = false;

    for (new i; i < sizeof gLogoTDs; ++i)
        TextDrawShowForPlayer(playerid, gLogoTDs[i]);

    return 1;
}

// hook OnPlayerCharLoaded(playerid) {
//     PlayerHud_Show(playerid);

//     return 1;
// }

hook OnPlayerCharUnloaded(playerid) {
    gPForceHide[playerid] = false;
    PlayerHud_Hide(playerid);

    return 1;
}

hook OnChangeMinute(now, hour, minute, second) {
    static buf[32];
    format(buf, sizeof buf, "%02d:%02d", hour, minute);

    foreach (new playerid : Player) {
        if (!gPlayers[playerid][sPlayer_CharDBID] || !gPlayers[playerid][sPlayer_IsHudVisible])
            continue;

        PlayerTextDrawSetString(playerid, gPGeneralInfoTDs[playerid][0], buf);
    }
}

PUBLIC:PlayerHud_ProcessHealthAndArmourForAll() {
    foreach (new playerid : Player) {
        if (!gPlayers[playerid][sPlayer_CharDBID] || !gPlayers[playerid][sPlayer_IsHudVisible])
            continue;

        PlayerHud_UpdateHealthAndArmour(playerid);
    }
}

PUBLIC:PlayerStats_ProcessHungerAndThirstForAll() {
    foreach (new playerid : Player) {
        if (!gPlayers[playerid][sPlayer_CharDBID])
            continue;

        PlayerStats_SetHungerAndThirst(
            playerid,
            gPlayers[playerid][sPlayer_Hunger] - RandomEx(1, 3),
            gPlayers[playerid][sPlayer_Thirst] - RandomEx(2, 7)
        );
    }
}

static CreateStatsTDs(playerid) {
    gPStatsTDs[playerid][0] = CreatePlayerTextDraw(playerid, 559.098, 408.098, "");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][0], 0.140, 0.800);
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][0], -0.200, -0.400);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][0], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][0], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][0], true);

    gPStatsTDs[playerid][1] = CreatePlayerTextDraw(playerid, 579.197, 408.098, "");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][1], 0.140, 0.800);
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][1], -0.200, -0.400);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][1], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][1], true);

    gPStatsTDs[playerid][2] = CreatePlayerTextDraw(playerid, 599.198, 408.098, "");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][2], 0.140, 0.800);
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][2], -0.200, -0.400);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][2], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][2], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][2], true);

    gPStatsTDs[playerid][3] = CreatePlayerTextDraw(playerid, 619.198, 408.098, "");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][3], 0.140, 0.800);
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][3], -0.200, -0.400);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][3], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][3], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][3], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][3], true);

    gPStatsTDs[playerid][4] = CreatePlayerTextDraw(playerid, 550.000, 417.000, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][4], 17.599, 21.599);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][4], -617795585);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][4], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][4], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][4], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][4], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][4], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][4], 0, 0);

    gPStatsTDs[playerid][5] = CreatePlayerTextDraw(playerid, 551.499, 418.600, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][5], 14.597, 18.399);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][5], -399165441);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][5], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][5], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][5], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][5], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][5], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][5], 0, 0);

    gPStatsTDs[playerid][6] = CreatePlayerTextDraw(playerid, 554.598, 423.700, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][6], 5.296, 6.899);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][6], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][6], true);

    gPStatsTDs[playerid][7] = CreatePlayerTextDraw(playerid, 557.697, 423.700, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][7], 5.296, 6.899);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][7], true);

    gPStatsTDs[playerid][8] = CreatePlayerTextDraw(playerid, 555.398, 425.100, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][8], 6.899, 6.999);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][8], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][8], true);

    gPStatsTDs[playerid][9] = CreatePlayerTextDraw(playerid, 554.598, 423.700, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][9], 5.296, 6.899);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][9], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][9], true);

    gPStatsTDs[playerid][10] = CreatePlayerTextDraw(playerid, 570.000, 417.000, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][10], 17.599, 21.599);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][10], 2105376255);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][10], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][10], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][10], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][10], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][10], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][10], 0, 0);

    gPStatsTDs[playerid][11] = CreatePlayerTextDraw(playerid, 571.499, 418.600, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][11], 14.597, 18.399);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][11], -1650614785);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][11], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][11], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][11], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][11], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][11], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][11], 0, 0);

    gPStatsTDs[playerid][12] = CreatePlayerTextDraw(playerid, 574.197, 421.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][12], 9.298, 11.597);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][12], true);

    gPStatsTDs[playerid][13] = CreatePlayerTextDraw(playerid, 578.096, 421.096, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][13], 6.296, 5.999);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][13], -1650614785);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][13], true);

    gPStatsTDs[playerid][14] = CreatePlayerTextDraw(playerid, 572.997, 421.200, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][14], 6.296, 5.999);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][14], -1650614785);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][14], true);

    gPStatsTDs[playerid][15] = CreatePlayerTextDraw(playerid, 576.500, 425.997, "(");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][15], 0.128, 0.430);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][15], -1650614785);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][15], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][15], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][15], true);

    gPStatsTDs[playerid][16] = CreatePlayerTextDraw(playerid, 590.000, 417.000, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][16], 17.599, 21.599);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][16], -1218307841);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][16], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][16], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][16], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][16], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][16], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][16], 0, 0);

    gPStatsTDs[playerid][17] = CreatePlayerTextDraw(playerid, 591.499, 418.600, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][17], 14.597, 18.399);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][17], -477941761);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][17], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][17], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][17], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][17], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][17], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][17], 0, 0);

    gPStatsTDs[playerid][18] = CreatePlayerTextDraw(playerid, 610.000, 417.000, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][18], 17.599, 21.599);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][18], 375625727);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][18], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][18], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][18], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][18], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][18], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][18], 0, 0);

    gPStatsTDs[playerid][19] = CreatePlayerTextDraw(playerid, 611.499, 418.600, "_");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][19], 14.597, 18.399);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][19], 529455359);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][19], 0);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][19], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][19], false);
    PlayerTextDrawSetPreviewModel(playerid, gPStatsTDs[playerid][19], 19177);
    PlayerTextDrawSetPreviewRot(playerid, gPStatsTDs[playerid][19], 90.000, 0.000, 0.000, 0.199);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPStatsTDs[playerid][19], 0, 0);

    gPStatsTDs[playerid][20] = CreatePlayerTextDraw(playerid, 594.299, 421.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][20], 9.300, 8.899);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][20], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][20], true);

    gPStatsTDs[playerid][21] = CreatePlayerTextDraw(playerid, 594.299, 424.600, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][21], 9.300, 8.899);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][21], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][21], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][21], true);

    gPStatsTDs[playerid][22] = CreatePlayerTextDraw(playerid, 595.098, 426.398, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][22], 7.900, 2.900);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][22], -477941761);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][22], true);

    gPStatsTDs[playerid][23] = CreatePlayerTextDraw(playerid, 595.898, 427.200, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][23], 6.197, 1.199);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][23], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][23], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][23], true);

    gPStatsTDs[playerid][24] = CreatePlayerTextDraw(playerid, 615.299, 423.700, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][24], 7.300, 9.199);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][24], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][24], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][24], true);

    gPStatsTDs[playerid][25] = CreatePlayerTextDraw(playerid, 616.598, 421.299, "/");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][25], 0.209, 0.859);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][25], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][25], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][25], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][25], true);

    gPStatsTDs[playerid][26] = CreatePlayerTextDraw(playerid, 616.000, 421.299, "/");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][26], 0.209, 0.859);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][26], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][26], true);

    gPStatsTDs[playerid][27] = CreatePlayerTextDraw(playerid, 618.697, 421.299, "\\_");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][27], 0.209, 0.859);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][27], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][27], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][27], true);

    gPStatsTDs[playerid][28] = CreatePlayerTextDraw(playerid, 618.297, 421.299, "\\_");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][28], 0.209, 0.859);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][28], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][28], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][28], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][28], true);

    gPStatsTDs[playerid][29] = CreatePlayerTextDraw(playerid, 617.400, 422.100, "LD_BEAT:chit");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][29], -0.039, -0.439);
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][29], 2.799, 6.296);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][29], -1);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][29], true);

    gPStatsTDs[playerid][30] = CreatePlayerTextDraw(playerid, 617.500, 425.799, "(");
    PlayerTextDrawLetterSize(playerid, gPStatsTDs[playerid][30], 0.090, 0.418);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][30], 396796927);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][30], 150);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][30], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][30], true);

    gPStatsTDs[playerid][31] = CreatePlayerTextDraw(playerid, 598.098, 424.898, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][31], -0.699, 0.699);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][31], -477941761);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][31], true);

    gPStatsTDs[playerid][32] = CreatePlayerTextDraw(playerid, 599.197, 424.700, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][32], -0.699, 0.699);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][32], -477941761);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][32], true);

    gPStatsTDs[playerid][33] = CreatePlayerTextDraw(playerid, 600.299, 424.799, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPStatsTDs[playerid][33], -0.699, 0.699);
    PlayerTextDrawAlignment(playerid, gPStatsTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPStatsTDs[playerid][33], -477941761);
    PlayerTextDrawSetShadow(playerid, gPStatsTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPStatsTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPStatsTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPStatsTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPStatsTDs[playerid][33], true);
}

static CreateGeneralInfoTDs(playerid) {
    gPGeneralInfoTDs[playerid][0] = CreatePlayerTextDraw(playerid, 591.200, 12.597, "00:00");
    PlayerTextDrawLetterSize(playerid, gPGeneralInfoTDs[playerid][0], 0.349, 1.669);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][0], -1);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][0], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][0], true);

    gPGeneralInfoTDs[playerid][1] = CreatePlayerTextDraw(playerid, 607.098, 27.899, "XP 000/0000 - LEVEL 01");
    PlayerTextDrawLetterSize(playerid, gPGeneralInfoTDs[playerid][1], 0.108, 0.680);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][1], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][1], -103);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][1], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][1], true);

    gPGeneralInfoTDs[playerid][2] = CreatePlayerTextDraw(playerid, 24.898, 436.600, "DISCORD.GG/WINS");
    PlayerTextDrawLetterSize(playerid, gPGeneralInfoTDs[playerid][2], 0.128, 0.778);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][2], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][2], -103);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][2], true);

    gPGeneralInfoTDs[playerid][3] = CreatePlayerTextDraw(playerid, 567.500, 111.296, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPGeneralInfoTDs[playerid][3], 93.899, 17.298);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][3], 242482841);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][3], 255);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][3], true);

    gPGeneralInfoTDs[playerid][4] = CreatePlayerTextDraw(playerid, 567.500, 123.796, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPGeneralInfoTDs[playerid][4], 93.899, -13.798);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][4], 242482841);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][4], 255);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][4], true);

    gPGeneralInfoTDs[playerid][5] = CreatePlayerTextDraw(playerid, 591.799, 115.097, "Salario");
    PlayerTextDrawLetterSize(playerid, gPGeneralInfoTDs[playerid][5], 0.119, 0.819);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][5], -1);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][5], 150);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][5], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][5], true);

    gPGeneralInfoTDs[playerid][6] = CreatePlayerTextDraw(playerid, 612.098, 114.900, "00:00");
    PlayerTextDrawLetterSize(playerid, gPGeneralInfoTDs[playerid][6], 0.170, 0.920);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][6], -1);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][6], 150);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][6], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][6], true);

    gPGeneralInfoTDs[playerid][7] = CreatePlayerTextDraw(playerid, 564.898, 99.799, "_");
    PlayerTextDrawTextSize(playerid, gPGeneralInfoTDs[playerid][7], 27.197, 29.298);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][7], 80);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][7], 0);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][7], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][7], false);
    PlayerTextDrawSetPreviewModel(playerid, gPGeneralInfoTDs[playerid][7], 1212);
    PlayerTextDrawSetPreviewRot(playerid, gPGeneralInfoTDs[playerid][7], -30.200, 1.789, 40.687, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPGeneralInfoTDs[playerid][7], 0, 0);

    gPGeneralInfoTDs[playerid][8] = CreatePlayerTextDraw(playerid, 564.000, 98.597, "_");
    PlayerTextDrawTextSize(playerid, gPGeneralInfoTDs[playerid][8], 27.197, 29.298);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][8], 0);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][8], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][8], false);
    PlayerTextDrawSetPreviewModel(playerid, gPGeneralInfoTDs[playerid][8], 1212);
    PlayerTextDrawSetPreviewRot(playerid, gPGeneralInfoTDs[playerid][8], -30.200, 1.789, 40.687, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPGeneralInfoTDs[playerid][8], 0, 0);

    gPGeneralInfoTDs[playerid][9] = CreatePlayerTextDraw(playerid, 496.500, 101.599, "D$ 0");
    PlayerTextDrawLetterSize(playerid, gPGeneralInfoTDs[playerid][9], 0.180, 0.910);
    PlayerTextDrawAlignment(playerid, gPGeneralInfoTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPGeneralInfoTDs[playerid][9], -103);
    PlayerTextDrawSetShadow(playerid, gPGeneralInfoTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPGeneralInfoTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPGeneralInfoTDs[playerid][9], 150);
    PlayerTextDrawFont(playerid, gPGeneralInfoTDs[playerid][9], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPGeneralInfoTDs[playerid][9], true);
}
