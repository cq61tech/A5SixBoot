#import "Runner.h"
#include <fcntl.h>
#include <spawn.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static int spawnHelper(NSArray *args, pid_t *pid) {
    const char *path = "/usr/libexec/a5sixboot/a5sixhelper";
    int master = posix_openpt(O_RDWR | O_NOCTTY);
    if (master < 0) return -1;
    if (grantpt(master) || unlockpt(master)) { close(master); return -1; }
    int slave = open(ptsname(master), O_RDWR | O_NOCTTY);
    if (slave < 0) { close(master); return -1; }
    char *argv[16] = {(char *)path};
    NSUInteger n = MIN(args.count, (NSUInteger)14);
    for (NSUInteger i = 0; i < n; i++) argv[i + 1] = (char *)[args[i] UTF8String];
    posix_spawn_file_actions_t fa;
    posix_spawn_file_actions_init(&fa);
    posix_spawn_file_actions_adddup2(&fa, slave, 1);
    posix_spawn_file_actions_adddup2(&fa, slave, 2);
    posix_spawn_file_actions_addclose(&fa, master);
    posix_spawn_file_actions_addclose(&fa, slave);
    int rc = posix_spawn(pid, path, &fa, NULL, argv, environ);
    posix_spawn_file_actions_destroy(&fa);
    close(slave);
    if (rc) { close(master); return -1; }
    return master;
}

void A5Run(NSArray *args, void (^output)(NSString *), void (^done)(int)) {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        pid_t pid = 0;
        int fd = spawnHelper(args, &pid);
        int status = -1;
        if (fd >= 0) {
            NSMutableData *pending = [NSMutableData data];
            char buf[512];
            ssize_t n;
            while ((n = read(fd, buf, sizeof buf)) > 0) {
                [pending appendBytes:buf length:n];
                NSString *s = [[NSString alloc] initWithData:pending encoding:NSUTF8StringEncoding];
                if (!s) continue;
                [pending setLength:0];
                dispatch_async(dispatch_get_main_queue(), ^{ output(s); });
            }
            close(fd);
            int w = 0;
            if (waitpid(pid, &w, 0) == pid && WIFEXITED(w)) status = WEXITSTATUS(w);
        }
        dispatch_async(dispatch_get_main_queue(), ^{ done(status); });
    });
}
