#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "diag.h"
#include "safety.h"

static int flag(const char *s) {
    return !strcmp(s, "0") || !strcmp(s, "1");
}

static int number(const char *s, uint64_t *v) {
    char *end;
    if (*s < '0' || *s > '9' || strlen(s) > 6) return 0;
    *v = strtoull(s, &end, 10);
    return !*end;
}

static int plan(char **a) {
    int dual = !strcmp(a[0], "dualboot");
    uint64_t sys, data, f, t;
    if ((!dual && strcmp(a[0], "ram")) || !number(a[1], &sys) || !number(a[2], &data)
        || !flag(a[3]) || !flag(a[4]) || !flag(a[5]) || !gate_bootargs(a[6])) {
        puts("Invalid parameter");
        return 2;
    }
    if (diag_free("/private/var", &f, &t)) { puts("statfs failed"); return 1; }
    puts("DRY_RUN: nothing is written to disk");
    printf("Mode: %s\n", dual ? "Repartitioned dual-boot" : "RAM boot");
    printf("Free space: %llu MB\n", (unsigned long long)(f >> 20));
    if (dual) {
        printf("System %llu MB, Data %llu MB, host reserve %llu MB\n",
               (unsigned long long)sys, (unsigned long long)data, A5_HOST_RESERVE_MB);
        if (!gate_sizes(f, sys, data)) { puts("SafetyGate: invalid size or not enough free space"); return 1; }
        puts("Space for the IPSW and temporary rootfs is not included");
    }
    printf("Jailbreak %s, Hacktivate %s, Verbose %s\n",
           *a[3] == '1' ? "on" : "off", *a[4] == '1' ? "on" : "off", *a[5] == '1' ? "on" : "off");
    printf("boot-args: %s\n", a[6]);
    printf("Disk write gate: %s\n", gate_disk_write() ? "on" : "off");
    return 0;
}

static int user_path(const char *p) {
    return (!strncmp(p, "/var/mobile/", 12) || !strncmp(p, "/private/var/mobile/", 20)) && !strstr(p, "..");
}

int main(int argc, char **argv) {
    uid_t caller = getuid();
    char board[32], machine[32];
    int supported;
    setvbuf(stdout, NULL, _IONBF, 0);
    if (argc < 2 || (caller != 0 && caller != 501)) return 2;
    if (argc == 2 && !strcmp(argv[1], "inspect-disks")) {
        if (setgid(0) || setuid(0)) { puts("Could not get root"); return 1; }
        return diag_disks();
    }
    if (setgid(getgid()) || setuid(caller)) return 1;
    if (argc == 2 && !strcmp(argv[1], "status")) return diag_status();
    supported = diag_device(board, machine, sizeof board);
    if (!supported) { puts("Only A5/A5X devices are supported"); return 1; }
    if (argc == 4 && !strcmp(argv[1], "inspect-ipsw") && user_path(argv[2])) return diag_ipsw(argv[2], argv[3], board, machine);
    if (argc == 9 && !strcmp(argv[1], "plan-dry-run")) return plan(argv + 2);
    puts("Unknown command");
    return 2;
}
