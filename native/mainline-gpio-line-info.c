/* SPDX-License-Identifier: MIT
 * Read-only GPIO line ownership metadata. Never request/change a GPIO line.
 */
#include <fcntl.h>
#include <linux/gpio.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>
int main(int argc, char **argv) {
    if (argc != 3) return 2;
    char *end;
    unsigned long index = strtoul(argv[2], &end, 10);
    if (*end || index > 4095) return 2;
    int fd = open(argv[1], O_RDONLY | O_CLOEXEC);
    if (fd < 0) { perror("open"); return 1; }
    struct gpiochip_info chip = {0};
    struct gpioline_info info = { .line_offset = (unsigned int)index };
    if (ioctl(fd, GPIO_GET_CHIPINFO_IOCTL, &chip) < 0 || index >= chip.lines ||
        ioctl(fd, GPIO_GET_LINEINFO_IOCTL, &info) < 0) {
        perror("line info"); close(fd); return 1;
    }
    printf("chip=%.*s label=%.*s lines=%u offset=%u name=%.*s consumer=%.*s flags=0x%x\n",
           (int)sizeof(chip.name), chip.name, (int)sizeof(chip.label), chip.label,
           chip.lines, info.line_offset, (int)sizeof(info.name), info.name,
           (int)sizeof(info.consumer), info.consumer, info.flags);
    close(fd);
    return 0;
}
