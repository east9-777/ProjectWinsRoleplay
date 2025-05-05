/*---------------------------------------------------------------------------------------------
 *  Copyright (c) Aedrix Group. All rights reserved.
 *
 *  Author: Maicol Castro <maicolcastro.abc@gmail.com>.
 *--------------------------------------------------------------------------------------------*/

CREATE TABLE IF NOT EXISTS `Vehicles` (
    `ID` INTEGER PRIMARY KEY NOT NULL AUTO_INCREMENT,
    `IsActive` INTEGER DEFAULT 1,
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
