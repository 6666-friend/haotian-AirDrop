#!/usr/bin/env python3
"""Adapt the copied MiAirDrop module files to haotian (paths, service name,
kernel, permissions)."""
from pathlib import Path

M = Path("/mnt/g/airdrop/fw-module")

# --- config.sh: add the two constants the controller uses
c = M / "config.sh"
t = c.read_text()
if "PACKAGE=" not in t:
    t += ("\n# MiShare + the XOS binder instance the controller waits for.\n"
          "PACKAGE=com.miui.mishare.connectivity\n"
          "INSTANCE=com.domestic.xoscomm.IDomesticXOsComm/default\n")
    c.write_text(t)
print("config.sh ok")

# --- controller.sh: our init service name
f = M / "controller.sh"
t = f.read_text()
t = t.replace("start miairdrop_xos", "start haotian_xos")
t = t.replace('status \'Ready: Xiaomi stock "Share with Apple devices" in use.\'',
              'status \'Ready: Xiaomi stock "Share with Apple devices" in use.\'')
f.write_text(t)
print("controller.sh ok")

# --- post-fs-data.sh: keep our INI generation, add the firmware chcon
f = M / "post-fs-data.sh"
t = f.read_text()
if "chcon -R u:object_r:firmware_file:s0" not in t:
    t = t.replace('MODDIR=${0%/*}\n. "$MODDIR/config.sh"\n',
                  'MODDIR=${0%/*}\n. "$MODDIR/config.sh"\n'
                  '# The kernel requests firmware in early-boot, after this script.\n'
                  'chcon -R u:object_r:firmware_file:s0 "$FIRMWARE_DIR" 2>/dev/null\n')
    f.write_text(t)
print("post-fs-data.sh ok")

# --- customize.sh: perms for the new binaries + kmods
f = M / "customize.sh"
t = f.read_text()
if "bin/xos_bridge" not in t:
    t = t.replace('set_perm "$MODPATH/preinit/bin/fw_select" 0 0 0755\n',
                  'set_perm "$MODPATH/preinit/bin/fw_select" 0 0 0755\n'
                  'set_perm "$MODPATH/bin/xos_bridge" 0 0 0755\n'
                  'set_perm "$MODPATH/bin/injectrc" 0 0 0755\n'
                  'set_perm "$MODPATH/controller.sh" 0 0 0755\n'
                  'set_perm "$MODPATH/service.sh" 0 0 0755\n'
                  'set_perm "$MODPATH/post-fs-data.sh" 0 0 0755\n')
    f.write_text(t)
print("customize.sh ok")

# --- module.prop bump
f = M / "module.prop"
t = f.read_text()
t = t.replace("version=0.3.0", "version=0.4.0").replace("versionCode=3", "versionCode=4")
t = t.replace("description=Loads a passthrough-capable WLAN firmware",
              "description=Firmware + Wonder + XOS service for AirDrop. Loads a passthrough-capable WLAN firmware")
f.write_text(t)
print("module.prop ok")
