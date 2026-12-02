/*
 * AtomicInt.shim.h - the C11 atomic surface behind std::atomic::AtomicInt.
 *
 * The field is `_Atomic(int)`, so the wrappers take that pointer type directly
 * and every operation is seq_cst. A NULL receiver is a no-op (load returns 0),
 * matching the rest of the package's tolerance for NULL handles.
 *
 * License: MIT (see LICENSE).
 */
#ifndef CT_STD_ATOMIC_INT_SHIM_H
#define CT_STD_ATOMIC_INT_SHIM_H

#include <stdatomic.h>

static inline void std_atomic_int_init(_Atomic(int) *p, int x)
{
    if (!p) return;
    atomic_init(p, x);
}

static inline int std_atomic_int_load(_Atomic(int) *p)
{
    if (!p) return 0;
    return atomic_load_explicit(p, memory_order_seq_cst);
}

static inline void std_atomic_int_store(_Atomic(int) *p, int x)
{
    if (!p) return;
    atomic_store_explicit(p, x, memory_order_seq_cst);
}

static inline int std_atomic_int_fetch_add(_Atomic(int) *p, int x)
{
    if (!p) return 0;
    return atomic_fetch_add_explicit(p, x, memory_order_seq_cst);
}

static inline int std_atomic_int_compare_exchange(_Atomic(int) *p, int *expected, int desired)
{
    if (!p || !expected) return 0;
    return atomic_compare_exchange_strong_explicit(p, expected, desired,
                                                   memory_order_seq_cst,
                                                   memory_order_seq_cst);
}

#endif
