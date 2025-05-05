/*---------------------------------------------------------------------------------------------
 *  File: Inventory/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kInventory_NumSlots 60
#define kInventory_NumSlotsPerPage 20
#define kInventorySlot_InvalidID -1

new gPInventoryItems[MAX_PLAYERS][kInventory_NumSlots];
new gPInventoryItemsAmount[MAX_PLAYERS][kInventory_NumSlots];
