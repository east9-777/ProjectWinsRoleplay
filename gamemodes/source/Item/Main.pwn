/*---------------------------------------------------------------------------------------------
 *  File: Item/Main.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static enum sItemClass {
    sItemClass_VfUse,
    sItemClass_VfGetPreview,
    sItemClass_VfGetObjModel,
    sItemClass_VfGetName,

    bool:sItemClass_IsDroppable,
}

static const kClasses[kItem_NumClasses][sItemClass] = {
    {
        __addressof(ItemWeapon_Use),
        __addressof(ItemWeapon_GetPreview),
        __addressof(ItemWeapon_GetObjModel),
        __addressof(ItemWeapon_GetName),
        true
    },
    {
        __addressof(ItemSkin_Use),
        __addressof(ItemSkin_GetPreview),
        __addressof(ItemSkin_GetObjModel),
        __addressof(ItemSkin_GetName),
        true
    },
    {
        __addressof(ItemVehicle_Use),
        __addressof(ItemVehicle_GetPreview),
        __addressof(ItemVehicle_GetObjModel),
        __addressof(ItemVehicle_GetName),
        false
    },
    {
        __addressof(ItemMisc_Use),
        __addressof(ItemMisc_GetPreview),
        __addressof(ItemMisc_GetObjModel),
        __addressof(ItemMisc_GetName),
        true
    },
    {
        __addressof(ItemPiece_Use),
        __addressof(ItemPiece_GetPreview),
        __addressof(ItemPiece_GetObjModel),
        __addressof(ItemPiece_GetName),
        false
    },
    {
        __addressof(ItemAmmo_Use),
        __addressof(ItemAmmo_GetPreview),
        __addressof(ItemAmmo_GetObjModel),
        __addressof(ItemAmmo_GetName),
        true
    },
    {
        __addressof(ItemDrug_Use),
        __addressof(ItemDrug_GetPreview),
        __addressof(ItemDrug_GetObjModel),
        __addressof(ItemDrug_GetName),
        true
    },
    {
        __addressof(ItemFood_Use),
        __addressof(ItemFood_GetPreview),
        __addressof(ItemFood_GetObjModel),
        __addressof(ItemFood_GetName),
        true
    }
};

stock Item_Use(playerid, item, amount, callerID, callerData) {
    new vfunction = kClasses[item & 0xFF][sItemClass_VfUse];
    new itemID = (item >> 8) & 0xFFFFFF;

    return __emit(
        PUSH.S callerData,
        PUSH.S callerID,
        PUSH.S amount,
        PUSH.S itemID,
        PUSH.S playerid,
        PUSH.C 20,
        DYN_CALL_S(vfunction)
    );
}

stock Item_GetPreview(item, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    new vfunction = kClasses[item & 0xFF][sItemClass_VfGetPreview];
    new itemID = (item >> 8) & 0xFFFFFF;

    return __emit(
        PUSH.S zoom,
        PUSH.S rz,
        PUSH.S ry,
        PUSH.S rx,
        PUSH.S model,
        PUSH.S itemID,
        PUSH.C 24,
        DYN_CALL_S(vfunction)
    );
}

stock Item_GetObjectModel(item) {
    new vfunction = kClasses[item & 0xFF][sItemClass_VfGetObjModel];
    new itemID = (item >> 8) & 0xFFFFFF;

    return __emit(
        PUSH.S itemID,
        PUSH.C 4,
        DYN_CALL_S(vfunction)
    );
}

stock Item_GetName(item) {
    static buf[kItem_MaxNameLen + 1];

    new vfunction = kClasses[item & 0xFF][sItemClass_VfGetName];
    new itemID = (item >> 8) & 0xFFFFFF;

    __emit(
        PUSH.C (kItem_MaxNameLen + 1),
        PUSH.C buf,
        PUSH.S itemID,
        PUSH.C 12,
        DYN_CALL_S(vfunction)
    );

    return buf;
}

stock bool:Item_IsDroppable(item) {
    return kClasses[item & 0xFF][sItemClass_IsDroppable];
}
