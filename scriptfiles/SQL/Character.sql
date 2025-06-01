/*---------------------------------------------------------------------------------------------
 *  File: SQL/Character.sql
 *  Created at: 07/05/2025 20:46
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

CREATE TABLE IF NOT EXISTS `Characters` (
    `ID` INTEGER PRIMARY KEY NOT NULL AUTO_INCREMENT,
    `OwnerID` INTEGER NOT NULL,
    `Name` VARCHAR(32) NOT NULL,
    `Money` INTEGER DEFAULT 0,
    `Health` FLOAT DEFAULT 100.0,
    `Armour` FLOAT DEFAULT 0.0,
    `Hunger` INTEGER DEFAULT 75,
    `Thirst` INTEGER DEFAULT 75,
    `Skin` INTEGER DEFAULT 23,
    `PosX` FLOAT DEFAULT 1735.1791,
    `PosY` FLOAT DEFAULT -1269.8937,
    `PosZ` FLOAT DEFAULT 13.5451,
    `RotZ` FLOAT DEFAULT 151.6678,
    `Intr` INTEGER DEFAULT 0,
    `World` INTEGER DEFAULT 0,
    `XP` INTEGER DEFAULT 0,
    `HouseID` INTEGER DEFAULT -1,
    `JobID` INTEGER DEFAULT 0,
    `VehicleCount` INTEGER DEFAULT 0,
    `OrgID` INTEGER DEFAULT -1,
    `OrgLevel` INTEGER DEFAULT -1,
    `HasCNH` INTEGER DEFAULT 0,
    `HasRG` INTEGER DEFAULT 0,
    `Msg` VARCHAR(132) DEFAULT "",
    `Tag` VARCHAR(24) DEFAULT ""
);
