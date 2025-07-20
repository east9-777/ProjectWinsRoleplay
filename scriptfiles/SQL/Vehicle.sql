/*---------------------------------------------------------------------------------------------
 *  File: SQL/Vehicle.sql
 *  Created at: 07/05/2025 20:47
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

CREATE TABLE IF NOT EXISTS `Vehicles` (
    `ID` INTEGER PRIMARY KEY NOT NULL AUTO_INCREMENT,
    `IsActive` INTEGER DEFAULT 1,
    `OwnerKind` INTEGER NOT NULL,
    `Owner` INTEGER NOT NULL,
    `Model` INTEGER NOT NULL,
    `Fuel` INTEGER DEFAULT 0,
    `DistTraveled` INTEGER DEFAULT 0,
    `IsLocked` INTEGER DEFAULT 1,
    `Health` FLOAT DEFAULT 1000.0,
    `Panels` INTEGER DEFAULT 0,
    `Doors` INTEGER DEFAULT 0,
    `Lights` INTEGER DEFAULT 0,
    `Tyres` INTEGER DEFAULT 0,
    `Col1` INTEGER DEFAULT 0,
    `Col2` INTEGER DEFAULT 0
);
