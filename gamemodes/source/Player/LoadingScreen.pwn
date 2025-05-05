/*---------------------------------------------------------------------------------------------
 *  File: Player/LoadingScreen.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  TextDraw Copyright © Amós Henrique <amosarruda363@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static gPProgress[MAX_PLAYERS];
static gPTimer[MAX_PLAYERS];
static gPFileIndex[MAX_PLAYERS];
static PlayerText:gPTDs[MAX_PLAYERS][50];

static const kFiles[][] = {
    "Admin/Commands",
    "Admin/Main",
    "Admin/Misc",
    "Admin/Admin",
    "Core/Database",
    "Core/SaveAll",
    "Core/Core",
    "Discord/Linking",
    "Discord/Discord",
    "General/Checkpoint",
    "General/Chest/Chest",
    "General/Chest/Manager",
    "General/Chest/Menu",
    "General/DailyReward",
    "General/Damage",
    "General/Dealership",
    "General/Garage",
    "General/GaragePoint",
    "General/GenericProgressBar",
    "General/Notification",
    "General/PreLoadAnims",
    "General/RentBike",
    "General/Request",
    "General/Stole/Actor",
    "General/Stole/Safe",
    "General/Stole/Stole",
    "General/World",
    "General/General",
    "House/Commands",
    "House/Interaction",
    "House/Main",
    "House/House",
    "Interaction/Interaction",
    "Inventory/Helpers",
    "Inventory/ItemNotification",
    "Inventory/Storage",
    "Inventory/Main",
    "Inventory/Inventory",
    "Item/Carry",
    "Item/Main",
    "Item/Skin",
    "Item/Special",
    "Item/Vehicle",
    "Item/Weapon",
    "Item/Piece",
    "Item/Ammo",
    "Item/Item",
    "Job/Delivery",
    "Job/Job",
    "Maps/AgenciaLS",
    "Maps/AmmunationLS",
    "Maps/BeachLS",
    "Maps/Character",
    "Maps/ConstructionLS",
    "Maps/DealershipLS",
    "Maps/DeliveryLS",
    "Maps/DepartamentLS",
    "Maps/FactoryWeaponsLS",
    "Maps/LobbyLS",
    "Maps/PizzeriaLS",
    "Maps/StoreDripLS",
    "Maps/StoreLS",
    "Maps/YellowjackLS",
    "Maps/Maps",
    "Miscellaneous/Colours",
    "Miscellaneous/JaroWinkler",
    "Miscellaneous/Map",
    "Miscellaneous/Random",
    "Miscellaneous/VehicleInfo",
    "Miscellaneous/KickDelay",
    "Miscellaneous/Miscellaneous",
    "Organisation/Commands",
    "Organisation/Core",
    "Organisation/Craft",
    "Organisation/CreationMenu",
    "Organisation/Menu",
    "Organisation/Organisation",
    "Player/Auth",
    "Player/Character/Main",
    "Player/Character/Maker",
    "Player/Character/Selector",
    "Player/Character/SpawnLocation",
    "Player/Character/Character",
    "Player/Chat",
    "Player/Commands",
    "Player/Death",
    "Player/Hud",
    "Player/LoadingScreen",
    "Player/Main",
    "Player/RG",
    "Player/HighPriorityHooks",
    "Player/Player",
    "Vehicle/Events",
    "Vehicle/Hud",
    "Vehicle/Interaction",
    "Vehicle/Manager",
    "Vehicle/Vehicle"
};

LoadingScreen_Show(playerid) {
    CreateTDs(playerid);

    gPProgress[playerid] = 0;
    gPFileIndex[playerid] = 0;
    gPTimer[playerid] = SetPreciseTimer("LoadingScreen_Process", 75, true, "i", playerid);

    for (new i; i < sizeof gPTDs[]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][i]);
}

PUBLIC:LoadingScreen_Process(playerid) {
    gPProgress[playerid] += 1;

    if (gPProgress[playerid] >= 100) {
        ClearChatForPlayer(playerid);

        DeletePreciseTimer(gPTimer[playerid]);

        for (new i; i < sizeof gPTDs[]; ++i)
            PlayerTextDrawDestroy(playerid, gPTDs[playerid][i]);

        ClearChatForPlayer(playerid);
        CallLocalFunction("OnLoadingScreenComplete", "i", playerid);
    }
    else {
        PlayerTextDrawSetString(playerid, gPTDs[playerid][16], "%d%", gPProgress[playerid]);

        PlayerTextDrawHide(playerid, gPTDs[playerid][20]);
        PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 163.9 * gPProgress[playerid] / 100.0, 1.7);
        PlayerTextDrawShow(playerid, gPTDs[playerid][20]);

        if ((gPProgress[playerid] & 3) == 0) {
            if (gPFileIndex[playerid] >= sizeof kFiles)
                gPFileIndex[playerid] = 0;

            PlayerTextDrawSetString(playerid, gPTDs[playerid][17], kFiles[gPFileIndex[playerid]]);

            gPFileIndex[playerid] += 1;
        }
    }
}

static CreateTDs(playerid) {
    gPTDs[playerid][0] = CreatePlayerTextDraw(playerid, -16.000, -2.000, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][0], 0.300, 58.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][0], -1);
    PlayerTextDrawUseBox(playerid, gPTDs[playerid][0], true);
    PlayerTextDrawBoxColour(playerid, gPTDs[playerid][0], 252711423);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][0], 1);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][0], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][0], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][0], true);

    gPTDs[playerid][1] = CreatePlayerTextDraw(playerid, 578.398, 22.299, "WINS");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][1], 0.409, 1.939);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][1], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][1], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][1], true);

    gPTDs[playerid][2] = CreatePlayerTextDraw(playerid, 595.299, 40.398, "R_O_L_E_P_L_A_Y");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][2], 0.118, 0.629);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][2], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][2], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][2], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][2], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][2], true);

    gPTDs[playerid][3] = CreatePlayerTextDraw(playerid, 373.000, 110.000, "CARREGANDO");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][3], 0.179, 0.939);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][3], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][3], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][3], true);

    gPTDs[playerid][4] = CreatePlayerTextDraw(playerid, 372.699, 117.097, "RECURSOS");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][4], 0.307, 1.588);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][4], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][4], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][4], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][4], true);

    gPTDs[playerid][5] = CreatePlayerTextDraw(playerid, 579.799, 104.598, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][5], 27.197, 31.600);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][5], 252711423);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][5], true);

    gPTDs[playerid][6] = CreatePlayerTextDraw(playerid, 581.700, 106.399, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][6], 23.697, 28.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][6], 1296977919);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][6], true);

    gPTDs[playerid][7] = CreatePlayerTextDraw(playerid, 583.700, 108.800, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][7], 19.899, 23.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][7], 252711423);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][7], true);

    gPTDs[playerid][8] = CreatePlayerTextDraw(playerid, 589.598, 117.197, "_");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][8], 0.119, 0.638);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][8], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][8], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][8], true);

    gPTDs[playerid][9] = CreatePlayerTextDraw(playerid, 378.000, 150.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][9], 218.000, 98.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][9], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][9], true);

    gPTDs[playerid][10] = CreatePlayerTextDraw(playerid, 370.700, 142.300, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][10], 14.597, 17.499);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][10], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][10], true);

    gPTDs[playerid][11] = CreatePlayerTextDraw(playerid, 589.598, 142.300, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][11], 14.597, 17.499);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][11], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][11], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][11], true);

    gPTDs[playerid][12] = CreatePlayerTextDraw(playerid, 370.700, 239.300, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][12], 14.597, 17.499);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][12], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][12], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][12], true);

    gPTDs[playerid][13] = CreatePlayerTextDraw(playerid, 589.598, 239.300, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][13], 14.597, 17.499);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][13], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][13], true);

    gPTDs[playerid][14] = CreatePlayerTextDraw(playerid, 378.000, 145.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][14], 218.000, 108.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][14], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][14], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][14], true);

    gPTDs[playerid][15] = CreatePlayerTextDraw(playerid, 373.097, 150.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][15], 228.899, 98.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][15], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][15], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][15], true);

    gPTDs[playerid][16] = CreatePlayerTextDraw(playerid, 550.697, 152.798, "0%");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][16], 0.479, 2.209);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][16], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][16], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][16], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][16], true);

    gPTDs[playerid][17] = CreatePlayerTextDraw(playerid, 517.898, 190.998, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][17], 0.137, 0.787);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][17], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][17], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][17], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][17], true);

    gPTDs[playerid][18] = CreatePlayerTextDraw(playerid, 593.700, 117.300, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][18], 20.000, 16.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][18], 252711423);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][18], true);

    gPTDs[playerid][19] = CreatePlayerTextDraw(playerid, 426.000, 210.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][19], 163.899, 1.700);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][19], 353703423);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][19], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][19], true);

    gPTDs[playerid][20] = CreatePlayerTextDraw(playerid, 426.000, 210.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][20], 3.698, 1.700);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][20], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][20], true);

    gPTDs[playerid][21] = CreatePlayerTextDraw(playerid, 319.100, 138.000, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][21], 174.000, 178.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][21], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][21], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][21], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][21], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][21], 123);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][21], 0.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][21], 0, 0);

    gPTDs[playerid][22] = CreatePlayerTextDraw(playerid, 375.600, 253.498, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][22], 68.000, 82.597);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][22], 252711423);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][22], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][22], true);

    gPTDs[playerid][23] = CreatePlayerTextDraw(playerid, 486.898, 215.199, "Em breve, voce estara se conectando a uma das maiores");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][23], 0.108, 0.749);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][23], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][23], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][23], true);

    gPTDs[playerid][24] = CreatePlayerTextDraw(playerid, 526.997, 222.298, "comunidades de roleplay do SA:MP");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][24], 0.108, 0.749);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][24], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][24], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][24], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][24], true);

    gPTDs[playerid][25] = CreatePlayerTextDraw(playerid, 373.398, 265.299, "WINS Roleplay");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][25], 0.108, 0.708);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][25], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][25], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][25], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][25], true);

    gPTDs[playerid][26] = CreatePlayerTextDraw(playerid, 400.699, 265.299, "desde 2024 elevando o padrao de inovacao");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][26], 0.108, 0.708);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][26], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][26], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][26], true);

    gPTDs[playerid][27] = CreatePlayerTextDraw(playerid, 481.398, 265.299, "e diversao no universo do SA:MP");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][27], 0.108, 0.708);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][27], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][27], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][27], true);

    gPTDs[playerid][28] = CreatePlayerTextDraw(playerid, 543.098, 265.299, "ROLEPLAY");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][28], 0.108, 0.699);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][28], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][28], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][28], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][28], true);

    gPTDs[playerid][29] = CreatePlayerTextDraw(playerid, 377.000, 288.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][29], 73.299, 16.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][29], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][29], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][29], true);

    gPTDs[playerid][30] = CreatePlayerTextDraw(playerid, 371.398, 281.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][30], 11.500, 13.300);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][30], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][30], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][30], true);

    gPTDs[playerid][31] = CreatePlayerTextDraw(playerid, 444.799, 281.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][31], 11.500, 13.300);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][31], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][31], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][31], true);

    gPTDs[playerid][32] = CreatePlayerTextDraw(playerid, 371.398, 298.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][32], 11.500, 13.300);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][32], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][32], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][32], true);

    gPTDs[playerid][33] = CreatePlayerTextDraw(playerid, 444.799, 298.398, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][33], 11.500, 13.300);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][33], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][33], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][33], true);

    gPTDs[playerid][34] = CreatePlayerTextDraw(playerid, 377.000, 283.597, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][34], 73.299, 25.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][34], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][34], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][34], true);

    gPTDs[playerid][35] = CreatePlayerTextDraw(playerid, 373.199, 288.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][35], 81.197, 16.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][35], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][35], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][35], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][35], true);

    gPTDs[playerid][36] = CreatePlayerTextDraw(playerid, 412.497, 290.799, "discord.gg/wins");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][36], 0.179, 1.029);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][36], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][36], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][36], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][36], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][36], true);

    gPTDs[playerid][37] = CreatePlayerTextDraw(playerid, 18.000, 152.000, "BEM-VINDO AO SERVIDOR");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][37], 0.179, 0.939);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][37], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][37], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][37], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][37], true);

    gPTDs[playerid][38] = CreatePlayerTextDraw(playerid, 17.697, 159.098, "WINS ROLEPLAY");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][38], 0.307, 1.588);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][38], 242482943);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][38], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][38], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][38], true);

    gPTDs[playerid][39] = CreatePlayerTextDraw(playerid, 18.000, 188.000, "Updates:");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][39], 0.128, 0.828);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][39], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][39], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][39], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][39], true);

    gPTDs[playerid][40] = CreatePlayerTextDraw(playerid, 18.000, 196.598, "- Novo inventario");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][40], 0.108, 0.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][40], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][40], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][40], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][40], true);

    gPTDs[playerid][41] = CreatePlayerTextDraw(playerid, 18.000, 203.498, "- Novo hud");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][41], 0.108, 0.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][41], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][41], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][41], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][41], true);

    gPTDs[playerid][42] = CreatePlayerTextDraw(playerid, 18.000, 210.199, "- Correcoes de bugs");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][42], 0.108, 0.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][42], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][42], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][42], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][42], true);

    gPTDs[playerid][43] = CreatePlayerTextDraw(playerid, 18.000, 216.899, "" /* "- New Interface" */);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][43], 0.108, 0.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][43], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][43], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][43], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][43], true);

    gPTDs[playerid][44] = CreatePlayerTextDraw(playerid, 18.000, 223.399, "" /* "- New Interface" */);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][44], 0.108, 0.799);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][44], -1869573889);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][44], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][44], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][44], true);

    gPTDs[playerid][45] = CreatePlayerTextDraw(playerid, 17.899, 237.100, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][45], 71.000, 2.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][45], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][45], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][45], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][45], true);

    gPTDs[playerid][46] = CreatePlayerTextDraw(playerid, 17.899, 241.300, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][46], 50.900, 2.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][46], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][46], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][46], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][46], true);

    gPTDs[playerid][47] = CreatePlayerTextDraw(playerid, 17.899, 245.199, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][47], 12.899, 2.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][47], 421141503);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][47], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][47], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][47], true);

    gPTDs[playerid][48] = CreatePlayerTextDraw(playerid, 454.000, 330.000, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][48], 286.000, 158.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][48], 242482725);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][48], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][48], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][48], true);

    gPTDs[playerid][49] = CreatePlayerTextDraw(playerid, -66.000, 130.000, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][49], 286.000, -144.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][49], 242482725);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][49], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][49], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][49], true);
}
