# FreeBuds Pro 3：从固件逆向到 Android 原生头部跟踪

更新：2026-12-11。成果：[默认稳定版 v0.5.5 Melody RC3](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.5-melody-rc3) · [预发布 v0.5.7 Melody RC1（含配套 APK）](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.7-melody-rc1)。

**结果**：不刷写耳机固件，不另做空间音频渲染器。FreeBuds Pro 3 输出真实头部姿态，手机把它转换成 Android 的动态 Head Tracker 传感器，由系统 Spatializer 渲染。在一加 13 PJZ110、Android 17（SDK 37）、ARM64 上完成真机验证，用户确认模块可用。最终版本由 ColorOS「无线耳机」App 的既有连接承载耳机控制和姿态，避免两个模块争抢蓝牙会话。

本文区分三种证据：**固件静态**说明字节、调用和结构；**真机实测**说明特定设备、版本和路由上的观测；**推断／未验证**不作为实现或兼容性承诺。仓库中早期报告的「仍未实测」描述的是当时的进度；以下以各阶段对应证据为准。

## 1. 固件拆包：找到值得追踪的代码

研究输入是 BTFT0018、HarmonyOS 5.0.0.232（F003H003C00）。从升级容器拆出 01、03、04、05、06、07、09、0A 八个组件。03 用于观察 Bluetooth/SDP 线索；04 是带 HIF 容器的独立 Xtensa/HiFi 音频 DSP；05 是含传感器、旋转预测和 HVS 控制代码的 ARM Thumb 原始镜像。07 的 LittleFS 还原出 17 个 SBC 提示音；这是对拆包和文件系统解析的交叉验证，不是头追证据。

组件 05 不是 ELF。在合成 ELF 中反汇编时，必须分别记录 **payload 偏移、源镜像地址、启动复制后的执行地址和 Thumb 带位函数指针**。例如启动代码将源区 `0x10094650` 复制到 `0x00080188`（长度 `0x52AB8`）；解析复制区回调时应按该映射反算，而不是直接加镜像基址。这纠正了早期若干函数归属和地址错误。参见[固件组件清单](firmware/manifest.md)和[组件 05 分析](reverse-engineering/head-tracking-component-05.md)。

## 2. 姿态如何形成：从字符串线索到可追溯的调用链

- **固件静态，12 月 4–9 日**：任务名和 `LiteAIRotationPredict` 字符串只用于定位。通过任务创建调用与回调表，确认传感器任务索引 15、旋转任务 37，以及独立的 MTS 上报和服务任务 44、47。旋转任务通过描述符回调进入传感器数据处理和滤波路径。组件 05 偏移 `0x53B4C` 的数学例程在四个通道上对四样本做最小二乘外推，再归一化，与四元数姿态预测一致；名称不能证明它用了神经网络。
- **固件静态，12 月 9 日**：补全 event 4 回到预测输出门控的分支后，链路由任务 37 经内部队列到任务 38（`ux_task_hvs`），条件满足时组装 HVS `0x2B/0x59` 消息；两个字段分别为 4 字节和 16 字节。内部 `0x58` 控制分支通过事件 8 修改任务状态。此时仍不能把内存结构、内部消息或状态回复直接当作已验证的蓝牙数据。
- **排除误判**：`AT^HT`、`AT^TSENSOR` 和 `set_ht_dl` 是有意义的固件线索，但不是最终手机实现的控制入口。DSP 字符串、HCI 编号及内部邮箱通知也不能单独证明数据跨核后的去向。离线模型验证的是预测数学与部分帧解析，不是完整固件仿真，更不能充当真机姿态。

依据：[任务、回调与复制地址](../research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md) · [任务 38 序列化](../research/2026-12-09-hvs-pose-output-serialization.md) · [event 4 和离线模型](../research/2026-12-09-event4-gate-and-pc-hvs-model.md) · [控制与 mailbox 边界](../research/2026-12-09-hvs-control-and-mailbox.md)。

## 3. 从内部消息到真机 Bluetooth 姿态

先在组件 03 找到 SPP 的 SDP 记录（SerialPort UUID `0x1101`，记录声明 RFCOMM channel 1）；再用已经有真机参考的 ANC 读取作为锚点。组件 05 显示 ANC 回复与 HVS 控制回复共用序列化及通用回复链；姿态是不同的主动上报分支。由此得到可以通过真实配对会话检验的候选，而不是从 AT 字符串猜指令。

手机端原型把这两层做了区分：**固件内部 commu 封装**与**RFCOMM 短帧**不是同一个协议层。原型先做电量／ANC 回读，再确认头追启动后的连续姿态。实际数据经流式解析：验证长度、CRC 与字段，并用序列和四元数检查过滤异常；不能假设一次 RFCOMM read 恰好是一帧。测试验证了真机有约 28–30 帧/秒的姿态输出，最终版本使用会随真实头部动作变化的姿态，而非离线模型输出。

依据：[SPP/ANC 绑定报告（当时仍属静态推断）](../research/2026-12-10-pro3-spp-binding.md) · [发布版协议解析器](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/android/app/src/main/java/org/freebuds/research/Protocol.java) · [早期原生接入真机记录](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/kernelsu/README.md#real-device-evidence-already-recorded)。该历史 README 的 30 秒直连试验不适用于最终同连接版本；安装以 Release 为准。

## 4. 手机端：用 HID 进入 Android 的原生空间音频

```text
耳机：传感器 → 耳机侧姿态处理 → HVS 四元数
   → ColorOS「无线耳机」App 的既有 RFCOMM 会话
   → LSPosed 兼容模块的本机姿态转发
   → KernelSU 后端：校验、建立参考、转换并编码
   → /dev/uhid：本地 Android Head Tracker HID
   → Dynamic Sensor / SensorService（TYPE_HEAD_TRACKER = 37）
   → Spatializer（按当前媒体路由处理）→ FreeBuds 音频输出
```

- **姿态转换**：归一化四元数，按参考姿态求相对旋转，再按设备坐标约定变换方向和轴，编码旋转向量、角速度及连续性字段。初始可用连续、相对静止的真实样本建参考。角速度只依据相邻有效序列与可用的手机单调接收间隔估计；同一次 read 的多帧不能当成独立的时间观测，重复／乱序帧也不能改写速度基线。传输间断后清理速度历史、保留模块的中性参考；不补假帧，不声称使用耳机源时钟。轴向与回中是两个问题：回中不能纠正左右反号或轴混淆。
- **路由匹配**：通过本地 UHID 创建设备，按选定 A2DP 设备的 Bluetooth identity 与系统路由进行关联。枚举到 type 37 只是第一关；还要看到目标路由的 `hasHeadTracker`、用户意图、系统实际模式，以及真实姿态持续送达。已出现过「传感器存在但开关灰色」的情况，原因要从路由 identity、关联时序和系统选择条件排查，不能只看帧率。
- **50 Hz 的含义**：AOSP HID 协议要求设备支持至少 50 Hz（20 ms 报告间隔）；它不是本模块创建传感器的实测帧率门槛。约 30 Hz 的真机流在本次目标机上可以使用，不等于符合 50 Hz 规范。模块不会为了达标重复或插造姿态。

依据：[姿态转换源码](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/android/app/src/main/java/org/freebuds/research/NativePoseReport.java) · [UHID 桥](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/kernelsu/native/bridge.c) · [AOSP Head Tracker HID 规范](https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol)。

## 5. 集成迭代：从短时试验到发布版

| 阶段 | 现象／问题 | 最终取舍 |
| --- | --- | --- |
| v0.3 系列，原生接入 | 有真实 HVS 数据并不代表系统已采用；短时直连试验验证了动态 type 37、路由关联和 Spatializer 实际模式 | 以系统证据验收，不用模拟摇头、不硬改系统设置来点亮按钮 |
| v0.4–v0.5，早期运行生命周期 | 依赖 WebUI 进程或定长会话，退出管理器、重启或会话到期后可能中断 | 将工作进程移到 KernelSU 启动服务；自动连接针对已确认设备，等待解锁和匹配媒体路由。关闭／固定时停止姿态接收和处理，保留轻量的状态检查与可发现的追踪器；用户选回「头部跟踪」才恢复。当时不以正在播放作为姿态流启动的前置条件；0.5.7 的流控变化见下行 |
| v0.5 系列，音频兼容 | 特定格式或播放器可能选择普通 mixer 或 DIRECT，无法进入 Spatializer | WebUI 增加应用白名单和搜索、扩展采样率、可选混音兼容。扩展只改匹配 ROM 的 Spatializer PCM 路径，保留 48 kHz，并增加 88.2／96／176.4／192 kHz；不等同于强制系统换路由，也不代表蓝牙空口采样率 |
| v0.5.5 Melody，连接所有权 | 旧 LSPosed 兼容模块与早期 KernelSU 直连同时使用时争抢耳机会话 | 无线耳机 App 保留原有控制，升级版兼容模块在同一会话转发姿态。KernelSU 仅消费经过本机身份校验、绑定目标路由的有类型姿态消息，不另开监听姿态的蓝牙通道，也不接收调用方提供的任意蓝牙命令 |
| v0.5.5 RC3，断流与回中 | 收到 START ACK 后可能一直没有姿态；活跃流也可能停顿。播放切换造成的系统传感器重挂与上游断流不能混为一谈 | 分开检测首帧超时（约 1.6 秒）和流中断（约 1.15 秒），退避重试、保持同一虚拟 HID，不用假帧掩盖。120 ms 是首次重试等待，不是实际恢复时间。WebUI 手动回中须确定路由仍在实际跟踪，且 SensorService 最近一帧在 120 ms 内；调用系统回中，而非重建传感器 |
| v0.5.7 Melody RC1，按音轨启停 | 暂停播放或没有空间化音轨时，无需持续处理姿态 | 同一目标路由上保留追踪器；只有用户选「头部跟踪」且系统确认目标路由有活跃空间化音轨，才启用姿态流。实际跟踪模式不是启动姿态流的前置条件。一加 13 已验收暂停／续播和固定／头部跟踪切换；活跃但未空间化音轨的专项对照、长期稳定性和实测节电幅度仍待验证 |

依据：[RC3 后台状态机](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/kernelsu/websrc/WebBackend.java) · [姿态转发契约](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/kernelsu/websrc/PoseRelayProtocol.java) · [回中时的姿态新鲜度检查](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/kernelsu/websrc/FreshPoseCheck.java) · [采样率兼容生成器](https://github.com/martian53058/freebuds_analysis/blob/v0.5.5-melody-rc3/kernelsu/module/bin/prepare-rates)。

## 6. 验收、反例和明确的边界

- **数据与渲染分别验收**：早期 v0.3 一次真机测试从 821 帧真实姿态中向系统转发 808 帧（27.9 Hz），系统为 `RELATIVE_WORLD`。RC3 重启后的一段真实播放观察中，约 80 秒内有 2,301 次成功 UHID 写入（约 29 Hz），并看到 Spatializer 实际模式为 `RELATIVE_WORLD`。观察过耳机控制回读与姿态并行；最终用户确认可用。这些是限定场景的观测，不代表整天无断流，也不是运动到听感的延迟测量。
- **可用但不是所有音轨**：真机曾发现播放器把一首 96 kHz PCM 音轨送到 DIRECT 输出；同曲切到「标准」音质后回到空间音频路径。应用进入白名单或输出显示 192 kHz 都不能独立证明头追正在工作；源文件、Android 混音／空间化输出和蓝牙编码协商是三个不同位置。
- **恢复和参考方向的边界**：RC3 实测有一次约 1.16 秒检测到的断流，随后经过多次重试才恢复，不能据此断定是耳机停发还是上游会话中断。AOSP 有独立的姿态过期与静止后自动回中逻辑（参考实现分别约 120 ms、6 s）；这不保证 ColorOS 阈值完全相同，也不保证物理轴已完整标定。模块不覆盖平台重置判据；三轴精度、长期漂移、端到端延时与正式功耗曲线未量化。参见 [AOSP SpatializerPoseController](https://android.googlesource.com/platform/frameworks/av/+/refs/heads/main/services/audiopolicy/service/SpatializerPoseController.cpp)。
- **发布范围**：Melody 版必须同时安装 KernelSU ZIP 和已在 LSPosed 启用的 [HuaweiMelodyCompat 2.7.23（未签名 APK）](https://github.com/martian53058/freebuds_analysis/releases/download/v0.5.7-melody-rc1/HuaweiMelodyCompat-2.7.23-headtracking-unsigned.apk)，包名 `com.oai.huaweimelodycompat`，versionCode 61，作用域包含系统「无线耳机」`com.oplus.melody`。APK 单独下载，不内嵌在 ZIP；只刷 ZIP 不会有实时头追。APK 须先签名，覆盖安装须使用旧版签名；已启用兼容版本无需重装。详见 [Release 安装说明](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.7-melody-rc1)。其他机型、ROM、耳机 SKU 和固件版本未列入验收。

**复盘**：决定成败的是把四件事逐一验证：固件确实产生姿态，Bluetooth 确实送出姿态，Android 确实把传感器绑定到当前耳机，实际音轨确实经过 Spatializer。最终让控制与姿态共用一个会话，才同时解决了头部跟踪和原耳机 App 控制的冲突。
