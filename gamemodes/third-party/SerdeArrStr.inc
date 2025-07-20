#if defined _SERDEARRSTR_INC
    #endinput
#endif
#define _SERDEARRSTR_INC

//! # Example
//! ```pawn
//! #define RandomEx(%0,%1) (random((%1) - (%0)) + %0)
//!
//! main() {
//!     new a[16];
//!
//!     for (new i; i < sizeof a; ++i)
//!         a[i] = RandomEx(-1_000_000, 1_000_000);
//!
//!     for (new i; i < sizeof a; ++i)
//!         printf("%d", a[i]);
//!
//!     new aStr[128];
//!     SerializeArrayIntoString(a, aStr, sizeof a, sizeof aStr - 1);
//!
//!     printf("================================================================");
//!     printf("aStr: `%s`", aStr);
//!     printf("================================================================");
//!
//!     new b[32];
//!     new bSize = DeserializeArrayFromString(b, aStr, sizeof b);
//!
//!     for (new i; i < bSize; ++i)
//!         printf("%d", b[i]);
//! }
//! ```

// #define UNSAFE_SERDEARRSTR

stock SerializeArrayIntoString(const array[], string[], arraySize, stringMaxLength) {
    #if defined UNSAFE_SERDEARRSTR
        #pragma unused stringMaxLength
    #endif

    static const TABLE[64] = {
        '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
        'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
        'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
        '#', '@'
    };

    #if !defined UNSAFE_SERDEARRSTR
    if (stringMaxLength < 6)
        return -1;
    #endif

    new stringLength = 6;

    for (new i = arraySize - 1; i > -1; --i) {
        new value = array[i];

        if (value < 0) {
            #if !defined UNSAFE_SERDEARRSTR
            if (stringLength >= stringMaxLength)
                return -1;
            #endif

            string[stringLength++] = '-';

            if (value == -2147483648)
                value = 2147483647;
            else
                value = -value;
        }

        #if !defined UNSAFE_SERDEARRSTR
        if (stringLength >= stringMaxLength)
            return -1;
        #endif

        string[stringLength++] = ' ';

        for (; value != 0; value >>= 6) {
            #if !defined UNSAFE_SERDEARRSTR
            if (stringLength >= stringMaxLength)
                return -1;
            #endif

            string[stringLength++] += TABLE[value & 63];
        }
    }

    {
        new i;

        for (new tmp = stringLength; tmp != 0; tmp >>= 6, ++i)
            string[i] += TABLE[tmp & 63];

        for (; i < 6; ++i)
            string[i] = '0';
    }

    string[stringLength] = '\0';

    return stringLength;
}

stock DeserializeArrayFromString(array[], const string[], arrayCapacity) {
    #if defined UNSAFE_SERDEARRSTR
        #pragma unused arrayCapacity
    #endif

    static const TABLE[128] = {
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
        62,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
        -1, -1, -1, -1, -1, -1,
        63,
        10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35,
        -1, -1, -1, -1, -1, -1,
        36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61,
        -1, -1, -1, -1
    };

    new stringLength;

    for (new i = 5; i > -1; --i) {
        stringLength <<= 6;
        stringLength += TABLE[string[i]];
    }

    new i = stringLength - 1;
    new arraySize;

    for (;;) {
        #if !defined UNSAFE_SERDEARRSTR
        if (arraySize >= arrayCapacity)
            break;
        #endif

        new value;

        for (; string[i] != ' '; --i) {
            value <<= 6;
            value += TABLE[string[i]];
        }

        --i;

        if (string[i] == '-') {
            --i;
            value = -value;
        }

        array[arraySize++] = value;

        if (i < 7)
            break;
    }

    return arraySize;
}
