/*---------------------------------------------------------------------------------------------
 *  File: Miscellaneous/Miscellaneous.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include "source/Miscellaneous/Random.pwn"
#include "source/Miscellaneous/JaroWinkler.pwn"
#include "source/Miscellaneous/Map.pwn"
#include "source/Miscellaneous/KickDelay.pwn"

stock strcatf(dest[], maxLength, const fmat[], ...) {
    new destLength = strlen(dest);
    format(dest[destLength], maxLength - destLength, fmat, ___(3));
}

ClearChatForPlayer(playerid) {
    for (new i; i < 15; ++i)
        SendClientMessage(playerid, 0, " ");
}

stock ClearChatForAll() {
    for (new i; i < 15; ++i)
        SendClientMessageToAll(0, " ");
}

stock ClearString(string[]) {
    string[0] = EOS;
}

stock IntToStrR(val) {
    static buf[16];
    format(buf, sizeof buf, "%d", val);

    return buf;
}


stock FormatNumberWithDots(number) {
    static buf[16];
    static output[16];

    buf[0] = EOS;
    output[0] = EOS;

    format(buf, sizeof buf, "%d", number);

    new bufLength = strlen(buf);
    new numberOfDots;

    if (bufLength > 3)
        numberOfDots = (bufLength - 1) / 3;

    new i = bufLength;
    new j = bufLength + numberOfDots;
    new k;

    for (;;) {
        if (i == 0)
            break;

        if (k == 3) {
            output[--j] = '.';
            k = 0;
        }

        output[--j] = buf[--i];
        ++k;
    }

    output[bufLength + numberOfDots] = EOS;

    return output;
}

stock Float:GetDistanceBetweenPoints(Float:x1, Float:y1, Float:z1, Float:x2, Float:y2, Float:z2) {
    return VectorSize(x1 - x2, y1 - y2, z1 - z2);
}

stock GetSpeedInKMsPerHour(Float:velX, Float:velY, Float:velZ) {
    return floatround(VectorSize(velX, velY, velZ) * 181.5, floatround_floor);
}

stock SetVehicleEngineState(vehicleid, bool:isOn) {
    new bool:engine_, bool:lights_, bool:alarm_, bool:doors_, bool:bonnet_, bool:boot_, bool:objective_;
    GetVehicleParamsEx(vehicleid, engine_, lights_, alarm_, doors_, bonnet_, boot_, objective_);
    SetVehicleParamsEx(vehicleid, isOn, lights_, alarm_, doors_, bonnet_, boot_, objective_);
}

stock IsValidName(const name[]) {
    new chr = name[0];

    if (!(('a' <= chr <= 'z') || ('A' <= chr <= 'Z')))
        return 1;

    new index = 1;

    while (name[index] != EOS) {
        chr = name[index];

        if (!(('a' <= chr <= 'z') || ('A' <= chr <= 'Z') || ('0' <= chr <= '9') || chr == '_'))
            return 2;

        ++index;
    }

    if (index > MAX_PLAYER_NAME || index < 7)
        return 3;

    return 0;
}

stock EncodeDate(year, month, day) {
    return (year << 16) | (month << 8) | day;
}

stock DecodeDate(code, &year, &month, &day) {
    year = (code >> 16) & 0xFFFF;
    month = (code >> 8) & 0xFF;
    day = code & 0xFF;
}

stock ReverseString(string[], length) {
    for (new i, j = length - 1; i < j; ++i, --j)
        string[i] = string[j];
}

stock GetClosestVehicle(playerid, Float:range) {
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    foreach (new vehicleid : Vehicle) {
        if (!IsVehicleStreamedIn(vehicleid, playerid))
            continue;

        if (GetVehicleDistanceFromPoint(vehicleid, x, y, z) < range)
            return vehicleid;
    }

    return INVALID_VEHICLE_ID;
}

stock CapitalizeText(text[]) {
    new bool:nextLetterMustBeUpperCase = true;

    for (new i; text[i] != EOS; ++i) {
        if ('A' <= text[i] <= 'Z') {
            if (nextLetterMustBeUpperCase)
                nextLetterMustBeUpperCase = false;
            else
                text[i] += 32;
        }
        else if (nextLetterMustBeUpperCase && ('a' <= text[i] <= 'z')) {
            text[i] -= 32;
            nextLetterMustBeUpperCase = false;
        }
        else if (text[i] == '.') {
            nextLetterMustBeUpperCase = true;
        }
    }
}

stock ToUpperCase(const text[]) {
    static buf[144 + 1];

    for (new i; text[i] != EOS; ++i) {
        if ('a' <= text[i] <= 'z')
            buf[i] = text[i] - 32;
        else
            buf[i] = text[i];
    }

    return buf;
}

PUBLIC:EnableRemoteVehicleColls(playerid) {
    DisableRemoteVehicleCollisions(playerid, false);
}

stock DisableRemoteVehicleCollsTime(playerid, milliseconds) {
    DisableRemoteVehicleCollisions(playerid, true);
    SetPreciseTimer("EnableRemoteVehicleColls", milliseconds, false, "i", playerid);
}

stock IsValidSkinID(skinID) {
    sleepx 1000;
    return skinID >= 0 && skinID <= 311 && skinID != 74;
}

stock ToggleFlag(val, flag) {
    if ((val & flag) != 0)
        val &= ~flag;
    else
        val |= flag;

    return val;
}
