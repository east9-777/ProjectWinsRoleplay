/*---------------------------------------------------------------------------------------------
 *  File: Player/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kPlayer_InvalidDBID 0
#define kPlayer_MaxNumChars 3
#define kPlayer_MaxPersonalVehs 6
#define kPlayer_MaxNumTags 8

#define kMinPasswordLen 6
#define kMaxPasswordLen 32

#define Player_GetName(%0) gPlayers[%0][sPlayer_Name]
#define Player_HasAccount(%0) (gPlayers[%0][sPlayer_DBID] != kPlayer_InvalidDBID)
#define Player_GetAdminLevel(%0) gPlayers[%0][sPlayer_AdminLevel]

enum eGender {
    eGender_Undefined,
    eGender_Male,
    eGender_Female,
}

enum ePlayerTagID {
    ePlayerTagID_Rookie,
    ePlayerTagID_Custom,
    ePlayerTagID_Admin,
    ePlayerTagID_AFK,
}

#define kPlayerTagID_Invalid ePlayerTagID:-1

enum sPlayer {
    sPlayer_DBID,
    sPlayer_Name[MAX_PLAYER_NAME + 1],
    sPlayer_Discord[DCC_ID_SIZE],
    sPlayer_Salt[24 + 1],
    sPlayer_Password[64 + 1],
    Timestamp:sPlayer_CreatedAt,
    sPlayer_HrsPlayed,
    sPlayer_CharDBID,
    sPlayer_AdminLevel,
    sPlayer_AdminPassword[16],
    sPlayer_DailyRewardDate,
    bool:sPlayer_IsLogged,
    bool:sPlayer_IsSilenced,
    bool:sPlayer_IsInAdminMode,
    bool:sPlayer_IsHudVisible,
    Timestamp:sPlayer_LoginTime,
    sPlayer_VehicleCount,
    sPlayer_VehiclesSpawnedCount,
    sPlayer_CharName[MAX_PLAYER_NAME + 1],
    sPlayer_Skin,
    sPlayer_Hunger,
    sPlayer_Thirst,
    sPlayer_Money,
    sPlayer_Diamonds,
    sPlayer_XP,
    sPlayer_HouseID,
    sPlayer_JobID,
    sPlayer_OrgID,
    sPlayer_OrgLevel,
    sPlayer_NameLabel,
    sPlayer_HasRG,
    sPlayer_HasCNH,
    sPlayer_TagLabel,
    ePlayerTagID:sPlayer_CurTagID,
    sPlayer_CustomTagText[24 + 1],
    Timestamp:sPlayer_LastUpdateTs,
}

new gPlayers[MAX_PLAYERS][sPlayer];

#include "source/Player/Character/Definitions.pwn"
