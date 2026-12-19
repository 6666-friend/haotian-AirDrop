# C3（NetworkAgent）验证记录 — **已通过**

> 2026-12-12 17:52　设备：haotian（小米 15 Pro）／adb 已连
> 结论：**在不写一行驱动代码的前提下，MiShare 的整条 AirDrop 应用层流程已在 `xos0` 上跑通。**

---

## 1. 最终链路（真机日志，逐行）

```
AirDropShareBridge: AirDropService connected
AirDropService: Config created: serviceId=947232970f61
AirDropService: Discover scheduler started session=1
AwdlManager: acquire(AirDropSend, sender=true), firstHolder=true, holders={AirDropSend=1}

AwdlServiceClient: Got service via getService(): com.domestic.xoscomm.IDomesticXOsComm/default
AwdlServiceClient: XOS service bound successfully
AwdlServiceClient: calling XOSService.startDomestXOsComm, chan=149, attempt=1

XosStub: START uid=10129 channel=149 token=true          ← 我们的 AIDL 桩
XosStub: sh rc=0 : ip link add xos0 type dummy ...        ← 100ms 内建好接口（C2）

AwdlManager: xos0 up: addresses=[ip#h4e23..., ip#hd44a...] mtu=1500
AwdlServiceClient: getXOSNetwork: found via CM scan 102     ← 找到 netagent 注册的网络
AirDropWonderStub: [C3] adopted external network 102        ← 我们的 hook 认领
AwdlManager: Routes installed for xos0 in 0ms
AwdlManager: XOS ready for AirDropSend, network=102, ch=149  ← C3 通过

AirDropService: Raw mDNS browser bound to xos0 network
AirDropService: AirDrop sending discovery started session=1 ← 应用层已进入发现状态
```

## 2. 三条约束全部满足

| 约束 | 状态 | 证据 |
|---|---|---|
| **C1** `wonder_enable` 门槛 | ✅ 用 LSPosed hook `c.e()` 绕过 | `[C1] com.miui.mishare.connectivity.c.e() -> true` |
| **C2** `start` 后 3 s 内 `xos0` up | ✅ 桩内同步建接口，~100 ms | `XosStub: START` → `AwdlManager: xos0 up` 间隔 < 200 ms |
| **C3** NetworkAgent 由高权限进程代注册 | ✅ root 注册 + hook 认领 | `REGISTERED network=102` → `[C3] adopted external network 102` |

## 3. 附带结论：同信道共存不需要 hook

AirDrop 发现启动后，Wi-Fi **仍然是连接的**：

```
Wifi is connected to "<wifi-ssid>"
```

原因：这台手机的 AP 在 **5745 MHz（信道 149）**，与 AWDL 的 149 同信道，
`WifiConflictManager` 判定"无冲突"→ 不会踢 Wi-Fi。
（MiAirDrop 需要 hook 是因为它的场景常是 5 GHz 其它信道。）

## 4. 现有的东西（全部可复现）

| 组件 | 位置 | 状态 |
|---|---|---|
| AIDL 桩服务 | `m1-stub/src/xos/StubBridge.java` + `out/xosstub.jar` | ✅ 收 start/stop，建/删 xos0 |
| NetworkAgent 守护 | `m1-stub/netagent/`（`MyAgent` + 反射注册） | ✅ 注册 network 102 |
| LSPosed 模块 | `m1-stub/lsposed/`（C1 + C3 双 hook） | ✅ 已装、已启用、重启后生效 |
| 设备脚本 | `/data/local/tmp/{xosstub,netagent}-ctl.sh`、`c3-full.sh` | ✅ |

## 5. 现在的状态与下一步

现在 MiShare 正在 `xos0`（dummy 接口）上做 mDNS 发现 —— 因为链路是空的，什么也发现不到，
但这已经证明：**应用层不再需要驱动就能跑通**。

剩下的是数据面：

| # | 任务 | 依赖 |
|---|---|---|
| 1 | 用 DDK/Bazel 编出 `qca_cld3_peach_v2.ko`（含 Wonder provider） | 内核 superproject + Kleaf |
| 2 | 用 passthru 固件（S26U / S24U EZIF）启动真实 AWDL | 固件（当前 zip 里 AP 段损坏） |
| 3 | 把 `xos0` 从 dummy 换成真正的 L2 TAP + owly 引擎 | 1 + 2 |

## 6. 风险与回退

- 当前所有改动都是**运行期**的：桩服务、netagent、dummy `xos0` 都是进程级，重启即清。
- 持久项只有两个：LSPosed 模块（可禁用/卸载）、`/data/local/tmp` 下的脚本。
- SELinux 规则是 live patch（重启失效），需要时用 `apply-sepolicy.sh` 重打。
- 无 Wi-Fi 中断、无重启风险（已验证）。
