#ifndef A5_SAFETY_H
#define A5_SAFETY_H
#include <stdint.h>
#define A5_MIB 1048576ULL
#define A5_SYSTEM_MIN_MB 1280ULL
#define A5_DATA_MIN_MB 1024ULL
#define A5_HOST_RESERVE_MB 500ULL
int gate_bootargs(const char *s);
int gate_partition_name(const char *name);
int gate_fixkeybag(int no_effaceable_verified);
int gate_disk_write(void);
int gate_sizes(uint64_t free_bytes, uint64_t system_mb, uint64_t data_mb);
#endif
