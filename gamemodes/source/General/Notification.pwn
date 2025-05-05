/*---------------------------------------------------------------------------------------------
 *  File: General/Notification.pwn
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

static PlayerText:gPTDs[MAX_PLAYERS][kNotification_MaxPerPlayer][27];
static gPTimers[MAX_PLAYERS][kNotification_MaxPerPlayer];
static gPNextID[MAX_PLAYERS];

static WrapText(const input[], output[], maxLineLength) {
    static word[64];

    new inputIndex;
    new outputIndex;
    new lineLength;
    new wordLength;
    new chr;

    for (;;) {
        chr = input[inputIndex];

        if (chr != ' ' && chr != EOS) {
            word[wordLength] = chr;

            ++wordLength;
            ++inputIndex;

            continue;
        }

        if (chr == ' ') {
            ++inputIndex;

            while (input[inputIndex] == ' ')
                ++inputIndex;
        }

        if (lineLength + wordLength >= maxLineLength) {
            if (wordLength <= maxLineLength) {
                output[outputIndex++] = '~';
                output[outputIndex++] = 'n';
                output[outputIndex++] = '~';

                for (new i; i < wordLength; ++i, ++outputIndex)
                    output[outputIndex] = word[i];

                lineLength = wordLength;
            }
            else {
                if (lineLength != 0) {
                    ++lineLength;
                    output[outputIndex++] = ' ';
                }

                new wordIndex;

                do {
                    for (new i; i < maxLineLength - lineLength; ++i, ++wordIndex, ++outputIndex)
                        output[outputIndex] = word[wordIndex];

                    output[outputIndex++] = '~';
                    output[outputIndex++] = 'n';
                    output[outputIndex++] = '~';

                    wordLength -= maxLineLength - lineLength;
                    lineLength = 0;
                } while (lineLength + wordLength > maxLineLength);

                for (new i; i < wordLength; ++i, ++wordIndex, ++outputIndex)
                    output[outputIndex] = word[wordIndex];

                lineLength = wordLength;
            }
        }
        else {
            if (lineLength != 0) {
                ++lineLength;
                output[outputIndex++] = ' ';
            }

            for (new i; i < wordLength; ++i, ++outputIndex)
                output[outputIndex] = word[i];

            lineLength += wordLength;
        }

        wordLength = 0;

        if (chr == EOS)
            break;
    }

    output[outputIndex] = EOS;
}

hook OnPlayerDisconnect(playerid) {
    for (new i; i < kNotification_MaxPerPlayer; ++i) {
        if (gPTimers[playerid][i] == 0)
            continue;

        DeletePreciseTimer(gPTimers[playerid][i]);
        gPTimers[playerid][i] = 0;
    }

    return 1;
}

static Notification_ShowEx(playerid, eNotificationKind:kind, const message[]) {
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

    CreateTDs(playerid, slotID, message);

    switch (kind) {
        case eNotificationKind_Info: {
            PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][17], 0x0E73FE20);
            PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][18], 0x0E73FEFF);
            PlayerTextDrawSetString(playerid, gPTDs[playerid][slotID][21], "Informacao");
        }

        case eNotificationKind_Error: {
            PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][17], 0xFF002820);
            PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][18], 0xFF0028FF);
            PlayerTextDrawSetString(playerid, gPTDs[playerid][slotID][21], "Erro");
        }

        case eNotificationKind_Success: {
            PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][17], 0x71D04520);
            PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][18], 0x71D045FF);
            PlayerTextDrawSetString(playerid, gPTDs[playerid][slotID][21], "Sucesso");
        }
    }

    for (new i; i < sizeof gPTDs[][]; ++i)
        PlayerTextDrawShow(playerid, gPTDs[playerid][slotID][i]);

    gPTimers[playerid][slotID] = SetPreciseTimer("Notification_Destroy", 6000, false, "ii", playerid, slotID);

    return 1;
}

Notification_Show(playerid, eNotificationKind:kind, const message[], ...) {
    static wrappedText[96 * 2];

    if (YSI_CheckNumargs__(3)) {
        WrapText(message, wrappedText, 30);
    }
    else {
        static buf[96];
        format(buf, sizeof buf, message, ___(3));
        WrapText(buf, wrappedText, 30);
    }

    return Notification_ShowEx(playerid, kind, wrappedText);
}

PUBLIC:Notification_Destroy(playerid, slotID) {
    for (new i; i < sizeof gPTDs[][]; ++i)
        PlayerTextDrawDestroy(playerid, gPTDs[playerid][slotID][i]);

    gPTimers[playerid][slotID] = 0;

    if (slotID == 0)
        gPNextID[playerid] = 0;
}

Notification_ShowInRange(Float:x, Float:y, Float:z, Float:range, eNotificationKind:kind, const message[], ...) {
    static wrappedText[96 * 2];

    if (YSI_CheckNumargs__(3)) {
        WrapText(message, wrappedText, 30);
    }
    else {
        static buf[96];
        format(buf, sizeof buf, message, ___(3));
        WrapText(buf, wrappedText, 30);
    }

    foreach (new i : Player) {
        if (GetPlayerDistanceFromPoint(i, x, y, z) < range)
            continue;

        Notification_ShowEx(i, kind, wrappedText);
    }

    return 1;
}

static CreateTDs(playerid, slotID, const text[]) {
    gPTDs[playerid][slotID][0] = CreatePlayerTextDraw(playerid, 506.000, 135.0 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][0], 96.097, 27.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][0], 421207295);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][0], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][0], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][0], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][0], true);

    gPTDs[playerid][slotID][1] = CreatePlayerTextDraw(playerid, 498.600, 127.8 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][1], 13.699, 16.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][1], 421207295);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][1], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][1], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][1], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][1], true);

    gPTDs[playerid][slotID][2] = CreatePlayerTextDraw(playerid, 595.299, 127.8 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][2], 13.699, 16.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][2], 421207295);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][2], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][2], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][2], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][2], true);

    gPTDs[playerid][slotID][3] = CreatePlayerTextDraw(playerid, 498.600, 152.8 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][3], 13.699, 16.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][3], 421207295);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][3], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][3], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][3], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][3], true);

    gPTDs[playerid][slotID][4] = CreatePlayerTextDraw(playerid, 595.299, 152.8 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][4], 13.699, 16.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][4], 421207295);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][4], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][4], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][4], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][4], true);

    gPTDs[playerid][slotID][5] = CreatePlayerTextDraw(playerid, 506.000, 130.499 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][5], 96.097, 36.098);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][5], 421207295);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][5], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][5], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][5], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][5], true);

    gPTDs[playerid][slotID][6] = CreatePlayerTextDraw(playerid, 501.000, 135.0 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][6], 105.597, 27.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][6], 421207295);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][6], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][6], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][6], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][6], true);

    gPTDs[playerid][slotID][7] = CreatePlayerTextDraw(playerid, 595.299, 127.8 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][7], 13.699, 16.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][7], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][7], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][7], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][7], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][7], true);

    gPTDs[playerid][slotID][8] = CreatePlayerTextDraw(playerid, 595.299, 152.8 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][8], 13.699, 16.599);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][8], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][8], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][8], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][8], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][8], true);

    gPTDs[playerid][slotID][9] = CreatePlayerTextDraw(playerid, 602.000, 130.499 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][9], -17.200, 35.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][9], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][9], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][9], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][9], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][9], true);

    gPTDs[playerid][slotID][10] = CreatePlayerTextDraw(playerid, 597.000, 135.0 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][10], 9.498, 27.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][10], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][10], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][10], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][10], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][10], true);

    gPTDs[playerid][slotID][11] = CreatePlayerTextDraw(playerid, 577.098, 143.999 + 40.0 * slotID, "/");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][11], 0.587, 2.437);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][11], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][11], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][11], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][11], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][11], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][11], true);

    gPTDs[playerid][slotID][12] = CreatePlayerTextDraw(playerid, 577.098, 153.399 + 40.0 * slotID, "/");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][12], 0.587, -2.480);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][12], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][12], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][12], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][12], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][12], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][12], true);

    gPTDs[playerid][slotID][13] = CreatePlayerTextDraw(playerid, 585.098, 149.0 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][13], -2.200, 17.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][13], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][13], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][13], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][13], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][13], true);

    gPTDs[playerid][slotID][14] = CreatePlayerTextDraw(playerid, 583.098, 166.1 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][14], -2.400, -9.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][14], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][14], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][14], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][14], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][14], true);

    gPTDs[playerid][slotID][15] = CreatePlayerTextDraw(playerid, 585.098, 130.7 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][15], -2.200, 17.500);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][15], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][15], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][15], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][15], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][15], true);

    gPTDs[playerid][slotID][16] = CreatePlayerTextDraw(playerid, 583.098, 140.598 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][16], -2.400, -9.899);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][16], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][16], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][16], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][16], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][16], true);

    gPTDs[playerid][slotID][17] = CreatePlayerTextDraw(playerid, 585.200, 137.0 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][17], 19.399, 23.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][17], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][17], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][17], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][17], true);

    gPTDs[playerid][slotID][18] = CreatePlayerTextDraw(playerid, 587.500, 139.6 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][18], 14.899, 18.000);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][18], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][18], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][18], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][18], true);

    gPTDs[playerid][slotID][19] = CreatePlayerTextDraw(playerid, 594.000, 143.8 + 40.0 * slotID, "!");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][19], 0.187, 0.949);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][19], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][19], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][19], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][19], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][19], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][19], true);

    gPTDs[playerid][slotID][20] = CreatePlayerTextDraw(playerid, 504.199, 146.499 + 40.0 * slotID, "PARTICLE:lamp_shad_64");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][20], 72.000, 19.697);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][20], -247);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][20], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][20], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][20], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][20], true);

    gPTDs[playerid][slotID][21] = CreatePlayerTextDraw(playerid, 505.799, 134.3 + 40.0 * slotID, "");
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][21], 0.170, 1.039);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][21], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][21], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][21], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][21], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][21], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][21], true);

    gPTDs[playerid][slotID][22] = CreatePlayerTextDraw(playerid, 505.799, 146.0 + 40.0 * slotID, text);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][22], 0.108, 0.689);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][22], -1313754625);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][22], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][22], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][22], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][22], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][22], true);

    gPTDs[playerid][slotID][23] = CreatePlayerTextDraw(playerid, 584.000, 124.598 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][23], 9.798, 11.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][23], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][23], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][23], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][23], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][23], true);

    gPTDs[playerid][slotID][24] = CreatePlayerTextDraw(playerid, 589.599, 126.399 + 40.0 * slotID, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][24], 7.298, 7.798);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][24], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][24], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][24], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][24], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][24], true);

    gPTDs[playerid][slotID][25] = CreatePlayerTextDraw(playerid, 591.799, 124.598 + 40.0 * slotID, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, gPTDs[playerid][slotID][25], 9.798, 11.298);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][25], -1);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][25], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][25], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][25], 255);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][25], true);

    gPTDs[playerid][slotID][26] = CreatePlayerTextDraw(playerid, 593.099, 126.799 + 40.0 * slotID, "%d", slotID + 1);
    PlayerTextDrawLetterSize(playerid, gPTDs[playerid][slotID][26], 0.118, 0.708);
    PlayerTextDrawAlignment(playerid, gPTDs[playerid][slotID][26], TEXT_DRAW_ALIGN_CENTER);
    PlayerTextDrawColour(playerid, gPTDs[playerid][slotID][26], 690828031);
    PlayerTextDrawSetShadow(playerid, gPTDs[playerid][slotID][26], 0);
    PlayerTextDrawSetOutline(playerid, gPTDs[playerid][slotID][26], 0);
    PlayerTextDrawBackgroundColour(playerid, gPTDs[playerid][slotID][26], 150);
    PlayerTextDrawFont(playerid, gPTDs[playerid][slotID][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, gPTDs[playerid][slotID][26], true);
}
