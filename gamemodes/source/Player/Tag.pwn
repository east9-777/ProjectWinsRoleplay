/*---------------------------------------------------------------------------------------------
 *  File: Player/Tag.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

/* -------------------------------------------------------------------------------- */

static enum sTagClass {
    sTagClass_VfnSetToPlayer[31 + 1],
    sTagClass_Priority,
}

static const kTagClasses[ePlayerTagID][sTagClass] = {
    {
        "PlayerTag_Rookie",
        1
    },
    {
        "PlayerTag_Custom",
        2
    },
    {
        "PlayerTag_Admin",
        3
    },
    {
        "PlayerTag_AFK",
        1000
    }
};

static Tag_SetToPlayer(ePlayerTagID:tagID, playerid) {
    gPlayers[playerid][sPlayer_CurTagID] = tagID;

    // TODO: Explain why.
    return CallLocalFunction(kTagClasses[tagID][sTagClass_VfnSetToPlayer], "i", playerid);
}

/* -------------------------------------------------------------------------------- */

static ePlayerTagID:gPTags[MAX_PLAYERS][kPlayer_MaxNumTags];
static gPCurTagPriority[MAX_PLAYERS];

static GetHighPriorityTagIndex(playerid) {
    new highPriority;
    new highPriorityTagIndex = -1;

    new ePlayerTagID:tagID = kPlayerTagID_Invalid;

    for (new i; i != kPlayer_MaxNumTags; ++i) {
        if (gPTags[playerid][i] == kPlayerTagID_Invalid)
            continue;

        tagID = gPTags[playerid][i];

        if (kTagClasses[tagID][sTagClass_Priority] >= highPriority) {
            highPriority = kTagClasses[tagID][sTagClass_Priority];
            highPriorityTagIndex = i;
        }
    }

    return highPriorityTagIndex;
}

PlayerTag_Push(playerid, ePlayerTagID:tagID) {
    new index = -1;

    for (new i; i != kPlayer_MaxNumTags; ++i) {
        if (gPTags[playerid][i] != kPlayerTagID_Invalid)
            continue;

        index = i;
        break;
    }

    if (index == -1)
        return 0;

    gPTags[playerid][index] = tagID;

    if (kTagClasses[tagID][sTagClass_Priority] >= gPCurTagPriority[playerid]) {
        gPCurTagPriority[playerid] = kTagClasses[tagID][sTagClass_Priority];
        Tag_SetToPlayer(tagID, playerid);
    }

    return 1;
}

PlayerTag_Remove(playerid, ePlayerTagID:tagID) {
    for (new i; i != kPlayer_MaxNumTags; ++i) {
        if (i == -1 || gPTags[playerid][i] != tagID)
            continue;

        gPTags[playerid][i] = kPlayerTagID_Invalid;
        break;
    }

    new index = GetHighPriorityTagIndex(playerid);

    if (index == -1) {
        gPCurTagPriority[playerid] = 0;
        gPlayers[playerid][sPlayer_CurTagID] = kPlayerTagID_Invalid;
        UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_TagLabel], COLOUR_WHITE, "");
    }
    else {
        new ePlayerTagID:newTagID = gPTags[playerid][index];
        gPCurTagPriority[playerid] = kTagClasses[newTagID][sTagClass_Priority];
        Tag_SetToPlayer(newTagID, playerid);
    }
}

hook OnPlayerLogin(playerid) {
    gPlayers[playerid][sPlayer_TagLabel] = CreateDynamic3DTextLabel("", COLOUR_WHITE, 0, 0, 0.4, 10.0, .attachedplayer = playerid, .testlos = 1);

    for (new i; i < kPlayer_MaxNumTags; ++i)
        gPTags[playerid][i] = kPlayerTagID_Invalid;
    
    gPCurTagPriority[playerid] = 0;
    gPlayers[playerid][sPlayer_CurTagID] = kPlayerTagID_Invalid;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    if (gPlayers[playerid][sPlayer_CurTagID] != kPlayerTagID_Invalid)
        UpdateDynamic3DTextLabelText(gPlayers[playerid][sPlayer_TagLabel], COLOUR_WHITE, "");

    for (new i; i < kPlayer_MaxNumTags; ++i)
        gPTags[playerid][i] = kPlayerTagID_Invalid;
    
    gPCurTagPriority[playerid] = 0;
    gPlayers[playerid][sPlayer_CurTagID] = kPlayerTagID_Invalid;

    return 1;
}

hook OnPlayerLoginDisconnect(playerid) {
    DestroyDynamic3DTextLabel(gPlayers[playerid][sPlayer_TagLabel]);

    return 1;
}
