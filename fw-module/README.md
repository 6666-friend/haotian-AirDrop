# haotian AirDrop module

Makes Xiaomi's stock "Share with Apple devices" (AirDrop) work on a Xiaomi 15 Pro
(`haotian`, kernel `6.6.118-android15-8-gb9cc6ec16bc8-abogki536571621-4k`).

Based on [MiAirDrop](https://github.com/wxxsfxyzm/MiAirDrop), ported to the
stock 6.6 kernel and haotian's firmware layout.

## What it contains

| Path | Contents |
| --- | --- |
| `kmod/qca_cld3_peach_v2.ko` | WLAN driver with Wonder passthrough, the 2026-12-13 AST override and rate adaptation (`wonder_ast_override=Y`, `wonder_rate_adaptation=Y` by default) |
| `kmod/wonder.ko` | Wonder consumer (GKI 6.6 port) |
| `bin/xos_bridge`, `bin/injectrc` | Xiaomi's `IDomesticXOsComm` Binder service (MiAirDrop release) |
| `firmware/peach/*` | Passthrough-capable WLAN firmware (`amss20.bin`) and regdb |
| `controller.sh` | Late-boot swap: unload stock WLAN, load the modules, keep the XOS service running under init |
| `preinit/fw_select` | Selects this firmware at preinit; falls back to stock firmware if a boot fails |

## Requirements

- Xiaomi 15 Pro (`haotian`), stock kernel `6.6.118-android15-8-gb9cc6ec16bc8-abogki536571621-4k`
- KernelSU with module preinit support (the v3.3.1 release has none)
- MiShare (`com.miui.mishare.connectivity`) 5.5.2 — signed platform app
- LSPosed (optional modules below)

## Optional LSPosed modules

| Module | Scope | Effect |
| --- | --- | --- |
| MiAirDrop Coex (`lsposed/` of MiAirDrop) | `com.miui.mishare.connectivity` | receiving follows the "discoverable by everyone" 10-minute switch instead of the receive page; 5 GHz Wi-Fi stays connected during AirDrop |
| AirDrop Chooser Fix (`m2-chooser/lsposed/out/chooserfix.apk`) | `com.android.intentresolver` (IntentResolver) | the gallery share panel's "Share with Apple devices" entry opens `AirDropShareDialogActivity` instead of the gallery hand-off that ends in `TransActivity` |

## Usage

1. Install the zip in KernelSU and reboot.
2. `NETWORK_FACTORY` is granted by the controller automatically.
3. Send: file manager → share → AirDrop → pick the Apple device.
   From the gallery, install the optional AirDrop Chooser Fix LSPosed module.
4. Receive: open "Share with Apple devices" on the phone (or use MiAirDrop Coex).

## Known limitations

- iOS/iPadOS 26 verified working both ways.
- iPadOS 12.5.8: receiving on the phone works; the original iPad ignores the
  phone's `/Ask` (too old an AirDrop implementation).

See the project documentation in `docs/HANDOVER-2026-12-13.md` for the full
porting log.
