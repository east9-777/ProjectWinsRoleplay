/*-------------------------------------------------------- ---*
 * Copyright (c) Maicol Castro <maicolcastro.abc@gmail.com>.  *
 * Do not remove this comment. Respect the work of others.    *
 *                                                            *
 * Distributed under the BSD 3-Clause License.                *
 * See https://opensource.org/license/bsd-3-clause.           *
 *------------------------------------------------------------*/

#if defined _INC_Pool
    #endinput
#endif
#define _INC_Pool

// 0 -> Free elements.
// 1 -> Non-free elements.

#define POOL_INVALID_VAL -1

#define Pool_Head0(%0) %0[0]
#define Pool_Tail0(%0) %0[1]

#define Pool_Head1(%0) %0[2]
#define Pool_Tail1(%0) %0[3]

#define Pool_Next(%0,%1) %0[4 + (%1) * 2 + 0]
#define Pool_Prev(%0,%1) %0[4 + (%1) * 2 + 1]

#define Pool:%0<%1> %0[4 + (%1) * 2]

stock Pool_Init(data[], size = sizeof data) {
    new numElements = (size - 4) / 2;

    for (new i; i < numElements; ++i) {
        Pool_Next(data, i) = i + 1;
        Pool_Prev(data, i) = i - 1;
    }

    Pool_Prev(data, 0) = POOL_INVALID_VAL;
    Pool_Next(data, numElements - 1) = POOL_INVALID_VAL;

    Pool_Head0(data) = 0;
    Pool_Tail0(data) = numElements - 1;

    Pool_Head1(data) = POOL_INVALID_VAL;
    Pool_Tail1(data) = POOL_INVALID_VAL;
}

stock Pool_Release(data[]) {
    Pool_Head0(data) = POOL_INVALID_VAL;
    Pool_Tail0(data) = POOL_INVALID_VAL;

    Pool_Head1(data) = POOL_INVALID_VAL;
    Pool_Tail1(data) = POOL_INVALID_VAL;
}

static stock Add(data[], &head, &tail, val) {
    if (tail == POOL_INVALID_VAL) {
        head = val;
        tail = val;
    }
    else {
        Pool_Next(data, tail) = val;
        Pool_Prev(data, val) = tail;
        tail = val;
    }

    Pool_Next(data, val) = POOL_INVALID_VAL;
}

static stock Remove(data[], &head, &tail, val) {
    new next = Pool_Next(data, val);
    new prev = Pool_Prev(data, val);

    if (next != POOL_INVALID_VAL)
        Pool_Prev(data, next) = prev;

    if (prev != POOL_INVALID_VAL)
        Pool_Next(data, prev) = next;

    if (val == head)
        head = next;

    if (val == tail)
        tail = prev;

    Pool_Next(data, val) = POOL_INVALID_VAL;
    Pool_Prev(data, val) = POOL_INVALID_VAL;
}

stock Pool_Alloc(data[], forceVal = POOL_INVALID_VAL) {
    new val;

    if (forceVal == POOL_INVALID_VAL) {
        val = Pool_Head0(data);

        if (val == POOL_INVALID_VAL)
            return -1;
    }
    else {
        val = forceVal;
    }

    Remove(data, Pool_Head0(data), Pool_Tail0(data), val);
    Add(data, Pool_Head1(data), Pool_Tail1(data), val);

    return val;
}

stock Pool_Dealloc(data[], val) {
    Remove(data, Pool_Head1(data), Pool_Tail1(data), val);
    Add(data, Pool_Head0(data), Pool_Tail0(data), val);
}

stock bool:Pool_IsFull(const data[]) {
    return Pool_Head0(data) == POOL_INVALID_VAL;
}

#define p0foreach(new%0:%1) \
for (new %0 = Pool_Head0(%1), i@n = (%0 == POOL_INVALID_VAL ? -1 : Pool_Next(%1,%0)); %0 != POOL_INVALID_VAL; %0 = i@n, i@n = Pool_Next(%1,%0))

#define p1foreach(new%0:%1) \
for (new %0 = Pool_Head1(%1), i@n = (%0 == POOL_INVALID_VAL ? -1 : Pool_Next(%1,%0)); %0 != POOL_INVALID_VAL; %0 = i@n, i@n = Pool_Next(%1,%0))
