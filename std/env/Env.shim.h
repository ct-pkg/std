/*
 * Env.shim.h - getenv / setenv / unsetenv behind std::env.
 *
 * The copy-out policy lives here rather than in the mapping unit: a `.m.ct`
 * accepts only `#include` and `#define` in its prologue, so a function body has
 * to be in the shim.
 *
 * `stdpkg_env_get` returns -1 when the name is missing or the value (plus its NUL)
 * does not fit `cap`; the buffer is cleared in both cases. A present but empty
 * value returns 0. `stdpkg_env_set` always overwrites (`setenv` with overwrite=1).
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

#ifndef CT_STD_ENV_ENV_SHIM_H
#define CT_STD_ENV_ENV_SHIM_H

#include <stdlib.h>
#include <string.h>

static inline int stdpkg_env_get(const char *name, char *out, int cap)
{
    const char *value;
    size_t len;

    if (!name || !*name || !out || cap <= 0) return -1;
    value = getenv(name);
    if (!value) {
        out[0] = 0;
        return -1;
    }
    len = strlen(value);
    if ((int)len + 1 > cap) {
        out[0] = 0;
        return -1;
    }
    memcpy(out, value, len + 1);
    return (int)len;
}

static inline int stdpkg_env_set(const char *name, const char *value)
{
    if (!name || !*name || !value) return -1;
    return setenv(name, value, 1) == 0 ? 0 : -1;
}

static inline int stdpkg_env_unset(const char *name)
{
    if (!name || !*name) return -1;
    return unsetenv(name) == 0 ? 0 : -1;
}

#endif
