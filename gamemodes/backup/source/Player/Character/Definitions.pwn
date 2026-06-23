/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#define kCharacter_InvalidDBID  0
#define kCharacter_XPPerLevel   75

#define Character_GetName(%0) gPlayers[%0][sPlayer_CharName]

new gPCharActor[MAX_PLAYERS];
new gPCharNameLabel[MAX_PLAYERS];
