#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <zlib.h>
#include "diag.h"

#define TAIL 65557
#define LIMIT 1048576

static uint32_t le(const unsigned char *p, int n) {
    uint32_t v = 0;
    while (n--) v = (v << 8) | p[n];
    return v;
}

static const char *want_board, *want_machine;

static int check_text(const char *text, const char *version) {
    const char *p = strstr(text, "<key>ProductVersion</key>");
    char found[16] = {0};
    if (p) p = strstr(p, "<string>");
    if (!p || sscanf(p + 8, "%15[0-9.]", found) != 1) { puts("Could not read version"); return 1; }
    printf("Version: %s\n", found);
    if (strcmp(found, version)) { puts("Does not match the selected version"); return 1; }
    if (!strstr(text, want_machine)) { printf("No %s entry found\n", want_machine); return 1; }
    puts("Manifest check passed (signature and integrity not verified)");
    return 0;
}

static char *read_entry(FILE *f, long local, uint32_t method, uint32_t csize, uint32_t usize) {
    unsigned char h[30], *in = NULL;
    char *out = NULL;
    int ok = 0;
    z_stream z;
    if (csize > LIMIT || usize > LIMIT || fseek(f, local, SEEK_SET) || fread(h, 1, 30, f) != 30) return NULL;
    if (fseek(f, (long)(le(h + 26, 2) + le(h + 28, 2)), SEEK_CUR)) return NULL;
    in = malloc(csize + 1);
    out = calloc(1, usize + 1);
    if (in && out && fread(in, 1, csize, f) == csize) {
        if (method == 0 && csize == usize) {
            memcpy(out, in, usize);
            ok = 1;
        } else if (method == 8) {
            memset(&z, 0, sizeof z);
            z.next_in = in;
            z.avail_in = csize;
            z.next_out = (unsigned char *)out;
            z.avail_out = usize;
            if (inflateInit2(&z, -MAX_WBITS) == Z_OK) {
                ok = inflate(&z, Z_FINISH) == Z_STREAM_END;
                inflateEnd(&z);
            }
        }
    }
    free(in);
    if (!ok) { free(out); return NULL; }
    return out;
}

static int check_zip(FILE *f, long size, const char *version) {
    long tail = size < TAIL ? size : TAIL, i, pos;
    unsigned char *buf = malloc((size_t)tail), h[46];
    uint32_t count = 0, n, method = 0, csize = 0, usize = 0;
    long local = -1;
    int board = 0, rc = 1;
    char name[256], tree[64], *text;
    snprintf(tree, sizeof tree, "DeviceTree.%s.", want_board);
    pos = -1;
    if (!buf || fseek(f, size - tail, SEEK_SET) || fread(buf, 1, (size_t)tail, f) != (size_t)tail) goto done;
    for (i = tail - 22; i >= 0; i--)
        if (!memcmp(buf + i, "PK\5\6", 4)) {
            count = le(buf + i + 10, 2);
            pos = (long)le(buf + i + 16, 4);
            break;
        }
    if (pos < 0 || fseek(f, pos, SEEK_SET)) goto done;
    for (n = 0; n < count; n++) {
        uint32_t len, skip;
        if (fread(h, 1, 46, f) != 46 || memcmp(h, "PK\1\2", 4)) goto done;
        len = le(h + 28, 2);
        skip = le(h + 30, 2) + le(h + 32, 2);
        if (len >= sizeof name) { if (fseek(f, (long)(len + skip), SEEK_CUR)) goto done; continue; }
        if (fread(name, 1, len, f) != len || fseek(f, (long)skip, SEEK_CUR)) goto done;
        name[len] = 0;
        if (strstr(name, tree)) board = 1;
        if (!strcmp(name, "Restore.plist")) {
            method = le(h + 10, 2);
            csize = le(h + 20, 4);
            usize = le(h + 24, 4);
            local = (long)le(h + 42, 4);
        }
    }
    printf("%s DeviceTree: %s\n", want_board, board ? "found" : "missing");
    if (!board || local < 0) goto done;
    text = read_entry(f, local, method, csize, usize);
    if (text) { rc = check_text(text, version); free(text); }
done:
    if (rc) puts("IPSW check failed");
    free(buf);
    return rc;
}

int diag_ipsw(const char *path, const char *version, const char *board, const char *machine) {
    FILE *f = fopen(path, "rb");
    size_t len = strlen(path);
    long size;
    int rc = 1;
    want_board = board;
    want_machine = machine;
    if (!f) { perror("file"); return 1; }
    if (fseek(f, 0, SEEK_END) || (size = ftell(f)) <= 0) { puts("Could not read file"); fclose(f); return 1; }
    if (len > 6 && !strcmp(path + len - 6, ".plist")) {
        char *text = size <= LIMIT ? calloc(1, (size_t)size + 1) : NULL;
        rewind(f);
        if (text && fread(text, 1, (size_t)size, f) == (size_t)size) rc = check_text(text, version);
        else puts("Could not read manifest");
        free(text);
    } else {
        rc = check_zip(f, size, version);
    }
    fclose(f);
    return rc;
}
