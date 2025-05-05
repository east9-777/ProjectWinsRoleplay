/*
Author: https://github.com/bmisiak
License: GNU LESSER GENERAL PUBLIC LICENSE. Version 3, 29 June 2007
*/

/* 
    # SetPreciseTimer returns timer_number, or 0 on failure.
        interval: miliseconds before the callback is triggered.
        repeat:  true/false. If false, the callback will only be called once.

    # Examples:
    SetPreciseTimer("EveryMinute",60000,true);
    SetPreciseTimer("EverySecond",1000,true,"ds",playerid,"Hello");
    new array[2] = {42,2}; SetPreciseTimer("AfterFiveSecs",5000,false,"dsaA",playerid,"world",array,sizeof(array));
*/
native SetPreciseTimer(const callback_name[], const interval, const repeat, const types_of_arguments[]="", {Float,_}:...);

/* 
    # ResetPreciseTimer returns timer_number, or 0 on failure.
        interval: miliseconds before the callback is triggered.
        repeat:  true/false. If false, the callback will only be called once.

    # Example:
    new timer_number = SetPreciseTimer("EverySecond",1000,true,"ds",playerid,"Hello");
    ResetPreciseTimer(timer_number,5000,true); // makes it run every 5 seconds instead
*/
native ResetPreciseTimer(const timer_number, const interval, const repeat);

/*
    # DeletePreciseTimer returns 1 if the timer existed or 0 on failure.
*/
native DeletePreciseTimer(const timer_number);

#if debug > 0

dbg_DeletePreciseTimer(const file[], line, const timer_number) {
    if (DeletePreciseTimer(timer_number) == 0) {
        printf("[ERROR::DeletePreciseTimer] Invalid timer ID.");
        printf("  -> File: %s", file);
        printf("  -> Line: %d", line);

        return 0;
    }

    return 1;
}

#if defined _ALS_DeletePreciseTimer
    #undef DeletePreciseTimer
#else
    #define _ALS_DeletePreciseTimer
#endif
#define DeletePreciseTimer(%0) dbg_DeletePreciseTimer(__file, __line, %0)

#endif // #if debug > 0
