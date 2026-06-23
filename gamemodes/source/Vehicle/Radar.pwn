#include <YSI\YSI_Coding\y_hooks>
/*
#if defined kHugeBufferLength
    #undef kHugeBufferLength
#endif
#define kHugeBufferLength 256
#define COLOUR_PLAYBEST 0xFFFFFFFF
#define COLOUR_PLAYBEST_CODE "FFFFFF"
*/
#define MAX_RADAR 50
#define INVALID_RADAR_ID -1
enum sRadarData {
    sRadar_ID,
    sRadar_Limit,
    Float:sRadar_PosX,
    Float:sRadar_PosY,
    Float:sRadar_PosZ,
    Float:sRadar_Range,
    sRadar_TextID,
    sRadar_ObjectID,
    sRadar_AreaID
}

new bool:EditRadarObject[MAX_PLAYERS] = false;
new gRadar[MAX_RADAR][sRadarData];

hook OnDatabaseLoaded() {
    for (new i = 0; i < MAX_RADAR; i++) {
        gRadar[i][sRadar_ID] = INVALID_RADAR_ID;
    }

    mysql_query_file(gDBHandle, "SQL/Radar.sql", false);
    LoadRadars();

    return 1;
}
LoadRadars() {
    mysql_query(gDBHandle, "SELECT * FROM radars", true);

    new count;
    cache_get_row_count(count);

    new id;
    for (new i = 0; i < count; i++) {
        cache_get_value_int(i, "ID", id);
        gRadar[id][sRadar_ID] = id;
        cache_get_value_int(i, "Limit", gRadar[id][sRadar_Limit]);
        cache_get_value_float(i, "PosX", gRadar[id][sRadar_PosX]);
        cache_get_value_float(i, "PosY", gRadar[id][sRadar_PosY]);
        cache_get_value_float(i, "PosZ", gRadar[id][sRadar_PosZ]);
        cache_get_value_float(i, "Range", gRadar[id][sRadar_Range]);
        CreateRadar(gRadar[id][sRadar_ID], gRadar[id][sRadar_Limit], gRadar[id][sRadar_PosX], gRadar[id][sRadar_PosY], gRadar[id][sRadar_PosZ], gRadar[id][sRadar_Range]);
    }

}

static CreateRadar(id, limit, Float:posX, Float:posY, Float:posZ, Float:range) {
    format(gHugeBuffer, kHugeBufferLength, COLOUR_PLAYBEST_CODE, "Radar [%d]\n{FFFFFF}Limite de Velocidade: {909090}%d km/h", id, limit);

    gRadar[id][sRadar_TextID] = CreateDynamic3DTextLabel(gHugeBuffer, COLOUR_PLAYBEST, posX, posY, posZ + 4.0, 20.0 + range);
    gRadar[id][sRadar_ObjectID] = CreateDynamicObject(18880, posX, posY, posZ, 0.0, 0.0, 0.0);
    gRadar[id][sRadar_AreaID] = CreateDynamicCircle(posX, posY, range + 20.0);

    return 1;
}
hook OnPlayerEnterDynamicArea(playerid, STREAMER_TAG_AREA:areaid) {
    for (new i = 0; i < MAX_RADAR; i++) 
        if (gRadar[i][sRadar_AreaID] == areaid) {
            if(IsPlayerInAnyVehicle(playerid)) {
                new Float:velX, Float:velY, Float:velZ;
                GetVehicleVelocity(GetPlayerVehicleID(playerid), velX, velY, velZ);

                new newVelocity = GetSpeedInKMsPerHour(velX, velY, velZ);

                if (newVelocity > gRadar[i][sRadar_Limit]) {
                    new limit = gRadar[i][sRadar_Limit];
                    GivePlayerMoney(playerid, limit - newVelocity * 10); // Fine amount can be adjusted
                    format(gHugeBuffer, kHugeBufferLength, "Voce foi multado em %d por exceder o limite de velocidade do radar (%d km/h). Sua velocidade: %d km/h.", limit - newVelocity * 20, gRadar[i][sRadar_Limit], newVelocity);
                    SendClientMessage(playerid, COLOUR_ERROR, gHugeBuffer);
                }
            }
            break;
        }

    return 1;
}
CMD:criarradar(playerid, const params[]) {
    new limit, Float:Pos[3], Float:range, radarID = INVALID_RADAR_ID;

    if (sscanf(params, "df", limit, range)) 
        return SendClientMessage(playerid, COLOUR_ERROR, "Uso correto: /criarradar [Limite em KM/H] [Distancia]");

    for (new i = 0; i < MAX_RADAR; i++) {
        if (gRadar[i][sRadar_ID] == INVALID_RADAR_ID) {
            gRadar[i][sRadar_ID] = i;
            radarID = i;
            break;
        }
    }
    if (radarID == INVALID_RADAR_ID) 
        return SendClientMessage(playerid, COLOUR_ERROR, "Erro ao criar radar. Limite de radares atingido.");

    GetPlayerPos(playerid, Pos[0], Pos[1], Pos[2]);

    gRadar[radarID][sRadar_Limit] = limit;
    gRadar[radarID][sRadar_PosX] = Pos[0];
    gRadar[radarID][sRadar_PosY] = Pos[1];
    gRadar[radarID][sRadar_PosZ] = Pos[2];
    gRadar[radarID][sRadar_Range] = range;

    CreateRadar(radarID, limit, Pos[0], Pos[1], Pos[2], range);

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "INSERT INTO Radars (`ID`, `Limit`, `PosX`, `PosY`, `PosZ`, `Range`) VALUES (%d, %d, %f, %f, %f, %f);",
        radarID, limit, Pos[0], Pos[1], Pos[2], range
    );
    mysql_tquery(gDBHandle, gQuery);

    SendClientMessage(playerid, COLOUR_SUCCESS, "Radar criado com sucesso.");

    return 1;
}
CMD:deleteradar(playerid, const params[]) {
    new RadarID;

    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    if (sscanf(params, "d", RadarID)) 
        return SendClientMessage(playerid, COLOUR_ERROR, "Uso correto: /deleteradar [ID do Radar]");
    

    if (RadarID == POOL_INVALID_VAL)
        return SendClientMessage(playerid, COLOUR_ERROR, "Radar com esse ID nao existe.");

    mysql_format(
        gDBHandle,
        gQuery, sizeof gQuery,
        "DELETE FROM Radars WHERE ID=%d",
        RadarID
    );
    mysql_tquery(gDBHandle, gQuery);


    SendClientMessage(playerid, COLOUR_SUCCESS, "Radar deletado com sucesso.");
    DestroyDynamicObject(gRadar[RadarID][sRadar_ObjectID]);
    return 1;
}
DIALOG:Dialog_EditRadar(playerid, response, listitem, input[]) {
    if (response) {
        IndexListOptions(playerid, listitem);
    }
    return 1;
}

CMD:editradar(playerid, const params[]) {
    new RadarID;

    if (sscanf(params, "d", RadarID)) 
        return SendClientMessage(playerid, COLOUR_ERROR, "Uso correto: /editradar [ID do Radar]");


    if(IsPlayerInDynamicArea(playerid, gRadar[RadarID][sRadar_AreaID])) {
        DialogShow(playerid, Dialog_EditRadar, DIALOG_STYLE_LIST, 0,"Edit Radar", "Editar Limite\n Editar Posiçao \n Editar Range", "Selecionar", "Cancelar");
    } else return SendClientMessage(playerid, COLOUR_ERROR, "Voce precisa estar dentro da area do radar para edita-lo.");
    SetPVarInt(playerid, "EditingRadarID", RadarID);


    return 1;
}
DIALOG:Dialog_EditRadar_Limit(playerid, response, listitem, input[]) {
    new radarID = GetPVarInt(playerid, "EditingRadarID");
    new newLimit;

    if(!response) 
        return DialogShow(playerid, Dialog_EditRadar, DIALOG_STYLE_LIST, 0, "Edit Radar", "Editar Limite\n Editar Posiçao \n Editar Range", "Selecionar", "Cancelar");

    newLimit = strval(input);
    gRadar[radarID][sRadar_Limit] = newLimit;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Radars SET `Limit`=%d WHERE ID=%d", newLimit, radarID);
    mysql_tquery(gDBHandle, gQuery);

    SendClientMessage(playerid, COLOUR_SUCCESS, "Limite do radar atualizado com sucesso.");
    DestroyDynamic3DTextLabel(gRadar[radarID][sRadar_TextID]);
    format(gHugeBuffer, kHugeBufferLength, COLOUR_PLAYBEST_CODE, "Radar [%d]\n{FFFFFF}Limite de Velocidade: {909090}%d km/h", radarID, newLimit);
    gRadar[radarID][sRadar_TextID] = CreateDynamic3DTextLabel(gHugeBuffer, COLOUR_PLAYBEST, gRadar[radarID][sRadar_PosX], gRadar[radarID][sRadar_PosY], gRadar[radarID][sRadar_PosZ] + 4.0, 20.0 + gRadar[radarID][sRadar_Range]);
    return 1;
}

EditRadarPosition(playerid) {
    new RadarID = GetPVarInt(playerid, "EditingRadarID");
    EditRadarObject[playerid] = true;    
    EditDynamicObject(playerid, gRadar[RadarID][sRadar_ObjectID]);

    return 1;
}
DIALOG:Dialog_EditRadar_Range(playerid, response, listitem, input[]) {
    new radarID = GetPVarInt(playerid, "EditingRadarID");
    new Float:newRange;

    if(!response) 
        return DialogShow(playerid, Dialog_EditRadar, DIALOG_STYLE_LIST, 0, "Edit Radar", "Editar Limite\n Editar Posiçao \n Editar Range", "Selecionar", "Cancelar");

    newRange = strval(input);
    gRadar[radarID][sRadar_Range] = newRange;

    mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Radars SET `Range`=%f WHERE ID=%d", newRange, radarID);
    mysql_tquery(gDBHandle, gQuery);

    SendClientMessage(playerid, COLOUR_SUCCESS, "Range do radar atualizado com sucesso.");
    DestroyDynamicArea(gRadar[radarID][sRadar_AreaID]);
    return 1;
}
IndexListOptions(playerid, listitem) {
    switch(listitem) {
        case 0: DialogShow(playerid, Dialog_EditRadar_Limit, DIALOG_STYLE_INPUT, 0, "Edit Radar Limit", "Novo Limite de Velocidade (km/h):", "Salvar", "Cancelar");
        case 1: EditRadarPosition(playerid);
        case 2: DialogShow(playerid, Dialog_EditRadar_Range, DIALOG_STYLE_INPUT, 0, "Edit Radar Range", "Novo Range (Distancia):", "Salvar", "Cancelar");
    }
}
hook OnPlayerEditDynamicObject(playerid, STREAMER_TAG_OBJECT:objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz){
    
    if (EditRadarObject[playerid] && response == EDIT_RESPONSE_FINAL) {
        new RadarID = GetPVarInt(playerid, "EditingRadarID");
        gRadar[RadarID][sRadar_PosX] = x;
        gRadar[RadarID][sRadar_PosY] = y;
        gRadar[RadarID][sRadar_PosZ] = z;
        mysql_format(gDBHandle, gQuery, sizeof gQuery, "UPDATE Radars SET PosX=%f, PosY=%f, PosZ=%f WHERE ID=%d", x, y, z, RadarID);
        mysql_tquery(gDBHandle, gQuery);

        SendClientMessage(playerid, COLOUR_SUCCESS, "Posiçao do radar atualizada com sucesso.");

        SetDynamicObjectPos(gRadar[RadarID][sRadar_ObjectID], x, y, z);
        SetDynamicObjectRot(gRadar[RadarID][sRadar_ObjectID], 0.0, 0.0, rz);

        EditRadarObject[playerid] = false;    

        DestroyDynamic3DTextLabel(gRadar[RadarID][sRadar_TextID]);
        format(gHugeBuffer, kHugeBufferLength, COLOUR_PLAYBEST_CODE, "Radar [%d]\n{FFFFFF}Limite de Velocidade: {909090}%d km/h", RadarID, gRadar[RadarID][sRadar_Limit]);
        gRadar[RadarID][sRadar_TextID] = CreateDynamic3DTextLabel(gHugeBuffer, COLOUR_PLAYBEST, x, y, z + 4.0, 20.0 + gRadar[RadarID][sRadar_Range]);

        DestroyDynamicArea(gRadar[RadarID][sRadar_AreaID]);
        gRadar[RadarID][sRadar_AreaID] = CreateDynamicCircle(x, y, gRadar[RadarID][sRadar_Range] + 20.0);

        DeletePVar(playerid, "EditingRadarID");
        return 1;
    }
    return 1;
}