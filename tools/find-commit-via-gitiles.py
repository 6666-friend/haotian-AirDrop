#!/usr/bin/env python3
"""Page through kernel/common branch history via gitiles JSON and locate a
short SHA. Then print the full SHA so it can be fetched directly."""
import json
import sys
import urllib.request
import urllib.parse

TARGET = "b9cc6ec16bc8"
BRANCHES = ["android15-6.6-2026-01", "android15-6.6"]
BASE = "https://android.googlesource.com/kernel/common/+log/refs/heads/"


def get_json(url):
    req = urllib.request.Request(url, headers={"User-Agent": "curl/8"})
    with urllib.request.urlopen(req, timeout=40) as r:
        data = r.read().decode("utf-8", "replace")
    if data.startswith(")]}'"):
        data = data.split("\n", 1)[1]
    return json.loads(data)


for branch in BRANCHES:
    print(f"=== {branch} ===", flush=True)
    url = BASE + urllib.parse.quote(branch) + "?format=JSON&n=100"
    seen = 0
    pages = 0
    while url and pages < 60:
        try:
            j = get_json(url)
        except Exception as e:
            print("  fetch error:", e)
            break
        commits = j.get("log", [])
        for c in commits:
            sha = c["commit"]
            if sha.startswith(TARGET):
                print(f"  FOUND {sha}  ({c.get('author',{}).get('time','')})")
                print("  subject:", c.get("message", "").splitlines()[0][:90])
                sys.exit(0)
        seen += len(commits)
        pages += 1
        nxt = j.get("next")
        if not nxt:
            break
        url = BASE + urllib.parse.quote(branch) + "?format=JSON&n=100&s=" + urllib.parse.quote(nxt)
        if pages % 5 == 0:
            print(f"  ... {seen} commits scanned", flush=True)
    print(f"  scanned {seen} commits, not found")

print("NOT FOUND in either branch")
