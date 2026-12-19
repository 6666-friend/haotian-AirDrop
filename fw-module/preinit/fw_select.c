/*
 * KernelSU module preinit: point firmware_class at this module's firmware
 * directory, so that cnss2's request_firmware("amss20.bin") (and qcacld's
 * request_firmware("wlan/qca_cld/peach_v2/WCNSS_qcom_cfg.ini")) resolve to
 * the files shipped in /data/adb/modules/haotian_peach_fw/firmware instead of
 * the stock ones.  Nothing on any partition is modified.
 *
 * The trick is /sys/module/firmware_class/parameters/path: the firmware loader
 * prepends it to its search path.  It has to be written before the WLAN
 * firmware is requested -- i.e. before SELinux policy is loaded -- which is
 * exactly what KernelSU module preinit is for.
 *
 * Crash safety: a "pending" marker is written before the path is selected and
 * removed by service.sh once the boot completes.  If it is still present at
 * the next boot, the previous boot crashed or hung with the candidate
 * firmware: rename it to "skipped", leave the stock firmware in place, and let
 * service.sh disable the module.
 *
 * Ported from MiAirDrop (module/preinit/fw_select.c, GPL-3.0); only the state
 * directory and the log prefix differ.
 */
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#ifndef STATE
#define STATE "/metadata/haotian_peach_fw"
#endif
#define PENDING STATE "/pending"
#define SKIPPED STATE "/skipped"
#ifndef PARAM
#define PARAM "/sys/module/firmware_class/parameters/path"
#endif

static int write_file(const char *path, const char *data, int sync)
{
    int fd = open(path, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0600);
    if (fd < 0)
        return -1;
    size_t len = strlen(data);
    int rc = write(fd, data, len) == (ssize_t)len && (!sync || !fsync(fd)) ? 0 : -1;
    close(fd);
    return rc;
}

static void sync_dir(const char *path)
{
    int fd = open(path, O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    if (fd >= 0) {
        fsync(fd);
        close(fd);
    }
}

int main(int argc, char **argv)
{
    if (argc != 2) {
        fprintf(stderr, "usage: %s FIRMWARE_DIR\n", argv[0]);
        return 2;
    }
    mkdir(STATE, 0700);
    if (!access(PENDING, F_OK)) {
        rename(PENDING, SKIPPED);
        sync_dir(STATE);
        puts("haotian_peach_fw: previous boot unconfirmed, using stock firmware");
        return 0;
    }
    /* The marker must be durable before the firmware can be requested. */
    if (write_file(PENDING, "1\n", 1)) {
        perror("haotian_peach_fw: pending");
        return 1;
    }
    sync_dir(STATE);
    if (write_file(PARAM, argv[1], 0)) {
        perror("haotian_peach_fw: firmware_class.path");
        unlink(PENDING);
        return 1;
    }
    printf("haotian_peach_fw: firmware path %s\n", argv[1]);
    return 0;
}
