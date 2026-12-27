#ifndef A5_DIAG_H
#define A5_DIAG_H
#include <stddef.h>
#include <stdint.h>
int diag_free(const char *path, uint64_t *free_bytes, uint64_t *total_bytes);
int diag_status(void);
int diag_disks(void);
int diag_device(char *board, char *machine, size_t size);
int diag_ipsw(const char *path, const char *version, const char *board, const char *machine);
#endif
