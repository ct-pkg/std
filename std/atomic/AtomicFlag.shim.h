/*
 * AtomicFlag.shim.h - the seq_cst exchange behind std::atomic::AtomicFlag.
 *
 * The storage is `_Atomic(int)`; `test_and_set` is an atomic exchange to 1 and
 * returns the old value. This is deliberately not C's `atomic_flag`, whose
 * width is 1 byte (see docs/design/atomic-abi-probe.md).
 *
 * License: MIT (see LICENSE).
 */
#ifndef CT_STD_ATOMIC_FLAG_SHIM_H
#define CT_STD_ATOMIC_FLAG_SHIM_H

#include <stdatomic.h>

static inline void std_atomic_flag_clear(_Atomic(int) *p)
{
    if (!p) return;
    atomic_store_explicit(p, 0, memory_order_seq_cst);
}

static inline int std_atomic_flag_test_and_set(_Atomic(int) *p)
{
    if (!p) return 0;
    return atomic_exchange_explicit(p, 1, memory_order_seq_cst);
}

#endif
