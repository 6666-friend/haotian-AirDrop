import zipfile, re, collections, sys

APK = r"mishare.apk"
z = zipfile.ZipFile(APK)
dex = [n for n in z.namelist() if re.match(r"classes\d*\.dex$", n)]
print("dex entries:", dex)

def strings(b, minlen=4):
    return re.findall(rb"[\x20-\x7e]{%d,}" % minlen, b)

pat = re.compile(r"(?i)xos|airdrop|awdl|mosey|domestic|wire506|passthru|wonder")
props = re.compile(rb"[a-z][a-z0-9._\-]{8,70}")
propkeys = collections.Counter()
hits = collections.Counter()

for name in dex:
    data = z.read(name)
    ss = strings(data)
    local = 0
    for s in ss:
        t = s.decode("ascii", "ignore")
        if pat.search(t):
            hits[t] += 1
            local += 1
    print(f"{name}: {len(ss)} strings, {local} matches")
    for s in ss:
        t = s.decode("ascii", "ignore")
        if ("." in t and len(t) < 70 and re.fullmatch(r"[a-z][a-z0-9._\-]+", t)
                and ("xos" in t or "mishare" in t or "airdrop" in t or "awdl" in t)):
            propkeys[t] += 1

print("\n=== property-like keys ===")
for k, c in sorted(propkeys.items()):
    print(f"{c:4d}  {k}")

print("\n=== string hits (dedup) ===")
for t, c in sorted(hits.items(), key=lambda kv: (-kv[1], kv[0]))[:400]:
    print(f"{c:4d}  {t}")
