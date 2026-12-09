/*
 * Search.shim.h - qsort / bsearch behind std::search.
 *
 * The comparator is a C function pointer. The CT side already types it as
 * `(const void *, const void *) => int`, so the shim takes the pointer
 * directly and casts nothing. That is the whole callback contract: a
 * comparator with the C `qsort` signature, no closures, no context argument.
 *
 * License: MIT (see LICENSE).
 */
/* The POSIX.1-2008 feature set: shims are the first headers in a generated
   consumer, so defining it here makes mkdir/readlink/telldir/fileno/setenv and
   friends visible under strict -std=c99 on glibc. */
#ifndef _XOPEN_SOURCE
#define _XOPEN_SOURCE 700
#endif

#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L
#endif

#ifndef CT_STD_SEARCH_SHIM_H
#define CT_STD_SEARCH_SHIM_H

#include <stdlib.h>

static inline void stdpkg_search_sort(char *base, int count, int elem_size,
                                   int (*cmp)(const void *, const void *))
{
    if (!base || count <= 1 || elem_size <= 0 || !cmp) return;
    qsort(base, (size_t)count, (size_t)elem_size, cmp);
}

/* Byte index of the matching element, or -1 when absent. The array must already
   be sorted by the same comparator. */
static inline int stdpkg_search_binary_search(char *base, int count, int elem_size,
                                           void *key,
                                           int (*cmp)(const void *, const void *))
{
    void *hit;

    if (!base || count <= 0 || elem_size <= 0 || !key || !cmp) return -1;
    hit = bsearch(key, base, (size_t)count, (size_t)elem_size, cmp);
    if (!hit) return -1;
    return (int)(((char *)hit - base) / elem_size);
}

#endif
