/*
 * Process.shim.h - declarations for the std::process C core.
 *
 * The implementation is in Process.shim.c so _POSIX_C_SOURCE precedes every
 * system header; this header exposes no system types.
 *
 * License: MIT (see LICENSE).
 */

#ifndef CT_STD_PROCESS_PROCESS_SHIM_H
#define CT_STD_PROCESS_PROCESS_SHIM_H

int stdpkg_process_get_pid(void);
int stdpkg_process_get_parent_pid(void);
int stdpkg_process_get_uid(void);
int stdpkg_process_get_effective_uid(void);
int stdpkg_process_get_gid(void);
int stdpkg_process_get_effective_gid(void);
int stdpkg_process_fork(void);
int stdpkg_process_execute(const char *path, char **argv);
int stdpkg_process_execute_search(const char *file, char **argv);
int stdpkg_process_execute_environment(const char *path, char **argv, char **envp);
int stdpkg_process_system(const char *command);
void stdpkg_process_exit(int code);
void stdpkg_process_abort(void);
void * stdpkg_process_pipe_open(const char *command, const char *mode);
int stdpkg_process_pipe_close(void *pipe);
int stdpkg_process_wait_pid(int pid, int *status, int options);
int stdpkg_process_wait_any(int *status);
int stdpkg_process_wait_no_hang(void);
int stdpkg_process_is_exited(int status);
int stdpkg_process_is_signaled(int status);
int stdpkg_process_exit_status_code(int status);
int stdpkg_process_termination_signal(int status);
int stdpkg_process_signal(int signum, void *handler);
int stdpkg_process_raise_signal(int signum);
int stdpkg_process_kill(int pid, int signum);
int stdpkg_process_alarm(int seconds);
int stdpkg_process_pause(void);
int stdpkg_process_sigint(void);
int stdpkg_process_sigterm(void);
int stdpkg_process_sigkill(void);
int stdpkg_process_sigalrm(void);
int stdpkg_process_sigchld(void);
int stdpkg_process_sighup(void);
int stdpkg_process_sigusr1(void);
int stdpkg_process_sigusr2(void);
int stdpkg_process_sigrtmin(void);
int stdpkg_process_sigrtmax(void);

#endif
