/* SPDX-License-Identifier: MIT
 * Bounded, read-only evdev observation; no UI, injection, or firmware access.
 */
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <linux/input.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <time.h>
#include <unistd.h>

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}
int main(int argc, char **argv) {
    if (argc != 3) return 2;
    char *end;
    long seconds = strtol(argv[2], &end, 10);
    if (*end || seconds < 1 || seconds > 120) return 2;
    int fd = open(argv[1], O_RDONLY | O_CLOEXEC);
    if (fd < 0) { perror("open"); return 1; }
    char name[256] = {0};
    struct input_absinfo ax, ay;
    if (ioctl(fd, EVIOCGNAME(sizeof(name)), name) < 0 ||
        strcmp(name, "Himax Touchscreen") ||
        ioctl(fd, EVIOCGABS(ABS_MT_POSITION_X), &ax) < 0 ||
        ioctl(fd, EVIOCGABS(ABS_MT_POSITION_Y), &ay) < 0) {
        fprintf(stderr, "Wrong input device or missing axes\n"); close(fd); return 1;
    }
    setvbuf(stdout, NULL, _IOLBF, 0);
    printf("READY name=%s x=%d..%d y=%d..%d seconds=%ld\n", name,
           ax.minimum, ax.maximum, ay.minimum, ay.maximum, seconds);
    int slot = 0, active[10] = {0};
    unsigned downs=0, ups=0, moves=0, frames=0, drops=0, bounds=0, max_active=0;
    unsigned run=0, longest=0;
    int xmin=INT_MAX, xmax=INT_MIN, ymin=INT_MAX, ymax=INT_MIN;
    double until = now() + seconds;
    while (now() < until) {
        struct pollfd p = { .fd=fd, .events=POLLIN };
        int ready = poll(&p, 1, 100);
        if (ready < 0 && errno == EINTR) continue;
        if (ready < 0 || (p.revents & (POLLERR|POLLHUP|POLLNVAL))) { close(fd); return 1; }
        if (!ready) continue;
        struct input_event ev[64];
        ssize_t n = read(fd, ev, sizeof(ev));
        if (n <= 0 || n % sizeof(ev[0])) { close(fd); return 1; }
        for (size_t i=0; i<(size_t)n/sizeof(ev[0]); i++) {
            if (ev[i].type == EV_SYN && ev[i].code == SYN_DROPPED) drops++;
            if (ev[i].type == EV_ABS) {
                int v=ev[i].value;
                if (ev[i].code == ABS_MT_SLOT) {
                    if (v < 0 || v >= 10) { close(fd); return 1; }
                    slot=v;
                } else if (ev[i].code == ABS_MT_TRACKING_ID) {
                    if (v >= 0) { downs++; active[slot]=1; }
                    else { ups++; active[slot]=0; }
                } else if (ev[i].code == ABS_MT_POSITION_X) {
                    moves++;
                    if (v < xmin) xmin=v;
                    if (v > xmax) xmax=v;
                    if (v < ax.minimum || v > ax.maximum) bounds++;
                } else if (ev[i].code == ABS_MT_POSITION_Y) {
                    moves++;
                    if (v < ymin) ymin=v;
                    if (v > ymax) ymax=v;
                    if (v < ay.minimum || v > ay.maximum) bounds++;
                }
            }
            if (ev[i].type == EV_SYN && ev[i].code == SYN_REPORT) {
                unsigned count=0;
                for (int j=0; j<10; j++) count+=(unsigned)active[j];
                frames++;
                if (count > max_active) max_active=count;
                if (count) { run++; if (run > longest) longest=run; } else run=0;
            }
        }
    }
    unsigned remaining=0;
    for (int j=0; j<10; j++) remaining+=(unsigned)active[j];
    printf("RESULT downs=%u ups=%u moves=%u frames=%u max_active=%u longest_active_frames=%u remaining=%u dropped=%u out_of_bounds=%u x_min=%d x_max=%d y_min=%d y_max=%d\n",
           downs,ups,moves,frames,max_active,longest,remaining,drops,bounds,xmin,xmax,ymin,ymax);
    close(fd);
    return drops || bounds ? 1 : 0;
}
