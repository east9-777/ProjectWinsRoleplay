/*---------------------------------------------------------------------------------------------
 *  File: SQL/Organisation.sql
 *  Created at: 07/05/2025 20:47
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

CREATE TABLE IF NOT EXISTS `Orgs` (
    `ID` INTEGER PRIMARY KEY NOT NULL,
    `OwnerID` INTEGER DEFAULT 0,
    `Name` VARCHAR(24) NOT NULL,
    `Colour` INTEGER DEFAULT 0,
    `Warnings` INTEGER DEFAULT 0,
    `Money` INTEGER DEFAULT 0,
    `Price` INTEGER NOT NULL,
    `CreationTs` INTEGER NOT NULL,
    `ExpireTs` INTEGER NOT NULL,
    `ExpireDur` INTEGER NOT NULL,
    `Kind` INTEGER NOT NULL,
    `Tasks` INTEGER NOT NULL,
    `ChestID` INTEGER NOT NULL,

    -- Menu location.
    `MenuX` FLOAT NOT NULL,
    `MenuY` FLOAT NOT NULL,
    `MenuZ` FLOAT NOT NULL,

    -- Spawn location.
    `SpawnX` FLOAT NOT NULL,
    `SpawnY` FLOAT NOT NULL,
    `SpawnZ` FLOAT NOT NULL,
    `SpawnR` FLOAT NOT NULL,

    -- Table/Armament location.
    `TableX` FLOAT NOT NULL,
    `TableY` FLOAT NOT NULL,
    `TableZ` FLOAT NOT NULL,
    `TableR` FLOAT NOT NULL,

    -- Vehicle menu location.
    `VehMenuX` FLOAT NOT NULL,
    `VehMenuY` FLOAT NOT NULL,
    `VehMenuZ` FLOAT NOT NULL,

    -- Vehicle spawn location.
    `VehSpawnX` FLOAT NOT NULL,
    `VehSpawnY` FLOAT NOT NULL,
    `VehSpawnZ` FLOAT NOT NULL,
    `VehSpawnR` FLOAT NOT NULL,

    -- Time clock location.
    `TimeClockX` FLOAT NOT NULL,
    `TimeClockY` FLOAT NOT NULL,
    `TimeClockZ` FLOAT NOT NULL,

    -- Uniform location.
    `UniformX` FLOAT NOT NULL,
    `UniformY` FLOAT NOT NULL,
    `UniformZ` FLOAT NOT NULL
);

CREATE TABLE IF NOT EXISTS `OrgsLevels` (
    `ID` INTEGER PRIMARY KEY NOT NULL,
    `Name` VARCHAR(12) NOT NULL,
    `Flags` INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS `OrgsVehs` (
    `ID` INTEGER PRIMARY KEY NOT NULL,
    `OrgID` INTEGER NOT NULL,
    `VehID` INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS `Manufacture` (
    `ID` INTEGER PRIMARY KEY NOT NULL, -- Character ID.
    `Active` INTEGER DEFAULT 0,
    `Category` INTEGER DEFAULT 0,
    `ProductID` INTEGER DEFAULT 0,
    `Amount` INTEGER DEFAULT 0,
    `RemTs` INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS `OrgEquipment` (
    `ID` INTEGER PRIMARY KEY NOT NULL,

    `I0` INTEGER DEFAULT -1,
    `I1` INTEGER DEFAULT -1,
    `I2` INTEGER DEFAULT -1,
    `I3` INTEGER DEFAULT -1,
    `I4` INTEGER DEFAULT -1,
    `I5` INTEGER DEFAULT -1,
    `I6` INTEGER DEFAULT -1,
    `I7` INTEGER DEFAULT -1,
    `I8` INTEGER DEFAULT -1,
    `I9` INTEGER DEFAULT -1,
    `I10` INTEGER DEFAULT -1,
    `I11` INTEGER DEFAULT -1,
    `I12` INTEGER DEFAULT -1,
    `I13` INTEGER DEFAULT -1,
    `I14` INTEGER DEFAULT -1,
    `I15` INTEGER DEFAULT -1,

    `A0` INTEGER DEFAULT 0,
    `A1` INTEGER DEFAULT 0,
    `A2` INTEGER DEFAULT 0,
    `A3` INTEGER DEFAULT 0,
    `A4` INTEGER DEFAULT 0,
    `A5` INTEGER DEFAULT 0,
    `A6` INTEGER DEFAULT 0,
    `A7` INTEGER DEFAULT 0,
    `A8` INTEGER DEFAULT 0,
    `A9` INTEGER DEFAULT 0,
    `A10` INTEGER DEFAULT 0,
    `A11` INTEGER DEFAULT 0,
    `A12` INTEGER DEFAULT 0,
    `A13` INTEGER DEFAULT 0,
    `A14` INTEGER DEFAULT 0,
    `A15` INTEGER DEFAULT 0
);
