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

    -- Table location.
    `TableX` FLOAT NOT NULL,
    `TableY` FLOAT NOT NULL,
    `TableZ` FLOAT NOT NULL,
    `TableR` FLOAT NOT NULL
);

CREATE TABLE IF NOT EXISTS `OrgsLevels` (
    `ID` INTEGER PRIMARY KEY NOT NULL,
    `Name` VARCHAR(12) NOT NULL,
    `Flags` INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS `Manufacture` (
    `ID` INTEGER PRIMARY KEY NOT NULL, -- Character ID.
    `Active` INTEGER DEFAULT 0,
    `Category` INTEGER DEFAULT 0,
    `ProductID` INTEGER DEFAULT 0,
    `Amount` INTEGER DEFAULT 0,
    `RemTs` INTEGER DEFAULT 0
);
