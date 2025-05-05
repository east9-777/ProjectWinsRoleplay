/*---------------------------------------------------------------------------------------------
 *  File: Inventory/ItemNotification.pwn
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

static PlayerText:gPTDs[MAX_PLAYERS][kNotification_MaxPerPlayer][7];
static gPTimers[MAX_PLAYERS][kNotification_MaxPerPlayer];
static gPNextID[MAX_PLAYERS];

hook OnPlayerLoginDisconnect(playerid) {
    for (new i; i < kNotification_MaxPerPlayer; ++i) {
        if (gPTimers[playerid][i] == 0)
            continue;

        DeletePreciseTimer(gPTimers[playerid][i]);
        gPTimers[playerid][i] = 0;
    }

    return 1;
}

InventoryItemNotification_Show(playerid, item, amount, colour, const msg[]) {
    new slotID = gPNextID[playerid];

    if (slotID + 1 >= kNotification_MaxPerPlayer)
        gPNextID[playerid] = 0;
    else
        gPNextID[playerid] += 1;

    if (gPTimers[playerid][slotID] != 0) {
        DeletePreciseTimer(gPTimers[playerid][slotID]);

        for (new i; i < sizeof gPTDs[][]; ++i)
            PlayerTextDrawDestroy(playerid, gPTDs[playerid][slotID][i]);
    }

    CreateTDs(playerid, slotID, item, amount, colour, msg);

    for (new i; i < sizeof gPTDs[][]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][slotID][i]);

    gPTimers[playerid][slotID] = SetPreciseTimer("_InvItemNotification_Destroy", 6000, false, "ii", playerid, slotID);

    return 1;
}

PUBLIC:_InvItemNotification_Destroy(playerid, slotID) {
    for (new i; i < sizeof gPTDs[][]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][slotID][i]);

    gPTimers[playerid][slotID] = 0;

    if (slotID < gPNextID[playerid])
        gPNextID[playerid] = slotID;
}

static CreateTDs(playerid, slotID, item, amount, colour, const msg[]) {
    new itemPreviewModel;
    new Float:itemPreviewRotX;
    new Float:itemPreviewRotY;
    new Float:itemPreviewRotZ;
    new Float:itemPreviewZoom;

    Item_GetPreview(item, itemPreviewModel, itemPreviewRotX, itemPreviewRotY, itemPreviewRotZ, itemPreviewZoom);

    gPTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, -12.000, 182.000 + slotID * 43.0, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][0], 101.299, 27.700);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][0], colour);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][0], true);

    gPTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, -12.000, 213.300 + slotID * 43.0, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][1], 101.299, -26.999);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][1], colour);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][1], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][1], true);

    gPTDs[playerid][slotID][2] = CreatePlayerTextDraw(playerid, 54.299, 174.300 + slotID * 43.0, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][2], 41.098, 45.999);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][2], 255);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][2], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][2], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][2], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][slotID][2], itemPreviewModel);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][slotID][2], -35.500, 0.000, 45.000, 1.399);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][slotID][2], 0, 0);

    gPTDs[playerid][slotID][3] = CreatePlayerTextDraw(playerid, 55.598, 173.300 + slotID * 43.0, "_");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][3], 41.098, 45.999);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][3], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][3], 0);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][3], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][3], false);
    PlayerTextDrawSetPreviewModel(playerid, gPTDs[playerid][slotID][3], itemPreviewModel);
    PlayerTextDrawSetPreviewRot(playerid, gPTDs[playerid][slotID][3], -35.500, 0.000, 45.000, 1.399);
    PlayerTextDrawSetPreviewVehicleColours(playerid, gPTDs[playerid][slotID][3], 0, 0);

    gPTDs[playerid][slotID][4] = CreatePlayerTextDraw(playerid, 7.899, 188.899 + slotID * 43.0, msg);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][4], 0.128, 0.819);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][4], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][4], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][4], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][4], true);

    gPTDs[playerid][slotID][5] = CreatePlayerTextDraw(playerid, 8.298, 197.399 + slotID * 43.0, Item_GetName(item));
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][5], 0.100, 0.819);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][5], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][5], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][5], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][5], true);

    gPTDs[playerid][slotID][6] = CreatePlayerTextDraw(playerid, 56.597, 188.600 + slotID * 43.0, "%dx", amount);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][6], 0.108, 0.680);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][6], TEXT_DRAW_ALIGN_RIGHT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][6], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][6], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][6], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][6], true);
}
