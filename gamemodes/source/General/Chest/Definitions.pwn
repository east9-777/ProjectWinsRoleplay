/*---------------------------------------------------------------------------------------------
 *  File: General/Chest/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kChest_MaxCount     128
#define kChest_SlotCount     20
#define kChest_InvalidID    -1

#define kChest_InvalidSlotID    -1
#define kChest_SlotsPerPage     10

enum eChestOwnerKind {
    eChestOwnerKind_None,
    eChestOwnerKind_All,
    eChestOwnerKind_Character,
    eChestOwnerKind_Organisation
}

enum sChest {
    eChestOwnerKind:sChest_OwnerKind,
    sChest_OwnerDBID,
    sChest_Object,
    sChest_Label,
    sChest_Items[kChest_SlotCount],
    sChest_Amount[kChest_SlotCount]
}

new gChests[kChest_MaxCount][sChest];
new Pool:gChestsPool<kChest_MaxCount>;
