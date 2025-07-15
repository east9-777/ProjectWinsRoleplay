/*---------------------------------------------------------------------------------------------
 *  File: Item/Piece.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static const kModels[] = {
    2358,
    2033,
    2037,
    19998,
    2249,
    2709,
    863,
    11746,
    13644,
    1286
};

static const kNames[][] = {
    "Pecas de Arma",
    "Metal",
    "Polvora",
    "Alcool",
    "Coca",
    "Acido Sulfurico",
    "Fungos",
    "Chave",
    "Twaron",
    "UHMWPE"
};

ItemPiece_Use(playerid, itemID, amount, callerID, callerData) {
    #pragma unused itemID
    #pragma unused amount
    #pragma unused callerID
    #pragma unused callerData

    Notification_Show(playerid, eNotificationKind_Error, "VOCE NAO PODE USAR ESTE ITEM DIRETAMENTE");

    return 0;
}

ItemPiece_GetPreview(itemID, &model, &Float:rx, &Float:ry, &Float:rz, &Float:zoom) {
    model = kModels[itemID];

    if (itemID == kItemPiece_Twaron || itemID == kItemPiece_UHMWPE)
        rx = -90.0;
    else
        rx = 0.0;

    ry = 0.0;
    rz = 0.0;
    zoom = 1.0;
}

ItemPiece_GetObjModel(itemID) {
    return kModels[itemID];
}

ItemPiece_GetName(itemID, name[], maxLength) {
    strcopy(name, kNames[itemID], maxLength);
}

#if !defined FINAL
CMD:darpiece(playerid, params[]) {
    if (!Admin_CheckAuth(playerid, kAdminLevel_Director))
        return 1;

    new targetid;
    new pieceID;
    new amount;

    if (sscanf(params, "rdd", targetid, pieceID, amount))
        return Notification_Show(playerid, eNotificationKind_Error, "USE /DARPIECE [NOME/ID DO JOGADOR] [ID] [QUANTIDADE]");

    if (pieceID < 0 || pieceID >= sizeof kModels)
        return Notification_Show(playerid, eNotificationKind_Error, "ID INVALIDO");

    return TryToAddItemToInventory(playerid, targetid, eItemClassID_Piece, pieceID, amount);
}
#endif
