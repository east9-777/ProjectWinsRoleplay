/*---------------------------------------------------------------------------------------------
 *  File: SQL/Garage.sql
 *  Created at: 07/05/2025 20:46
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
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
