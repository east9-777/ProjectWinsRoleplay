/*---------------------------------------------------------------------------------------------
 *  File: Item/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kItem_None -1
#define kItem_MaxNameLen 32
#define kItem_NumClasses 8

enum eItemClassID {
    eItemClassID_Weapon,
    eItemClassID_Skin,
    eItemClassID_Vehicle,
    eItemClassID_Misc,
    eItemClassID_Piece,
    eItemClassID_Ammo,
    eItemClassID_Drug,
    eItemClassID_Food
}

// Item_Create(eItemClassID:classID, itemID) -> Item
#define Item_Create(%0,%1) (_:(%0) | ((%1) << 8))

// Item_GetClass(item) -> eItemClassID
#define Item_GetClass(%0) (eItemClassID:((%0) & 0xFF))

new gPCarryItem[MAX_PLAYERS];
new gPCarryAmount[MAX_PLAYERS];

enum {
    kItemMisc_Dynamite,
    kItemMisc_Money,
    kItemMisc_DirtyMoney,
    kItemMisc_JetPack,
    kItemMisc_Map,
    kItemMisc_MarijuanaBud,
    kItemMisc_Lockpick,
    kItemMisc_Armour,
}

enum {
    kItemPiece_Weapon,
    kItemPiece_Metal,
    kItemPiece_Powder,
    kItemPiece_Alcohol,
    kItemPiece_Coca,
    kItemPiece_SulphuricAcid,
    kItemPiece_Fungi,
    kItemPiece_Key,
    kItemPiece_Twaron,
    kItemPiece_UHMWPE,
}

enum {
    kItemAmmo_Pistol,
    kItemAmmo_Shotgun,
    kItemAmmo_MachineGun,
    kItemAmmo_AssaultRifle,
    kItemAmmo_LongRifle,
}

enum {
    kItemDrug_Cocaine,
    kItemDrug_LSD,
    kItemDrug_Marijuana,
}

enum {
    kItemFood_Coffee,
    kItemFood_Pizza,
    kItemFood_Meat,
    kItemFood_Burger,
    kItemFood_Banana,
    kItemFood_GreenApple,
    kItemFood_Apple,
    kItemFood_Orange,
    kItemFood_Milk,
    kItemFood_IceCream,
    kItemFood_AppleJuice,
    kItemFood_OrangeJuice,
    kItemFood_Burrito,
    kItemFood_CocaCola,
}
