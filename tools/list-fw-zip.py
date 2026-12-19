import os
import zipfile

Z = "/mnt/g/airdrop/artifacts/fw-module/haotian_peach_fw-0.1.0.zip"
print("zip:", Z, os.path.getsize(Z), "bytes")
with zipfile.ZipFile(Z) as z:
    for info in z.infolist():
        print("  %-28s %7d bytes" % (info.filename, info.file_size))
