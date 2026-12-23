// The app's entry point. An app opened from Finder starts in "/", so move to
// Contents/Resources, where the fonts are, and hand over to the program.
#include <libgen.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char **argv) {
    char raw[PATH_MAX], self[PATH_MAX], path[PATH_MAX];
    uint32_t size = sizeof raw;
    if (_NSGetExecutablePath(raw, &size) != 0 || !realpath(raw, self)) {
        return 1;
    }
    const char *macos = dirname(self);
    snprintf(path, sizeof path, "%s/../Resources", macos);
    if (chdir(path) != 0) {
        perror(path);
        return 1;
    }
    snprintf(path, sizeof path, "%s/cockpit-bin", macos);
    execv(path, argv);
    perror(path);
    return 1;
}
