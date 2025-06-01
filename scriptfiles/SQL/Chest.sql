/*---------------------------------------------------------------------------------------------
 *  File: SQL/Chest.sql
 *  Created at: 07/05/2025 20:46
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

-- IF YOU ADD, REMOVE OR CHANGE THE CURRENT FIELDS ORDER, EDIT `Chest_OnLoaded` --

CREATE TABLE IF NOT EXISTS `Chests` (
    `ID` INTEGER PRIMARY KEY NOT NULL,
    `Model` INTEGER NOT NULL,
    `OwnerKind` INTEGER NOT NULL,
    `OwnerID` INTEGER NOT NULL,
    `X` FLOAT NOT NULL,
    `Y` FLOAT NOT NULL,
    `Z` FLOAT NOT NULL,
    `R` FLOAT NOT NULL,

    -- Item --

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
    `I16` INTEGER DEFAULT -1,
    `I17` INTEGER DEFAULT -1,
    `I18` INTEGER DEFAULT -1,
    `I19` INTEGER DEFAULT -1,

    -- Amount --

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
    `A15` INTEGER DEFAULT 0,
    `A16` INTEGER DEFAULT 0,
    `A17` INTEGER DEFAULT 0,
    `A18` INTEGER DEFAULT 0,
    `A19` INTEGER DEFAULT 0
);
