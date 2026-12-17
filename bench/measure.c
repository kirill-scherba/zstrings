// Linux: report child wall time in microseconds and peak RSS in KiB.
#include <stdio.h>
#include <sys/wait.h>
#include <sys/resource.h>
#include <time.h>
#include <unistd.h>

int main(int argc, char **argv) {
    struct timespec a, b;
    struct rusage usage;
    int status;
    if (argc < 2 || clock_gettime(CLOCK_MONOTONIC, &a)) return 1;
    pid_t pid = fork();
    if (!pid) {
        execv(argv[1], argv + 1);
        _exit(127);
    }
    if (pid < 0 || wait4(pid, &status, 0, &usage) != pid ||
        !WIFEXITED(status) || WEXITSTATUS(status) ||
        clock_gettime(CLOCK_MONOTONIC, &b)) return 1;
    fprintf(stderr, "%lld %ld\n", (b.tv_sec-a.tv_sec)*1000000LL +
            (b.tv_nsec-a.tv_nsec)/1000, usage.ru_maxrss);
}
