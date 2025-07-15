/*---------------------------------------------------------------------------------------------
 *  File: Core/SaveAll.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

PUBLIC:SaveAllWithBenchmark() {
    new Timestamp:startTs = Now();
    new startTickCount = GetTickCount();

    SendClientMessageToAll(0x0E73FEFF, "[WINS Roleplay] {FFFFFF}Salvando todos os dados do servidor...");

    CallLocalFunction("SaveAll");

    new Timestamp:endTs = Now();
    new endTickCount = GetTickCount();

    new timeElapsed[16];
    TimeFormat(endTs - startTs, "%H:%M:%S", timeElapsed);

    SendClientMessageToAll(
        0x0E73FEFF,
        "[WINS Roleplay] {FFFFFF}Todos os dados salvos. Tempo: %s:%03d",
        timeElapsed,
        (startTickCount - endTickCount) % 1000
    );
}

hook OnDatabaseLoaded() {
    SetPreciseTimer("SaveAllWithBenchmark", 3_600_000 /* 1 Hour */, true);

    return 1;
}

public OnRuntimeError(code, &bool:suppress) {
    // PrintBacktrace();
    // PrintNativeBacktrace();
    CallLocalFunction("SaveAll");
    suppress = false;
}
