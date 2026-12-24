/* SPDX-License-Identifier: MIT
 * Explicit bounded diagnostic recovery deadline, RAM-root-only deployment.
 * 30-1800 s. It does not survive a switch to a new root, even as "@name".
 * Does not flash, mount or change persistent storage. Requires root on tablet.
 */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <linux/reboot.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>
int main(int argc, char **argv) {
    if (argc != 2 || geteuid() != 0) return 2;
    char *end;
    long seconds = strtol(argv[1], &end, 10);
    if (*end || seconds < 30 || seconds > 1800) return 2;
    pid_t pid = fork();
    if (pid < 0) return 1;
    if (pid > 0) { printf("%ld\n", (long)pid); return 0; }
    if (setsid() < 0) _exit(1);
    int fd = open("/dev/null", O_RDWR);
    if (fd < 0) _exit(1);
    for (int i=0; i<3; i++) if (dup2(fd,i) < 0) _exit(1);
    if (fd > 2) close(fd);
    struct timespec delay = {seconds, 0};
    while (nanosleep(&delay, &delay) < 0) if (errno != EINTR) _exit(1);
    syscall(SYS_reboot, LINUX_REBOOT_MAGIC1, LINUX_REBOOT_MAGIC2,
            LINUX_REBOOT_CMD_RESTART2, "recovery");
    _exit(1);
}
