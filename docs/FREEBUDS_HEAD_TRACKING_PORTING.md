# FreeBuds Pro 3 原生头追：ColorOS 与其他 Android ROM 移植教程

**面向模块开发者。** 这是移植和验收流程，不是跨品牌通刷说明。当前公开安装包只针对 **一加 13 PJZ110、Android 17 / SDK 37、ARM64、KernelSU**。0.5.5 是默认稳定版；0.5.7 RC1 已在相同目标验证重启、暂停／续播和固定／头部跟踪切换，长期稳定性和实测节电幅度仍待验证。其他机型、ColorOS 构建、HyperOS、OriginOS／Funtouch OS、One UI 和 Pixel ROM 均未做本项目真机验收。不要通过删除安装检查，把这个 ZIP 装到别的手机上。

- [技术研究过程](FREEBUDS_HEAD_TRACKING_RESEARCH.md)
- [0.5.7 RC1 预发布及安装说明](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.7-melody-rc1)：必须同时安装 KernelSU ZIP，并在 LSPosed 启用[配套 2.7.23 APK（未签名）](https://github.com/martian53058/freebuds_analysis/releases/download/v0.5.7-melody-rc1/HuaweiMelodyCompat-2.7.23-headtracking-unsigned.apk)。
- [默认稳定版 0.5.5 发布](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.5-melody-rc3)

## 1. 先分清要移植的三层

| 层 | 可复用 | 必须按目标重新验证 |
| --- | --- | --- |
| FreeBuds 姿态输入 | FreeBuds Pro 3 的 HVS 帧解析、四元数、序列和有界恢复逻辑 | 耳机型号、固件、HVS 启停及稳定性。每副耳机只允许一个控制连接的所有者 |
| Android 传感器与渲染 | 把真实姿态转成 Android HID、动态传感器、按状态启停的设计 | ROM 是否启用 UHID／动态传感器 HAL；当前实际输出路由怎样与传感器的唯一 ID 关联；系统 Spatializer 和设置是否实际接纳第三方设备 |
| 厂商增强 | 可选功能的隔离方式、诊断页和回滚流程 | 厂商耳机 App、隐藏 API、音频 HAL、采样率、应用白名单与 offload。不要跨品牌复制 |

[Android 的头追 HID 规范](https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol)从 Android 13 起提供标准；[空间音频实现指南](https://source.android.com/docs/core/audio/implement-spatial-audio)也要求厂商启用相应系统组件。**SDK 达标不是兼容证明。** 本项目当前从 Classic A2DP 路由取配对身份并生成 HID v1；在 LE Audio 路由上要重新验证身份和传输机制，不能把 v1 描述符直接当成 v2。参考 [AOSP LE Audio 头追](https://source.android.com/docs/core/audio/ht-leaudio)。

### 连接所有权

- **ColorOS 共存模式：**已适配的 `com.oplus.melody` 通过 LSPosed 兼容模块 `com.oai.huaweimelodycompat` 2.7.23 共用已有 RFCOMM 会话，KernelSU 只接收校验过的真姿态。接收方按已验证的宿主签名、进程身份与目标媒体路由认证中继；不能用替换包名、跳过验签或更改安全策略来移植。
- **没有兼容 Melody 的 ROM：**需要从源码实现明确选择的独立 HVS provider，且只在没有另一个 App 持有该设备的控制连接时，由该 provider 管理同一个已配对设备的读写生命周期。早期直连原型是参考，不是跨机型成品。中继不可用时不要自动另开 RFCOMM 来抢连接；也不保证保留厂商原有耳机 App 的控制功能。
- **耳机已有目标 ROM 能正常识别的原生 HID：**优先用原生通道做正对照；不要同时注册第二个跟踪器。

## 2. 先采集基线，再决定改哪一层

先在可正常启动、具备官方可用调试与回滚条件的测试机上执行。只在自有或已获授权的设备上操作。以下是只读命令；不用关闭 SELinux、不改系统设置、不强制选择默认输出。原始输出可能含蓝牙地址、应用列表和设备标识，不要直接贴到 GitHub。

```sh
adb shell getprop ro.product.model
adb shell getprop ro.build.version.release
adb shell getprop ro.build.version.sdk
adb shell getprop ro.build.fingerprint
adb shell getprop ro.product.cpu.abilist
adb shell ls -l /dev/uhid
adb shell dumpsys -t 4 sensorservice
adb shell dumpsys -t 4 audio
adb shell dumpsys -t 4 media.audio_policy
adb shell dumpsys -t 4 media.audio_flinger
```

比对如下证据，**失败在哪一步，就改哪一层**：

| 阶段 | 通过证据 | 若失败先查 |
| --- | --- | --- |
| A. 姿态入口 | 配对耳机的真实姿态随头部动作变化；能看到有效帧、连续性与停止状态 | 连接所有者、固件与协议、启停、转发；不用模拟姿态冒充真机 |
| B. 系统注册 | `sensorservice` 出现预期动态 `TYPE_HEAD_TRACKER`（37）和有效 handle | 内核 UHID、动态传感器 HAL、HID 描述符、模块进程权限是否由平台正常提供。只有 `/dev/uhid` 节点并不表示平台能消费 |
| C. 当前耳机关联 | Android 为当前 FreeBuds 媒体路由关联所注册的传感器，原生开关可选 | 当前输出 A2DP 或 LE、已绑定身份、唯一 ID、OEM 路由策略和用户选择；不要拿临时地址、其他耳机身份或通用假 UUID 代替 |
| D. 实际播放 | 用已知可空间化的音轨，确认它在 Spatializer 输出上是活跃音轨；再核对实际头追模式、接收新鲜事件，并低音量试听「固定／头部跟踪」A/B | 音轨格式、播放器属性、应用兼容、普通 MIXER／DIRECT／offload、音频 HAL。只有 `RELATIVE_WORLD` 或出现 type 37 不算通过 |
| E. 生命周期 | 暂停／恢复、退出管理器、蓝牙重连、切扬声器、通话、重启、关闭／固定和回中都按预期 | 区分路由暂不可读与确认已切换；观察原始入口、转换结果、UHID 写入和系统音轨，不要把它们合成一个「已连接」 |

先用同一播放器的已知 **48 kHz PCM 5.1** 样本验证主路径，再对照 48 kHz 双声道、44.1 kHz 双声道及高采样率。设置内的「已选择头追」与渲染线程当前的实际状态不是一回事；没有合格音轨时实际模式可以不活跃。 [Android 应用空间音频说明](https://developer.android.com/media/grow/spatial-audio)

## 3. 适配不同 ColorOS 版本：按构建来，不按大版本猜

选择一个邻近、可回滚的 ColorOS ROM。从已验收组合建立对照，记录 **机型、地区、build fingerprint、SDK、音频 HAL 来源、耳机 App 版本、耳机固件**。相同 ColorOS 大版本下，地区、OTA、音频芯片和 App 升级仍可能改变实现。

1. **先禁用可选音频覆盖。** 在新 ROM 的开发构型中，默认不要套用旧 ROM 的采样率、应用名单或 offload 设置。只验证能否接收真实姿态并按当前路由工作。
2. **逐项核对 ROM 接口。** 验证取得媒体路由和配对身份的接口、是否识别动态 type 37、用户选择与实际渲染模式。当前 ColorOS 把「头部跟踪」对应 WORLD，「固定」对应无动态跟踪的状态；不得机械套到别的系统。
3. **核对耳机 App 的版本与行为。** 单独验证升级后原有读写、姿态转发与进程作用域。若接口变了，应重新适配这一个 provider；不可通过放宽进程身份匹配掩盖错误。
4. **在核心通过后，才为这个构建新增可选增强。** 当前实现针对真正生效的 AIDL HAL 配置 `/odm/etc/audio/audio_module_config_primary.xml` 中的特定 Spatializer PCM profile，在 48 kHz 之外增加 88.2／96／176.4／192 kHz；应用名单针对 `/system_ext/etc/Multimedia_Daemon_List.xml` 的特定区段。其他构建必须先确认当前真正加载的文件、schema、系统在线名单优先级、模块冲突和可用覆盖方式。应用保存成功不等于本次开机已挂载，挂载也不等于当前音轨被空间化。混音兼容调的是压缩音频 offload，而不是蓝牙芯片的编解码卸载；没有证据不要全局修改。
5. **为新构建单列支持记录。** 只有 A–E 通过后才把该机型与构建加入安装范围；遇到未知变体只提供诊断，不覆盖厂商文件。KernelSU 的模块运行与音频文件挂载应分别验证，参见 [模块指南](https://kernelsu.org/guide/module.html)和 [Metamodule 指南](https://kernelsu.org/guide/metamodule.html)。

## 4. 其他厂商先看什么

| 平台 | 官方资料说明了什么 | FreeBuds 移植第一步 |
| --- | --- | --- |
| Pixel / AOSP 系 | [Pixel 官方头追说明](https://support.google.com/googlepixelbuds/answer/12921041)针对受支持 Pixel 与 Pixel Buds Pro／Pro 2 等组合，并非第三方耳机白名单说明 | 适合作为逐层验证 AOSP 路径的优先对照。先用官方支持组合建立音轨和设置基线，再单独验证 FreeBuds provider、Type 37、蓝牙路由绑定与实际输出 |
| 小米 / Redmi / POCO（HyperOS） | [小米 Buds 5 官方说明](https://www.mi.com/global/product/xiaomi-buds-5/)列出可用机型；[Buds 4 Pro](https://www.mi.com/xiaomibuds4pro)也有耳机侧独立空间音频 | 先确认效果到底在耳机内还是由手机 Spatializer 渲染。小米耳机 App 有头追开关不能证明 FreeBuds 可用；按机型、地区、系统构建验证，不复用 ColorOS 的 Melody 和 XML |
| vivo / iQOO（OriginOS；Funtouch OS 单列） | [vivo TWS 3 Pro](https://m.vivo.com.cn/vivo/vivotws3pro/)说明头追；[TWS 5 Pro](https://m.vivo.com.cn/vivo/vivotws5pro/)列有手机平台与深度适配条件 | 先查是否有系统动态传感器、能否绑定第三方耳机以及是否允许当前音轨进入系统空间化。不把中国 OriginOS 的结果外推给海外 Funtouch，也不把 vivo 耳机 App 的功能当成系统支持 |
| 三星 Galaxy（One UI） | [三星 360 Audio 指南](https://www.samsung.com/us/support/answer/ANS10013292/)描述受支持 Galaxy Buds 与 Galaxy Wearable；[不同 Buds 机型的条件](https://www.samsung.com/au/support/mobile-devices/activate-360-audio-on-galaxy-buds/)随组合变化 | 分开测试 Galaxy Wearable 的 360 Audio、系统 Dolby Atmos 与通用 Android Spatializer；找到同一条 FreeBuds 音轨和真实传感器绑定才算通过，不能用 360 Audio 的开关代替验证 |

**推荐顺序：**先做一台相邻 ColorOS 构建，验证兼容层能否复用；再选一台 Pixel 做 AOSP 基线；最后针对各 OEM 逐一写适配，不先承诺做一个通刷包。遇到厂商只支持自家耳机路径、当前机型无官方可用的解锁方式、或系统未启用动态头追，不绕过这些限制，保留「不支持／未验证」结论。

## 源码改动入口与构建

以下以历史 [v0.5.6 RC1 源码标签](https://github.com/martian53058/freebuds_analysis/tree/v0.5.6-melody-rc1) 举例；实际移植请从所选发布标签开独立开发分支，不要改已发布 ZIP。按下面顺序修改，提交中附上目标构建的脱敏验收记录：

1. **输入适配**：[姿态中继客户端](https://github.com/martian53058/freebuds_analysis/blob/v0.5.6-melody-rc1/kernelsu/websrc/PoseRelayClient.java)负责现有 Melody 连接；其他 ROM 的 provider 与它并列，不修改姿态转换器去补偿连接故障。单独测帧序、时间戳、切换连接和停止。
2. **路由与模式**：[RouteDiagnostic](https://github.com/martian53058/freebuds_analysis/blob/v0.5.6-melody-rc1/kernelsu/websrc/RouteDiagnostic.java)定位媒体路由身份，[WebBackend](https://github.com/martian53058/freebuds_analysis/blob/v0.5.6-melody-rc1/kernelsu/websrc/WebBackend.java)分离用户选择、路由未知、正在渲染和显式停止。新增针对该 ROM 的读取方式和测试；不确定时暂停上报，不一次失败就重建虚拟设备。
3. **传感器与标定**：[原生 UHID 桥](https://github.com/martian53058/freebuds_analysis/blob/v0.5.6-melody-rc1/kernelsu/native/bridge.c)与 [姿态转换器](https://github.com/martian53058/freebuds_analysis/blob/v0.5.6-melody-rc1/android/app/src/main/java/org/freebuds/research/NativePoseReport.java)分开调试。持手机不动，做正负 yaw、pitch、roll 和回中，分别检查方向、参考和漂移。RC1 可消费实测约 30 Hz 的真数据，不宣称满足 AOSP 设备支持至少 50 Hz 的要求，也不通过补造帧来达标。
4. **最后收紧安装范围**：[安装脚本](https://github.com/martian53058/freebuds_analysis/blob/v0.5.6-melody-rc1/kernelsu/module/customize.sh)现在只允许已知组合；在新 ROM 通过 A–E 后加入针对该构建的可识别配置。采样率、白名单和 offload 保留为可独立关闭的 ROM 专用功能。
5. **复建安装包**：候选标签提供 Windows [构建脚本](https://github.com/martian53058/freebuds_analysis/blob/v0.5.6-melody-rc1/kernelsu/build-release.ps1)，其中有 JDK 17、Android SDK 35、D8 和 NDK r27d 的路径约定。用 `powershell` 或 `pwsh` 执行（按本机工具链目录传 `-Toolchain`，输出目录须是新路径）。脚本运行 JVM 与 WebUI 回归、独立编译两遍、比对 DEX 和 ZIP；`round-1/module.zip` 是待验收安装包。离线构建成功后才去测试机安装，不把构建通过记成 ROM 通过。

## 5. 验收记录与回滚

每个组合单独记录：`机型 / 地区 / ROM 构建 / SDK / 耳机及固件 / A2DP 或 LE / provider / A–E 分别如何通过 / 回滚结果`。建议用至少一段连续播放检查间歇断流，再分别验证暂停恢复和通话切换；不要只用能瞬时点亮开关的截图。失效时记录时间、有效姿态入口、实际写入和系统音轨分别是否停了；公开报告仅保留脱敏计数与证据结论。

安装测试版本前保留可回退的已工作 ZIP，确认 KernelSU 的 [救援方式](https://kernelsu.org/guide/rescue-from-bootloop.html)。如果还能正常启动，先在 KernelSU 禁用新模块再重启，核对原来的音频与耳机控制；禁用或恢复模块的兼容设置时，也要在下一次启动后核对是否确实撤回了覆盖。不要直接覆盖系统原文件，也不要把移除模块当作 OTA、解除 root 或恢复原厂的替代步骤。
