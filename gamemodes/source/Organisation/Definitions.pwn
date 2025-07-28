/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kOrganisation_MaxLevels         5
#define kOrganisation_MaxMembers        50
#define kOrganisation_MaxCount          64
#define kOrganisation_MaxNameLen        24
#define kOrganisation_InvalidID         -1
#define kOrganisation_InvalidLevelID    -1
#define kOrganisation_MaxEquipments     16
#define kOrganisation_MaxVehicles       8

enum (<<= 1) {
    kOrganisationLevelFlag_Invite = 1,
    kOrganisationLevelFlag_Remove,
    kOrganisationLevelFlag_Promote,
    kOrganisationLevelFlag_AddItemToChest,
    kOrganisationLevelFlag_RemoveItemFromChest,

    kOrganisationLevelFlag_RepairSafe = 1 << 16,
    kOrganisationLevelFlag_BuyEquipment,
}

enum {
    kOrganisationKind_Police,
    kOrganisationKind_Tactical,
    kOrganisationKind_Operational,

    kOrganisationKind_Mafia,
    kOrganisationKind_Faction,
    kOrganisationKind_Gang,
}

// Mfg -> Manufacture

enum (<<= 1) {
    kOrganisationTask_MfgWeapons = 1,
    kOrganisationTask_MfgAmmo,
    kOrganisationTask_MfgBulletproof,
    kOrganisationTask_MfgLockpick,
    kOrganisationTask_MfgDrugs,
}

#define OrganisationKind_IsCriminal(%0) ((%0) >= kOrganisationKind_Mafia)

enum sOrganisationLevel {
    sOrganisationLevel_Name[12 + 1],
    sOrganisationLevel_Flags,
}

enum sOrganisation {
    /* ---- Common Fields ---- */

    bool:sOrganisation_IsActive,

    sOrganisation_Name[kOrganisation_MaxNameLen + 1],
    sOrganisation_OwnerName[MAX_PLAYER_NAME + 1],
    sOrganisation_OwnerDBID,
    sOrganisation_OnlineMembers[kOrganisation_MaxMembers],
    sOrganisation_OnlineMembersCount,
    sOrganisation_MembersCount,
    sOrganisation_MaxMembersCount,
    sOrganisation_Colour,
    sOrganisation_Warnings,
    sOrganisation_Money,
    sOrganisation_Price,
    Timestamp:sOrganisation_CreationTs,
    Timestamp:sOrganisation_ExpireTs,
    Days:sOrganisation_ExpireDuration,
    sOrganisation_Kind,
    sOrganisation_Tasks,
    sOrganisation_ChestID,
    sOrganisation_MenuPickup,
    sOrganisation_MenuTextLabel,
    Float:sOrganisation_MenuLocation[3],
    Float:sOrganisation_SpawnLocation[4],

    /// TableLocation for criminal organisations and
    /// ArmamentLocation for non-criminal organisations.
    Float:sOrganisation_TableLocation[4],

    /* ---- Non-Criminal Organisation Fields ---- */

    sOrganisation_VehicleModels[kOrganisation_MaxVehicles],
    sOrganisation_VehicleModelsCount,
    sOrganisation_EquipmentPickup,
    sOrganisation_VehicleMenuPickup,
    sOrganisation_TimeClockPickup,
    sOrganisation_UniformPickup,
    sOrganisation_EquipmentLabel,
    sOrganisation_VehicleMenuLabel,
    sOrganisation_TimeClockLabel,
    sOrganisation_UniformLabel,

    Float:sOrganisation_VehicleMenuLoc[3],
    Float:sOrganisation_VehicleSpawnLoc[4],
    Float:sOrganisation_TimeClockLoc[3],
    Float:sOrganisation_UniformLoc[3],

    /* ---- Criminal Organisation Fields ---- */

    sOrganisation_TableObjs[37],
    sOrganisation_TableLabel
}

// Union
#define sOrganisation_EquipmentLocation sOrganisation_TableLocation

new gOrganisations[kOrganisation_MaxCount][sOrganisation];
new gOrganisationsLevels[kOrganisation_MaxCount][kOrganisation_MaxLevels][sOrganisationLevel];
new gOrganisationsEquipment[kOrganisation_MaxCount][kOrganisation_MaxEquipments][2];
new gOrganisationsEquipmentCount[kOrganisation_MaxCount];

new Pool:gOrganisationsPool<kOrganisation_MaxCount>;

new gCriminalOrgsListDialogBody[512];
new gNonCriminalOrgsListDialogBody[512];

new gPOrgGarageVehID[MAX_PLAYERS];
