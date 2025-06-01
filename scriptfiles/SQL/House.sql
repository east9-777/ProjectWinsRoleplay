/*---------------------------------------------------------------------------------------------
 *  File: SQL/House.sql
 *  Created at: 07/05/2025 20:46
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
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
