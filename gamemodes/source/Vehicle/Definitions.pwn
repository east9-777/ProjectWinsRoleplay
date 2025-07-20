/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kVehicle_InvalidDBID 0

enum (<<= 1) {
    kVehicleFlag_IsTemp = 1,
    kVehicleFlag_DestroyOnExit,
}

enum eVehicleOwnerKind {
    eVehicleOwnerKind_None,
    eVehicleOwnerKind_Server,
    eVehicleOwnerKind_Player,
    eVehicleOwnerKind_Organisation,
}

enum sVehicleData {
    sVehicle_DBID,
    sVehicle_Flags,
    eVehicleOwnerKind:sVehicle_OwnerKind,
    sVehicle_OwnerDBID,
    sVehicle_OwnerID,
    sVehicle_Model,
    sVehicle_DriverID,
    sVehicle_Fuel,
    sVehicle_DistanceTraveled,
    sVehicle_NextKM,
    sVehicle_LastDriverTime,
    bool:sVehicle_IsEngineOn,
    bool:sVehicle_IsLocked,
    bool:sVehicle_IsBonnetOpen,
    bool:sVehicle_IsTrunkOpen,
    bool:sVehicle_IsLightsOn,
    bool:sVehicle_IsHudVisible,

    /// These fields do not have the exact current position of the vehicle,
    /// to get it use `GetVehiclePos.`
    Float:sVehicle_LastPosX,
    Float:sVehicle_LastPosY,
}

new gVehicles[MAX_VEHICLES][sVehicleData];
new gPVehicleID[MAX_PLAYERS];
