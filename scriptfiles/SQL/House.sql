/*---------------------------------------------------------------------------------------------
 *  Copyright (c) Aedrix Group. All rights reserved.
 *
 *  Author: Maicol Castro <maicolcastro.abc@gmail.com>.
 *--------------------------------------------------------------------------------------------*/

CREATE TABLE IF NOT EXISTS `Houses` (
    `ID` INTEGER PRIMARY KEY NOT NULL, 
    `CharOwner` INTEGER DEFAULT 0,
    `IsLocked` INTEGER DEFAULT 1,
    `Interior` INTEGER NOT NULL,
    `Price` INTEGER NOT NULL,
    `PosX` FLOAT NOT NULL,
    `PosY` FLOAT NOT NULL,
    `PosZ` FLOAT NOT NULL
);
