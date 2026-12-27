#include <string.h>
#include <strings.h>
#include "safety.h"

int gate_bootargs(const char *s) {
    static const char *banned[] = {"boot-partition", "boot-command", "auto-boot"};
    static const char allowed[] = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-=./ ";
    size_t i;
    if (!s || strlen(s) > 128 || strspn(s, allowed) != strlen(s)) return 0;
    for (i = 0; i < sizeof banned / sizeof *banned; i++)
        if (strstr(s, banned[i])) return 0;
    return 1;
}

int gate_partition_name(const char *name) {
    return name && *name && strcasecmp(name, "System") != 0;
}

int gate_fixkeybag(int no_effaceable_verified) {
    return no_effaceable_verified == 1;
}

int gate_disk_write(void) {
    return 0;
}

int gate_sizes(uint64_t free_bytes, uint64_t system_mb, uint64_t data_mb) {
    if (system_mb < A5_SYSTEM_MIN_MB || data_mb < A5_DATA_MIN_MB) return 0;
    if (system_mb > 8192 || data_mb > 12288) return 0;
    return free_bytes >= (system_mb + data_mb + A5_HOST_RESERVE_MB) * A5_MIB;
}
