/*---------------------------------------------------------------------------------------------
 *  File: SQL/Player.sql
 *  Created at: 07/05/2025 20:47
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

CREATE TABLE IF NOT EXISTS `Players` (
    `ID` INTEGER PRIMARY KEY NOT NULL AUTO_INCREMENT,
    `Name` VARCHAR(24) NOT NULL,
    `Salt` VARCHAR(24) NOT NULL,
    `Password` VARCHAR(72) NOT NULL,
    `Discord` VARCHAR(24) DEFAULT "",
    `Code` INTEGER DEFAULT 0,
    `AdminLevel` INTEGER DEFAULT 0,
    `AdminPwd` VARCHAR(16) DEFAULT "",
    `DailyRewardDate` INTEGER DEFAULT 0,
    `Diamonds` INTEGER DEFAULT 0,
    `CreatedAt` INTEGER NOT NULL,
    `HrsPlayed` INTEGER DEFAULT 0
);
