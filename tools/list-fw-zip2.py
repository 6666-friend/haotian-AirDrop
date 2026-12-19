import os
import zipfile

zpath = "/mnt/g/airdrop/artifacts/fw-module/haotian_peach_fw-0.2.0.zip"
print("zip:", zpath, os.path.getsize(zpath), "bytes")
with zipfile.ZipFile(zpath) as z:
    for i in z.infolist():
        print("  %-34s %9d" % (i.filename, i.file_size))
