#include <ctype.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <sys/mount.h>
#include <sys/param.h>
#include <sys/sysctl.h>
#include "diag.h"

#define A5_GETBLOCKSIZE _IOR('d', 24, uint32_t)

int diag_free(const char *path, uint64_t *free_bytes, uint64_t *total_bytes) {
    struct statfs s;
    if (statfs(path, &s) != 0) return -1;
    *free_bytes = (uint64_t)s.f_bavail * (uint64_t)s.f_bsize;
    *total_bytes = (uint64_t)s.f_blocks * (uint64_t)s.f_bsize;
    return 0;
}

static void print_sysctl(const char *label, const char *key) {
    char v[128] = {0};
    size_t n = sizeof v - 1;
    printf("%s: %s\n", label, sysctlbyname(key, v, &n, NULL, 0) == 0 ? v : "unreadable");
}

int diag_device(char *board, char *machine, size_t size) {
    static const char *a5[] = {"iPad2,1", "iPad2,2", "iPad2,3", "iPad2,4", "iPad2,5", "iPad2,6", "iPad2,7",
                               "iPad3,1", "iPad3,2", "iPad3,3", "iPhone4,1", "iPod5,1"};
    size_t n = size - 1, m = size - 1, i;
    memset(board, 0, size);
    memset(machine, 0, size);
    if (sysctlbyname("hw.model", board, &n, NULL, 0) || sysctlbyname("hw.machine", machine, &m, NULL, 0)) return 0;
    for (i = 0; board[i]; i++) board[i] = (char)tolower((unsigned char)board[i]);
    for (i = 0; i < sizeof a5 / sizeof *a5; i++)
        if (!strcmp(machine, a5[i])) return 1;
    return 0;
}

int diag_status(void) {
    char board[32], device[32];
    const char *paths[] = {"/", "/private/var"};
    uint64_t mem = 0, f, t;
    size_t n = sizeof mem;
    int i;
    printf("A5/A5X: %s\n", diag_device(board, device, sizeof board) ? "supported" : "not supported");
    print_sysctl("Model", "hw.machine");
    print_sysctl("Board", "hw.model");
    print_sysctl("Build", "kern.osversion");
    if (sysctlbyname("hw.memsize", &mem, &n, NULL, 0) == 0)
        printf("RAM: %llu MB\n", (unsigned long long)(mem >> 20));
    for (i = 0; i < 2; i++)
        if (diag_free(paths[i], &f, &t) == 0)
            printf("%s: %llu / %llu MB free\n", paths[i], (unsigned long long)(f >> 20), (unsigned long long)(t >> 20));
    printf("Second partition: %s\n", access("/dev/disk0s1s3", F_OK) == 0 ? "present" : "none");
    return 0;
}

static uint64_t le(const unsigned char *p, int n) {
    uint64_t v = 0;
    while (n--) v = (v << 8) | p[n];
    return v;
}

int diag_disks(void) {
    uint32_t bs = 0, i, count, size;
    uint64_t table;
    unsigned char *head = NULL, *ent = NULL;
    size_t len;
    int rc = 1, fd = open("/dev/rdisk0s1", O_RDONLY);
    if (fd < 0) { perror("rdisk0s1"); return 1; }
    if (ioctl(fd, A5_GETBLOCKSIZE, &bs) != 0 || bs < 512 || bs > 65536) goto done;
    printf("Block size: %u\n", bs);
    head = malloc(bs);
    if (!head || pread(fd, head, bs, bs) != (ssize_t)bs || memcmp(head, "EFI PART", 8)) goto done;
    table = le(head + 72, 8);
    count = (uint32_t)le(head + 80, 4);
    size = (uint32_t)le(head + 84, 4);
    if (count > 128 || size < 128 || size > 512) goto done;
    len = ((size_t)count * size + bs - 1) / bs * bs;
    ent = malloc(len);
    if (!ent || pread(fd, ent, len, (off_t)(table * bs)) != (ssize_t)len) goto done;
    for (i = 0; i < count; i++) {
        unsigned char *e = ent + (size_t)i * size;
        uint64_t first = le(e + 32, 8), last = le(e + 40, 8);
        char name[37] = {0};
        int k;
        if (!first) continue;
        for (k = 0; k < 36; k++) name[k] = (char)e[56 + 2 * k];
        printf("%u: %-12s %llu-%llu  %llu MB  attr %016llx\n", i + 1, name,
               (unsigned long long)first, (unsigned long long)last,
               (unsigned long long)((last - first + 1) * bs >> 20), (unsigned long long)le(e + 48, 8));
    }
    rc = 0;
done:
    if (rc) puts("Could not read partition table");
    free(head);
    free(ent);
    close(fd);
    return rc;
}
