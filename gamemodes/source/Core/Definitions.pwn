/*---------------------------------------------------------------------------------------------
 *  File: Core/Definitions.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

new MySQL:gDBHandle;
new gQuery[2048];

#define gHugeBuffer            YSI_UNSAFE_HUGE_STRING
#define kHugeBufferLength      YSI_UNSAFE_HUGE_LENGTH
