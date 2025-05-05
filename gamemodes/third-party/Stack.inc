// Copyright 2025 Maicol Castro <maicolcastro.abc@gmail.com>.
// Distributed under the MIT License.
// See LICENSE.txt in the root directory of this project
// or at https://opensource.org/license/mit.

#if defined _INC_guil2k7_stack
    #endinput
#endif
#define _INC_guil2k7_stack

#define Stack:%0<%1> %0[(%1) + 2]

#define Stack_GetCapacity(%0) ((%0)[0])
#define Stack_GetLength(%0) ((%0)[1])

stock Stack_Init(stack[], bufSize = sizeof stack) {
    assert bufSize > 2;

    stack[0] = bufSize - 2;
    stack[1] = 0;
}

stock Stack_Clear(stack[]) {
    stack[1] = 0;
}

stock bool:Stack_PushInt(stack[], value) {
    if (stack[1] + 1 > stack[0])
        return false;

    stack[2 + stack[1]++] = value;

    return true;
}

stock bool:Stack_PushArray(stack[], const data[], size) {
    new stackCapacity = stack[0];
    new stackLength = stack[1];

    if (stackLength + size + 1 > stackCapacity)
        return false;

    memcpy(stack[2 + stackLength], data, 0, size * 4, stackCapacity - stackLength);
    stack[2 + stackLength + size] = size;

    stack[1] += size + 1;

    return true;
}

stock bool:Stack_PushBool(stack[], bool:value) {
    return Stack_PushInt(stack, _:value);
}

stock bool:Stack_PushFloat(stack[], Float:value) {
    return Stack_PushInt(stack, _:value);
}

stock bool:Stack_PushString(stack[], const string[]) {
    return Stack_PushArray(stack, string, strlen(string) + 1);
}

stock Stack_PopInt(stack[]) {
    if (stack[1] < 1)
        return 0;

    return stack[2 + (--stack[1])];
}

stock Stack_PopArray(stack[], dst[], maxSize = sizeof dst) {
    new stackLength = stack[1];

    if (stackLength < 1)
        return 0;

    new size = stack[2 + stackLength - 1];

    if (size + 1 > stackLength)
        return 0;

    memcpy(dst, stack[2 + stackLength - 1 - size], 0, size * 4, maxSize);
    stack[1] -= size + 1;

    return size;
}

stock bool:Stack_PopBool(stack[]) {
    return bool:Stack_PopInt(stack);
}

stock Float:Stack_PopFloat(stack[]) {
    return Float:Stack_PopInt(stack);
}

stock Stack_PopString(stack[], string[], maxLength = sizeof string) {
    return Stack_PopArray(stack, string, maxLength);
}
