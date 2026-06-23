/*---------------------------------------------------------------------------------------------
 *  All credits to https://github.com/Pottus/Texture-Studio
 *--------------------------------------------------------------------------------------------*/

static stock FloatConvertValue(Float:rx, Float:ry, Float:rz, Float:sin[3], Float:cos[3]) {
    sin[0] = floatsin(rx, degrees);
    sin[1] = floatsin(ry, degrees);
    sin[2] = floatsin(rz, degrees);
    cos[0] = floatcos(rx, degrees);
    cos[1] = floatcos(ry, degrees);
    cos[2] = floatcos(rz, degrees);
}

static stock FloatRemainder(&Float:remainder, Float:value) {
    if (remainder >= value) {
        while (remainder >= value)
            remainder = remainder - value;
    }
    else if (remainder < 0.0) {
        while (remainder < 0.0)
            remainder = remainder + value;
    }
}

static stock FloatGetRemainder(&Float:rx, &Float:ry, &Float:rz) {
    FloatRemainder(rx, 360.0);
    FloatRemainder(ry, 360.0);
    FloatRemainder(rz, 360.0);
}

static stock FloatEulerFix(&Float:rx, &Float:ry, &Float:rz) {
    FloatGetRemainder(rx, ry, rz);

    if ((!floatcmp(rx, 0.0) || !floatcmp(rx, 360.0)) && (!floatcmp(ry, 0.0) || !floatcmp(ry, 360.0)))
        ry = 0.00000002;

    return 1;
}

stock Map_AttachObjectToPoint(objectid, Float:px, Float:py, Float:pz, Float:prx, Float:pry, Float:prz, syncRotation = 1) {
    FloatEulerFix(prx, pry, prz);

    new Float:offX, Float:offY, Float:offZ;
    GetDynamicObjectPos(objectid, offX, offY, offZ);

    offX -= px;
    offY -= py;
    offZ -= pz;

    new Float:rx, Float:ry, Float:rz;
    GetDynamicObjectRot(objectid, rx, ry, rz);

    // Calculate the new position
    new Float:gSin[3], Float:gCos[3];

    FloatConvertValue(prx, pry, prz, gSin, gCos);

    SetDynamicObjectPos(
        objectid,
        px + offX * gCos[1] * gCos[2] - offX * gSin[0] * gSin[1] * gSin[2] - offY * gCos[0] * gSin[2] + offZ * gSin[1] * gCos[2] + offZ * gSin[0] * gCos[1] * gSin[2],
        py + offX * gCos[1] * gSin[2] + offX * gSin[0] * gSin[1] * gCos[2] + offY * gCos[0] * gCos[2] + offZ * gSin[1] * gSin[2] - offZ * gSin[0] * gCos[1] * gCos[2],
        pz - offX * gCos[0] * gSin[1] + offY * gSin[0] + offZ * gCos[0] * gCos[1]
    );

    if (syncRotation) {
        // Calculate the new rotation
        FloatConvertValue(asin(gCos[0] * gCos[1]), atan2(gSin[0], gCos[0] * gSin[1]) + rz, atan2(gCos[1] * gCos[2] * gSin[0] - gSin[1] * gSin[2], gCos[2] * gSin[1] - gCos[1] * gSin[0] * -gSin[2]), gSin, gCos);
        FloatConvertValue(asin(gCos[0] * gSin[1]), atan2(gCos[0] * gCos[1], gSin[0]), atan2(gCos[2] * gSin[0] * gSin[1] - gCos[1] * gSin[2], gCos[1] * gCos[2] + gSin[0] * gSin[1] * gSin[2]), gSin, gCos);
        FloatConvertValue(atan2(gSin[0], gCos[0] * gCos[1]) + rx, asin(gCos[0] * gSin[1]), atan2(gCos[2] * gSin[0] * gSin[1] + gCos[1] * gSin[2], gCos[1] * gCos[2] - gSin[0] * gSin[1] * gSin[2]), gSin, gCos);

        SetDynamicObjectRot(
            objectid,
               asin(gCos[1] * gSin[0]),
            atan2(gSin[1], gCos[0] * gCos[1]) + ry,
            atan2(gCos[0] * gSin[2] - gCos[2] * gSin[0] * gSin[1], gCos[0] * gCos[2] + gSin[0] * gSin[1] * gSin[2])
        );
    }
}

static stock GetMapCenter(const objects[], count, &Float:x, &Float:y, &Float:z) {
    // if (count < 2)
    //     return 0;

    new Float:highX = -10000000.0;
    new Float:highY = -10000000.0;
    new Float:highZ = -10000000.0;

    new Float:lowX = 10000000.0;
    new Float:lowY = 10000000.0;
    new Float:lowZ = 10000000.0;

    new Float:ox, Float:oy, Float:oz;

    for (new i; i < count; ++i) {
        GetDynamicObjectPos(objects[i], ox, oy, oz);

        if (ox > highX)
            highX = ox;

        if (oy > highY)
            highY = oy;

        if (oz > highZ)
            highZ = oz;

        if (ox < lowX)
            lowX = ox;

        if (oy < lowY)
            lowY = oy;

        if (oz < lowZ)
            lowZ = oz;
    }

    x = (highX + lowX) / 2.0;
    y = (highY + lowY) / 2.0;
    z = (highZ + lowZ) / 2.0;

    return 1;
}

stock Map_TeleportObjects(const objects[], count, Float:x, Float:y, Float:z) {
    new Float:centerX, Float:centerY, Float:centerZ;
    GetMapCenter(objects, count, centerX, centerY, centerZ);

    new Float:ox, Float:oy, Float:oz;

    for (new i; i < count; ++i) {
        GetDynamicObjectPos(objects[i], ox, oy, oz);
        SetDynamicObjectPos(objects[i], ox - centerX + x, oy - centerY + y, oz - centerZ + z);
    }
}

stock Map_RotateObjects(const objects[], count, Float:rx, Float:ry, Float:rz) {
    new Float:centerX, Float:centerY, Float:centerZ;
    GetMapCenter(objects, count, centerX, centerY, centerZ);

    for (new i; i < count; ++i)
        Map_AttachObjectToPoint(objects[i], centerX, centerY, centerZ, rx, ry, rz);
}
