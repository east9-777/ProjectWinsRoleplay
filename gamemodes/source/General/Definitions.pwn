/*---------------------------------------------------------------------------------------------
 *  File: General/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

/* -------------------------------- Notification.pwn -------------------------------- */

#define kNotification_MaxPerPlayer 4

enum eNotificationKind {
    eNotificationKind_Info,
    eNotificationKind_Error,
    eNotificationKind_Success,
}

/* -------------------------------- DailyReward.pwn -------------------------------- */

enum sDailyReward {
    sDailyReward_Item,
    sDailyReward_Amount,
}

new gDailyRewards[7][sDailyReward];

/* -------------------------------- GaragePoint.pwn -------------------------------- */

#define kGarage_MaxPoints 32

enum sGaragePoint {
    bool:sGaragePoint_IsActive,
    sGaragePoint_TextLabel,
    sGaragePoint_Object,
    Float:sGaragePoint_SpawnX,
    Float:sGaragePoint_SpawnY,
    Float:sGaragePoint_SpawnZ,
    Float:sGaragePoint_SpawnR,
}

new gGaragePoints[kGarage_MaxPoints][sGaragePoint];

/* -------------------------------- --- -------------------------------- */

#include "source/General/Stole/Definitions.pwn"
#include "source/General/Chest/Definitions.pwn"
