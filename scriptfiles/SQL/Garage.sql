/*---------------------------------------------------------------------------------------------
 *  Copyright (c) Aedrix Group. All rights reserved.
 *
 *  Author: Maicol Castro <maicolcastro.abc@gmail.com>.
 *--------------------------------------------------------------------------------------------*/

CREATE TABLE IF NOT EXISTS `Garages` (
    `ID` INTEGER PRIMARY KEY NOT NULL,
    `X` FLOAT NOT NULL,
    `Y` FLOAT NOT NULL,
    `Z` FLOAT NOT NULL,
    `SpwnX` FLOAT NOT NULL,
    `SpwnY` FLOAT NOT NULL,
    `SpwnZ` FLOAT NOT NULL,
    `SpwnR` FLOAT NOT NULL
);
