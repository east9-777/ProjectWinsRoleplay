/*---------------------------------------------------------------------------------------------
 *  File: Player/Character/Main.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static ShowServerMessage(playerid, const msg[]) {
    static buf[144 + 1];

    new msgLen = strlen(msg);
    new padding = (96 - 4 - msgLen) / 2;

    new bufIndex;
    buf[bufIndex++] = '|';
    buf[bufIndex++] = ' ';

    if (padding > 0) {
        for (new j; j < padding; ++j, ++bufIndex)
            buf[bufIndex] = ' ';

        for (new j; j < msgLen; ++j, ++bufIndex)
            buf[bufIndex] = msg[j];

        for (new j; j < padding; ++j, ++bufIndex)
            buf[bufIndex] = ' ';
    }

    buf[bufIndex++] = ' ';
    buf[bufIndex++] = '|';
    buf[bufIndex] = EOS;

    SendClientMessage(playerid, COLOUR_WARNING, "================================================================================================");
    SendClientMessage(playerid, COLOUR_WARNING, buf);
    SendClientMessage(playerid, COLOUR_WARNING, "================================================================================================");

    return 1;
}

Character_LoadToPlayer(playerid, charDBID) {
    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "SELECT * FROM Characters WHERE ID=%d;",
        charDBID
    );

    mysql_tquery(gDBHandle, gQuery, "Character_OnCharLoaded", "ii", playerid, charDBID);
}

static SaveCommonData(playerid) {
    new Float:health, Float:armour;
    new Float:rZ;
    new Float:x, Float:y, Float:z;

    GetPlayerHealth(playerid, health);
    GetPlayerHealth(playerid, armour);
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, rZ);

    if (health > 100.0)
        health = 100.0;

    if (armour > 100.0)
        armour = 100.0;

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "UPDATE Characters SET Money=%d,Health=%f,Armour=%f,Hunger=%d,Thirst=%d,Skin=%d,PosX=%f,PosY=%f,PosZ=%f,RotZ=%f,Intr=%d,World=%d,XP=%d,HouseID=%d,JobID=%d,VehicleCount=%d WHERE ID=%d;",
        gPlayers[playerid][sPlayer_Money],
        health,
        armour,
        gPlayers[playerid][sPlayer_Hunger],
        gPlayers[playerid][sPlayer_Thirst],
        gPlayers[playerid][sPlayer_Skin],
        x, y, z, rZ,
        GetPlayerInterior(playerid),
        GetPlayerVirtualWorld(playerid),
        gPlayers[playerid][sPlayer_XP],
        gPlayers[playerid][sPlayer_HouseID],
        gPlayers[playerid][sPlayer_JobID],
        gPlayers[playerid][sPlayer_VehicleCount],
        gPlayers[playerid][sPlayer_CharDBID]
    );

    mysql_tquery(gDBHandle, gQuery);

    return 1;
}

PUBLIC:Character_OnCharLoaded(playerid, charDBID) {
    if (gPCharActor[playerid] != INVALID_ACTOR_ID)
        DestroyActor(gPCharActor[playerid]);

    if (gPCharNameLabel[playerid] != INVALID_STREAMER_ID)
        DestroyDynamic3DTextLabel(gPCharNameLabel[playerid]);

    new Float:health, Float:armour;

    new Float:x, Float:y, Float:z;
    new Float:rotZ;
    new interior;
    new world;

    new money;

    cache_get_value_int(0, "ID", gPlayers[playerid][sPlayer_CharDBID]);
    cache_get_value(0, "Name", gPlayers[playerid][sPlayer_CharName]);
    cache_get_value_int(0, "Skin", gPlayers[playerid][sPlayer_Skin]);
    cache_get_value_int(0, "Money", money);
    cache_get_value_float(0, "Health", health);
    cache_get_value_float(0, "Armour", armour);
    cache_get_value_int(0, "Hunger", gPlayers[playerid][sPlayer_Hunger]);
    cache_get_value_int(0, "Thirst", gPlayers[playerid][sPlayer_Thirst]);
    cache_get_value_float(0, "PosX", x);
    cache_get_value_float(0, "PosY", y);
    cache_get_value_float(0, "PosZ", z);
    cache_get_value_float(0, "RotZ", rotZ);
    cache_get_value_int(0, "Intr", interior);
    cache_get_value_int(0, "World", world);
    cache_get_value_int(0, "XP", gPlayers[playerid][sPlayer_XP]);
    cache_get_value_int(0, "HouseID", gPlayers[playerid][sPlayer_HouseID]);
    cache_get_value_int(0, "JobID", gPlayers[playerid][sPlayer_JobID]);
    cache_get_value_int(0, "VehicleCount", gPlayers[playerid][sPlayer_VehicleCount]);
    cache_get_value_int(0, "OrgID", gPlayers[playerid][sPlayer_OrgID]);
    cache_get_value_int(0, "OrgLevel", gPlayers[playerid][sPlayer_OrgLevel]);
    cache_get_value_int(0, "HasRG", gPlayers[playerid][sPlayer_HasRG]);
    cache_get_value_int(0, "HasCNH", gPlayers[playerid][sPlayer_HasCNH]);
    cache_get_value(0, "Tag", gPlayers[playerid][sPlayer_CustomTagText]);

    gPlayers[playerid][sPlayer_VehiclesSpawnedCount] = 0;

    SetPlayerHealth(playerid, health);
    SetPlayerArmour(playerid, armour);

    ResetPlayerMoneyVisual(playerid);
    GivePlayerMoney(playerid, money);

    SpawnLocation_Show(playerid, x, y, z, rotZ, interior, world); 

    /* -------------------------------- Server Message -------------------------------- */

    cache_get_value(0, "Msg", gHugeBuffer, kHugeBufferLength);

    if (gHugeBuffer[0] != EOS) {
        ShowServerMessage(playerid, gHugeBuffer);
        mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Characters SET Msg='' WHERE ID=%d", charDBID);
        mysql_tquery(gDBHandle, gQuery);
    }

    return 1;
}

static ShowUserInterface(playerid, bool:updateCamera) {
    gPCharActor[playerid] = CreateActor(26, 1641.3059, -2278.5476, 675.1898, 270.8412);
    SetActorVirtualWorld(gPCharActor[playerid], kWorld_InvisibleID);

    gPCharNameLabel[playerid] = CreateDynamic3DTextLabel(
        "",
        COLOUR_WHITE,
        1641.3059, -2278.5476, 676.2, 300.0,
        .worldid = World_GetIDForPlayer(playerid)
    );

    SetPlayerVirtualWorld(playerid, World_GetIDForPlayer(playerid));
    SetPlayerInterior(playerid, 0);
    Streamer_Update(playerid);

    if (updateCamera) {
        TogglePlayerSpectating(playerid, true);

        // Using the camera functions directly after enabling spectator mode doesn't work.
        // https://www.open.mp/docs/scripting/functions/SetPlayerCameraPos
        SetPreciseTimer("OfH3HQ8W4I8ekR9D", 50, false, "i", playerid);
    }

    CharacterSelector_Show(playerid);
}

PUBLIC:OfH3HQ8W4I8ekR9D(playerid) {
    SetPlayerPos(playerid, 1641.3059, -2278.5476, 675.1898);
    SetPlayerCameraPos(playerid, 1648.297485, -2282.415283, 675.666137);
    SetPlayerCameraLookAt(playerid, 1643.929809, -2279.984863, 675.795349);
}

hook OnLoadingScreenComplete(playerid) {
    // Preload the scene.
    OfH3HQ8W4I8ekR9D(playerid);
}

hook OnDatabaseLoaded() {
    mysql_query_file(gDBHandle, "SQL/Character.sql");

    return 1;
}

hook OnPlayerLoginDisconnect(playerid) {
    if (gPlayers[playerid][sPlayer_CharDBID]) {
        SaveCommonData(playerid);
        CallLocalFunction("OnPlayerCharUnloaded", "i", playerid);
    }

    return 1;
}

hook OnPlayerLogin(playerid) {
    ShowUserInterface(playerid, false);

    return 1;
}

hook OnPlayerDisconnect(playerid) {
    if (gPCharActor[playerid] != INVALID_ACTOR_ID)
        DestroyActor(gPCharActor[playerid]);

    if (gPCharNameLabel[playerid] != INVALID_STREAMER_ID)
        DestroyDynamic3DTextLabel(gPCharNameLabel[playerid]);

    return 1;
}

hook SaveAll() {
    foreach (new playerid : Player) {
        if (gPlayers[playerid][sPlayer_CharDBID] != kCharacter_InvalidDBID)
            SaveCommonData(playerid);
    }

    return 1;
}

CMD:personagem(playerid) {
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        format(gHugeBuffer, kHugeBufferLength, "* %s entrou no menu de personagem.", gPlayers[playerid][sPlayer_CharName]);
        Chat_SendLocal(COLOUR_WINS, gHugeBuffer, x, y, z, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));    
    }
    
    SaveCommonData(playerid);
    CallLocalFunction("OnPlayerCharUnloaded", "i", playerid);

    gPlayers[playerid][sPlayer_CharDBID] = kCharacter_InvalidDBID;

    ClearChatForPlayer(playerid);
    ShowUserInterface(playerid, true);

    return 1;
}
