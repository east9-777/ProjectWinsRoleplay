/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Fabricio Nascimento (LennisterDeveloper) <fabriciozack344@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/



CREATE TABLE IF NOT EXISTS `Radars` (
    `ID` INTEGER PRIMARY KEY NOT NULL,
    `Limit` FLOAT NOT NULL,
    `PosX` FLOAT NOT NULL,
    `PosY` FLOAT NOT NULL,
    `PosZ` FLOAT NOT NULL,
    `Range` FLOAT NOT NULL
);
