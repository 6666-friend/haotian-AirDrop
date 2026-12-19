/*
 * Freestanding variant of fw_select (no libc, raw aarch64 syscalls).
 *
 * Same job as fw_select.c, but with zero runtime: it is a ~3 KB static ELF
 * that only issues openat/write/fsync/renameat/mkdirat/unlinkat.  It runs from
 * KernelSU module preinit, i.e. before SELinux policy loads and while very
 * little of userspace exists, so a plain libc-free binary is the safer choice.
 *
 * Crash safety: a "pending" marker is written before the path is selected and
 * removed by service.sh once the boot completes.  If it is still there at the
 * next boot, the previous boot crashed or hung: rename it to "skipped", stay
 * on the stock firmware, and let service.sh disable the module.
 */
#define AT_FDCWD_ (-100)
#define O_RDONLY_ 0
#define O_WRONLY_ 1
#define O_CREAT_ 0100
#define O_TRUNC_ 01000
#define O_DIRECTORY_ 040000

#define STATE_ "/metadata/haotian_peach_fw"
#define PENDING_ STATE_ "/pending"
#define SKIPPED_ STATE_ "/skipped"
#define PARAM_ "/sys/module/firmware_class/parameters/path"

#define SYS_MKDIRAT 34
#define SYS_UNLINKAT 35
#define SYS_RENAMEAT 38
#define SYS_OPENAT 56
#define SYS_CLOSE 57
#define SYS_WRITE 64
#define SYS_FSYNC 82
#define SYS_EXIT_GROUP 94

static long sc(long n, long a, long b, long c, long d)
{
	register long x8 __asm__("x8") = n;
	register long x0 __asm__("x0") = a;
	register long x1 __asm__("x1") = b;
	register long x2 __asm__("x2") = c;
	register long x3 __asm__("x3") = d;

	__asm__ volatile("svc #0"
			 : "+r"(x0)
			 : "r"(x8), "r"(x1), "r"(x2), "r"(x3)
			 : "memory", "cc");
	return x0;
}

static unsigned long slen(const char *s)
{
	unsigned long n = 0;

	while (s[n])
		n++;
	return n;
}

static void say(const char *s)
{
	sc(SYS_WRITE, 1, (long)s, (long)slen(s), 0);
}

static int open_rw(const char *path, long flags)
{
	return (int)sc(SYS_OPENAT, AT_FDCWD_, (long)path, flags | O_WRONLY_ | O_CREAT_,
		       0600);
}

static int write_all(int fd, const char *data, unsigned long len)
{
	long n = sc(SYS_WRITE, fd, (long)data, (long)len, 0);

	return n == (long)len ? 0 : -1;
}

static void sync_dir(const char *path)
{
	int fd = (int)sc(SYS_OPENAT, AT_FDCWD_, (long)path, O_RDONLY_ | O_DIRECTORY_, 0);

	if (fd >= 0) {
		sc(SYS_FSYNC, fd, 0, 0, 0);
		sc(SYS_CLOSE, fd, 0, 0, 0);
	}
}

/* argv[1] is the firmware directory.  Returns the process exit code. */
int cmain(long *sp)
{
	int argc = (int)sp[0];
	char **argv = (char **)(sp + 1);
	const char *dir;
	int fd;

	if (argc != 2) {
		say("fw_select: usage: fw_select FIRMWARE_DIR\n");
		return 2;
	}
	dir = argv[1];

	sc(SYS_MKDIRAT, AT_FDCWD_, (long)STATE_, 0700, 0);

	/* Leftover marker means the previous boot never finished with our
	 * firmware: leave the stock firmware alone and let service.sh disable us. */
	fd = (int)sc(SYS_OPENAT, AT_FDCWD_, (long)PENDING_, O_RDONLY_, 0);
	if (fd >= 0) {
		sc(SYS_CLOSE, fd, 0, 0, 0);
		sc(SYS_RENAMEAT, AT_FDCWD_, (long)PENDING_, AT_FDCWD_, (long)SKIPPED_);
		sync_dir(STATE_);
		say("haotian_peach_fw: previous boot unconfirmed, using stock firmware\n");
		return 0;
	}

	/* The marker must be durable before the firmware can be requested. */
	fd = open_rw(PENDING_, O_TRUNC_);
	if (fd < 0) {
		say("haotian_peach_fw: cannot create the pending marker\n");
		return 1;
	}
	if (write_all(fd, "1\n", 2) || sc(SYS_FSYNC, fd, 0, 0, 0) < 0) {
		sc(SYS_CLOSE, fd, 0, 0, 0);
		say("haotian_peach_fw: cannot write the pending marker\n");
		return 1;
	}
	sc(SYS_CLOSE, fd, 0, 0, 0);
	sync_dir(STATE_);

	fd = open_rw(PARAM_, O_TRUNC_);
	if (fd < 0) {
		say("haotian_peach_fw: cannot open firmware_class.path\n");
		sc(SYS_UNLINKAT, AT_FDCWD_, (long)PENDING_, 0, 0);
		return 1;
	}
	if (write_all(fd, dir, slen(dir))) {
		sc(SYS_CLOSE, fd, 0, 0, 0);
		say("haotian_peach_fw: cannot write firmware_class.path\n");
		sc(SYS_UNLINKAT, AT_FDCWD_, (long)PENDING_, 0, 0);
		return 1;
	}
	sc(SYS_CLOSE, fd, 0, 0, 0);

	say("haotian_peach_fw: firmware path ");
	say(dir);
	say("\n");
	return 0;
}

__asm__(
".text\n"
".global _start\n"
".type _start, %function\n"
"_start:\n"
"	mov	x0, sp\n"
"	bl	cmain\n"
"	mov	x8, #94\n"	/* exit_group */
"	svc	#0\n"
"1:	b	1b\n"
".size _start, .-_start\n"
);
