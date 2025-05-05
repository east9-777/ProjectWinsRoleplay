/*---------------------------------------------------------------------------------------------
 *  File: Miscellaneous/Random.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

stock RandomUpperCaseLetter() {
    return random('Z' - 'A') + 'A';
}

stock RandomLowerCaseLetter() {
    return random('z' - 'a') + 'a';
}

stock RandomDigit() {
    return random('9' - '0') + '0';
}

stock RandomString(dest[], maxLength) {
    new i;

    for (; i < maxLength; ++i) {
        switch (random(3)) {
            case 0:
                dest[i] = RandomDigit();

            case 1:
                dest[i] = RandomLowerCaseLetter();

            case 2:
                dest[i] = RandomUpperCaseLetter();
        }
    }

    dest[i] = EOS;
}
