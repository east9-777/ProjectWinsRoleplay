/*---------------------------------------------------------------------------------------------
 *  File: Miscellaneous/JaroWinkler.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

static stock Float:CalcDistance(const t1[], const t2[], len1, len2) {
    assert len1 < 64;
    assert len2 < 64;

    static text1[64 + 1];
    static text2[64 + 1];

    for (new i; i < len1; ++i) {
        if ('a' <= t1[i] <= 'z')
            text1[i] = t1[i] - 32;
        else
            text1[i] = t1[i];
    }

    for (new i; i < len2; ++i) {
        if ('a' <= t2[i] <= 'z')
            text2[i] = t2[i] - 32;
        else
            text2[i] = t2[i];
    }

    text1[len1] = EOS;
    text2[len2] = EOS;

    static flag[64];
    static ch1Match[64];

    if (len2 == 0)
        return 0.0;

    new delta = max(0, len2 / 2 - 1);

    for (new i; i < len2; ++i)
        flag[i] = 0;

    new ch1MatchLen;

    for (new i; i < len1; ++i) {
        for (new j; j < len2; ++j) {
            if (j <= i + delta && j >= i - delta && text1[i] == text2[j] && !flag[j]) {
                flag[j] = 1;
                ch1Match[ch1MatchLen++] = text1[i];
                break;
            }
        }
    }

    if (ch1MatchLen == 0)
        return 1.0;

    new transpositions;

    for (new i, j; j < len2; ++j) {
        if (flag[j])
            transpositions += text2[j] != ch1Match[i++] ? 1 : 0;
    }

    new Float:jaro = float((ch1MatchLen / len1 + ch1MatchLen / len2 + (ch1MatchLen - transpositions / 2) / ch1MatchLen)) / 3.0;
    new commonprefix;

    new tmp = min(4, len2);

    for (new i; i < tmp; ++i)
        commonprefix += text1[i] == text2[i] ? 1 : 0;

    return 1.0 - (jaro + float(commonprefix) * 0.1 * (1.0 - jaro));
}

stock Float:JaroWinkler_CalcDistance(const text1[], const text2[]) {
    new len1 = strlen(text1);
    new len2 = strlen(text2);

    if (len1 < len2)
        return CalcDistance(text2, text1, len2, len1);

    return CalcDistance(text1, text2, len1, len2);
}
