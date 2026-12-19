import zipfile, re, collections

z = zipfile.ZipFile(r"mishare.apk")
dex = [n for n in z.namelist() if re.match(r"classes\d*\.dex$", n)]

blob = b"".join(z.read(n) for n in dex)
ss = set(s.decode("ascii", "ignore") for s in re.findall(rb"[\x20-\x7e]{5,}", blob))

def show(title, pred, limit=120):
    hits = sorted(s for s in ss if pred(s))
    print(f"\n=== {title} ({len(hits)}) ===")
    for h in hits[:limit]:
        print("  ", h)

show("system properties", lambda s: re.fullmatch(r"(ro|persist|sys|debug|vendor)\.[A-Za-z0-9._\-]+", s)
     and re.search(r"mishare|share|xos|airdrop|awdl|wonder", s, re.I))

show("sharop/xos/domestic class names",
     lambda s: re.fullmatch(r"L(com/(xiaomi/sharop|domestic)|miui/(mishare|share))[A-Za-z0-9/$_]*;", s))

show("service / permission names",
     lambda s: re.fullmatch(r"android\.permission\.[A-Z_]+", s) or re.fullmatch(r"MiShare[A-Za-z.]*", s)
     or re.fullmatch(r"com\.miui\.mishare[A-Za-z.]*", s))

show("wonder/xos sysfs or netlink paths",
     lambda s: s.startswith("/proc/sys/net/wonder") or s.startswith("/sys/") and re.search(r"wonder|xos", s, re.I)
     or s.startswith("/proc/") and re.search(r"wonder|xos", s, re.I))

show("feature/gate strings",
     lambda s: re.search(r"(?i)(not available|unsupported|not supported|support.*airdrop|airdrop.*support|has_airdrop|isSupport)", s)
     and len(s) < 90)

show("intent actions",
     lambda s: re.fullmatch(r"com\.miui\.mishare[A-Za-z.]*|[A-Z_]*AIRDROP[A-Z_]*", s) or s.startswith("ACTION_AIRDROP"))
