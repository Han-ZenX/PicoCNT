# PicoCNT Rev1.0 拆机位号与查线记录

## CL1  时基、授时与参考端口

2026-12-19 · 1.0-CL1 · [KiCad 总图](../schematic/v1.0/PicoCNT_Rev1.0/PicoCNT_Rev1.0.kicad_sch) · [时钟相关三页](../../docs/hardware/PicoCNT_Clock_CL1.pdf)

以第 7–9 页及第 4–6、12 页的配套连接为准。后面的 CT1 和 FE3 条目为历史记录。X2 选用户指定的 KDS DSA321SDN，照片中的 10.00 AN 对应 10 MHz VC-TCXO。四个六脚位、Q1、X3、GPIO、阻容和供电分配均为 PicoCNT 工程选型，未经原板通断核对。原丝印保存在 PCB marking 属性中。

### 参考与调谐

| 节点 | 硬件路径 | 首次验证 |
|---|---|---|
| X2 | U19 → L1 → 4 脚，2 脚接地，1 脚 Vcont，3 脚经 C501 到 U501 | 仅用 3.0 V、正斜率可调版。低电容探头检查输出。KDS 负载条件为 10 kΩ 并联 10 pF。10 MHz 需确认实际订货规格。 |
| 调谐 | U6 A 经 R92，B 经 R90，加权低通后由 U601 跟随，U22 分配 | VDD 参考下两路理想加权为 (1000 VA + VB) / 1001。A=1914、B=2048 仅作起点，实测 TP501 接近 1.4 V 再微调。软件限制实际 Vcont 在 0.4–2.4 V。 |
| 内参 | PA3 低，U27 选 B1，U22 接 X2，Q1 截止 | TP502 测衰减前 10 MHz。确认 XA 约 1 Vpp、XB 悬空以及冷启动锁定。 |
| 外参 | PA3 高，U27 选 B2，U22 切向 P1.8，Q1 关断 U19，U29 禁止 REF 输出 | 先在 REF_REQ 低时用 EXT_MON 验证 9.9–10.1 MHz，初测端口实际 1–2 Vpp、无直流。注意高阻端幅度可能约为 50 Ω 标定值两倍。禁止外部驱动与本机输出同时开启。 |
| 授时 | U16.4 经 R601 到 PA1 / TMR5_CH2 及两片 CPLD 的 10 脚。U16.2 → PA10、U16.3 ← PA9 | 确认 PPS 时序、串口有效状态和温漂后再闭环。断电不保持，失锁保持和重新捕获由固件实现。 |
| 低速时钟 | X3 拟用 FC-135 32.768 kHz，CL 9 pF，接 PC14、PC15 | C801、C802 各 12 pF，按等效杂散 3 pF 估算。按布局实测起振及走时。 |

### 合成与分配

- PB6、PB7 使用 I²C1 控制 MCP4728。PB10、PB11 使用 I²C2 控制 SJWCH5351A，避免默认 7 位地址 0x60 冲突。C、D 保持前端门限用途。
- 上电先用 HICK。先关 REF_REQ 和 OUT_EN，再设 DAC、等待 X2 起振、配置并核验合成器，最后启用外部时钟旁路。CLK0 目标为 10 MHz × 72 ÷ 174 = 120/29 MHz。U302 分给 A_REF、B_REF、CNT_HEXT。TP503 测 CLK0，U13 再 ×58 得到标称 240 MHz。切源前停采、回退 HICK，失锁后不得继续使用旧时间尺度。
- **关键验证项**　尚无 SJWCH5351A-GT 在 XA 接受 10 MHz 注入及该 PLL 参数的规格保证。须验证输入幅度、时钟倍频与分频范围、上电及重锁、相噪。不要把其他 5351C 的 CLKIN 指标用于本器件。
- CLK1 送 OUT_SRC，PB4 在 SWD 模式下控制 TMP9 选择 CLK1 或 PA2 定时脉冲，PC13 使能 OUT1。PB4 上电是调试功能，必须先完成引脚配置再使能。CLK2 默认 10 MHz，送 U8、U21.6、U24.6 与 REF 驱动。PB5 申请 REF 输出。CLK2 改频前须退出 GHz 档。
- U21、U24 的 1 脚为本路 EDGE，2 脚为 OUT_SRC，6 脚为 RF_REF，8 脚为本路计时参考，13 脚测 EXT_MON。已校正 U24.6 标签偏移。P1 与 J401 共用 JTAG，P1.7 的 R39 默认不装。两处调试器不可同时驱动。
- 单节电池低压可能造成 3.3 V 域掉压。实测 U301 的总负载及压降、MCU 输入电平、上电时序、U14 高阻时的端口钳位、负载波形与供电噪声。这里未验证原机的频率上限、功率或精度。

### 文件校核

KiCad 10.0.4 导出整机网表。原 290 个器件的实例和引脚 UUID 均保留，原 113 个多引脚网络的端点均保留。TMP7 的 C、S 对应标准 SMA 的 1、2。U13.VBAT 与 C19 的既有节点并入 CNT_3V3。检查了 52 组不同网络，以及 129 个器件、463 个引脚和 23 种封装的焊盘编号集合。整机 ERC 从 484 错误、5 警告变为 212 错误、4 警告。第 2–5、7–9 页为零。未完成的条目涉及显示和触摸接口、存储与 USB、调试接口、其他电源器件。未生成 PCB 布线，未实现固件和 CPLD 逻辑。

[时标与计时](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.Understanding) · [参考和 GPSDO](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.GPSDO) · [REF 与 OUT](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.Output) · [KDS 规格](https://www.kds.info/en/products/dsa321sdn-2/) · [KDS 封装图第 2 页](https://ftp.kds.info/products/DSA_DSBxxxSDN_SDNB_en.pdf#page=2) · [开关](https://www.ti.com/lit/ds/symlink/sn74lvc1g3157.pdf) · [缓冲](https://www.ti.com/lit/ds/symlink/opa320.pdf) · [AT32F403A](https://www.arterychip.com/download/DS/DS_AT32F403A_V2.04_CH.pdf)

X2 使用新建 KDS 焊盘，单焊盘 0.78 × 0.90 mm，中心距 3.02 × 1.40 mm，顶视 1 脚在左下。另复用 KiCad 10 标准库 SOT-23、PinHeader_1x08_P2.54mm_Vertical 与 Crystal_SMD_3215-2Pin_3.2x1.5mm，遵循 [KiCad 库许可](https://www.kicad.org/libraries/license/)。

## 历史记录

2026-12-18 · 1.0-CT1 · [KiCad 总图](../schematic/v1.0/PicoCNT_Rev1.0/PicoCNT_Rev1.0.kicad_sch) · [两页计数图](../../docs/hardware/PicoCNT_Counter_AB_CT1.pdf) · [两页前端图](../../docs/hardware/PicoCNT_AB_FE3.pdf) · [FE3 十二页旧版](../../docs/hardware/PicoCNT_Rev1.0_FE3.pdf) · [FE2 旧版](../../docs/hardware/PicoCNT_Rev1.0_FE2.pdf) · [FE1 旧版](../../docs/hardware/PicoCNT_Rev1.0_FE1.pdf) · [RE1 拆机底稿](../../docs/hardware/PicoCNT_Rev1.0_RE1.pdf)

本版按 tinyGTC ZC412 拆机板重建。U13 是主控，U1 是 USB-C 插座。原 D1 的电源、接口编号和 GPIO 分配不适用于本版。每次硬件改版须同步更新。

**查线规则**　符号属性 Evidence 记录拆机视频时间段，PCB marking 记录丝印或顶标，Identification 记录判读依据。“匹配”只说明器件识别结果。第 2、3 页为 FE3 前端，第 4、5 页为 CT1 计数器，第 6、8 页补接 CT1 接口。其他区域可见铜箔以外的未知连接继续留空。问号表示待测值。阻容的 1、2 为本图端点索引。

## CT1 双通道计数器

依据 [Triggering](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.Triggering) 和 [How the tinyGTC measures](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.Understanding) 确定功能。管脚、阻容、时钟分配与供电为 PicoCNT 拟接方案。保留原有 26 个器件实例、引脚 UUID 和拆机证据。新增位号使用 3xx、4xx。下文 FE3 的留空说明和验证数字只适用于旧版。

| 功能 | A 路 U21 / TMP5 | B 路 U24 / TMP6 |
|---|---|---|
| 全局时钟输入 6、7、8 | A_EDGE、A_RF_DIV、A_REF | B_EDGE、空置、B_REF |
| CPLD 29、28 至 TDC 3、4 | START 经 R6，STOP 经 R49 | START 经 R7，STOP 经 R50 |
| TRIGG / VCAP | TMP5.2 接 U21.23、TP301，13 脚经 C65 到地 | TMP6.2 接 U24.23、TP401，13 脚经 C10 到地 |
| TDC CS_N、SCK、MISO、MOSI | SPI1，U13.20、21、22、23 | SPI3 重映射，U13.40、51、52、53 |
| EN、INT_N、ARM、CFG_N | U13.10、24、26、39 | U13.11、25、27、54 |
| COUNT / CAP | U21.30 → PA8，U21.24 → PB8 | U24.30 → PA0，U24.24 → PB9 |

- 比较器反相，普通直通可选沿，÷8 取 EDGE 下降沿。A 的 GHz 档取 U8 已分频输出。31 脚向对端 32 脚转发本路事件，禁止回环。1、2 脚接内部 RF_REF 和 OUT_SRC。外部 REF 切换、OUT1 驱动尚未完成。
- CPLD 通过 3、5、9 脚接 CFG_N、SCK、MOSI，与本路 TDC 片选互斥。PC8–12 和 PD2 与 SDIO1 冲突。J401 的 1–6 脚依次为目标参考、GND、TCK、TMS、TDI、TDO，串链顺序 U21 → U24，原板 P1 未改。
- TMP10 CLK0 拟配 4.1379 MHz，经 U302 和 R307、R308、R309 分配给两套 CPLD / TDC 和 U13.5。模式 1 的 START、STOP 脉宽各至少 10 ns，间隔至少 3 ns，CAP 与 STOP 取同一参考沿。[TMIS7701 V0.4](../../docs/hardware/tinyGTC拆解/chip/TMIS7701.pdf) 未指定 VCAP 容值，C65、C10 暂用 1 µF。
- VBAT_SW 经 U301 供 3.3 V 数字域，经 U401 供 1.8 V 内核。L9、L6 分别供内核，L18、L11 分别供 TDC。低电量时须实测 VCCIO ≥ 3.0 V。FE3 前端的四路 3.0 V 独立供电保持不变。U13、TMP10 供电及电平匹配仍待完成。
- KiCad 10.0.4 整机 ERC 从 668 降为 472 项错误，第 2–5 页均为零。剩余 433 项未接、12 项输入无驱动、27 项电源无驱动。计数两页 58 个器件的 216 个引脚与 11 种本地封装的编号焊盘集合一致。原有 60 个多引脚网络保留全部原端点。未实现 CPLD 逻辑或固件，未完成时序收敛、实板查线或性能验证。

## FE3 双通道前端与触发

以 tinydevices 的 [Triggering 应用说明](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.Triggering) 和 [输入电路简图](https://www.tinydevices.org/wiki/uploads/TinyGTC/input_v2.png) 为主要依据。第 2 页是 A 路、GHz 预分频及单节锂电池入口，第 3 页是 B 路和触发 DAC 的供电、上拉。视频 01:10、01:47–01:48、02:22 及高清图片用于定位。保留拆机页的 49 个原位号与实例 UUID，另有 39 个工程位号。100 段用于 A 和公共部分，200 段用于 B。

官方简图确定了比较器极性、直流通路、50 Ω 支路和 GHz 取样点。ARW3235 的端口分配、U6 通道分配、检波电路、阻容参数、跨页管脚及电源分区属于 PicoCNT 补设计。FE3 撤去 FE2 的分压偏置和 R109 中点取样。U13.39（PC8）继续留空。未使用 OPA859 或 ADRF5030，保留旧库条目供查看历史图纸。

### 电源与边界

| 电源路径 | 输出网络 | 负载 |
|---|---|---|
| VBAT_SW → L15 → U9 | A_3V0 | U10.5、TMP3.8 |
| VBAT_SW → L14 → U11 | B_3V0 | TMP4.5、U23.8 |
| VBAT_SW → U103（新增） | RF_3V0 | U8 的 6、7、16、17、18 脚，VCP 与 VCC 同轨 |
| VBAT_SW → U104（新增） | DAC_3V0 | U6.1、R112、R113 两个 4.7 kΩ 上拉 |

- J101 是受保护、经整机电源开关的单节锂电池总线接入点，1 脚 VBAT_SW、2 脚 GND。它代表前端供电边界。原板 CN1 四根线极性、充电管理与总开关接法未核实，保留空脚。不要把 FE1 的 5 V 台架电源或 USB VBUS 接到此电池网络。
- 四颗 TPS7A2030PDBVR 的 1、3 脚同网，2 脚接地，4 脚 NC，5 脚各自稳压至标称 3.0 V。输出互不连接。先用带载后 LDO 输入 ≥ 3.30 V 做验证，实测磁珠压降、温升和瞬态。该值是首测条件，未实现欠压切断。LDO 不能升压，低电量时不保证 3.0 V。
- TPS7A20 的 DBV 版在指定条件下输出精度为 ±1.5%，负偏差时可至 2.955 V。ARW3235 的 VDD 下限为 3.0 V，MAX2880 的交流规格测试也从 3.0 V 开始。需在芯片引脚实测冷、热、低电量和动态负载下的最低电压。若要保证全公差工作，应重新评估供电余量或器件。不要把标称 3.0 V 当作最低保证值。
- 本次只调整输入前端及 U6。MCU、CPLD 和时钟芯片各自供电仍待重建。上电前确认 I/O 逻辑阈值、输入钳位、掉电反灌、U6 其余两路输出摆幅以及外设上电时序。

### 图纸及查线顺序

| 核对点 | A 路 | B 路 |
|---|---|---|
| SMA 与 1 MΩ | TMP1.1，D3 与 R19 各自到地 | TMP2.1，D2 与 R27 各自到地 |
| 直流信号进 IN− | A_SMA → R47 → A_SIG → U10.4 | B_SMA → R26 → B_SIG → TMP4.4 |
| 触发参考进 IN+ | U6.8 VOUTC → R8 → A_VTRIG → U10.3，C152 对地 | U6.9 VOUTD → R24 → B_VTRIG → TMP4.3，C252 对地 |
| 输出到计数器 | U10.1 → R53 → A_EDGE → U21.6 | TMP4.1 → R52 → B_EDGE → U24.6 |
| 端接开关控制 | U13.37 PC6 → R102 → TMP3.5，R104 下拉 | U13.38 PC7 → R25 → U23.5，R31 下拉 |
| 端接支路 | A_SMA → R103 → TMP3.7 / 1 → C22 → A_TERM_RF → R44 → 地 | B_SMA → R28 → U23.7 / 1 → C30 → B_TERM_RF → R45 → 地 |
| 功率检波 | A_TERM_RF → R58 → D8 → R106 → PC0 / U13.8 | B_TERM_RF → R56 → D7 → R206 → PC1 / U13.9 |
| GHz 取样 | A_TERM_RF → C48 → U8.5，U8.15 → R108 → U21.7 | 无 |

1. SMA 对地各有独立 1 MΩ 电阻，R47 和 R26 暂取 33 Ω，比较器始终直流耦合。C29、C34、R101 和 C36、C31、R201 均为预留位，默认不装。简图未披露衰减比。即使装了 1 MΩ 电阻，TLV3601 的差模、共模阻抗及偏置电流仍会加载信号源，开关和保护管也有寄生电容。实际端口阻抗、负半周处理和保护能力均未验证。
2. U13.58 / PB6、U13.59 / PB7 暂接 FE_SCL、FE_SDA。U6.4 接地，VOUTC、VOUTD 使用 VDD 参考。R8、R24 暂取 100 Ω，C152、C252 各 1 nF，时间常数 0.1 µs。DAC 输出只接比较器参考输入。TLV3601 的 5 脚由本路 LDO 固定供电。信号从低到高越过门限时，比较器由高变低，输入下降则相反。
3. FE3 未装衰减网络时，理想码值为 round(4096 × Vtrig / VDD_DAC)，截取 0 至 4095。3.0 V 参考对应 0.7324 mV/码和理想满量程约 2.9993 V。1.5 V 设 2048 码。实测先检查 U6.8、U6.9 和两颗比较器 3 脚，再用上下两个方向的慢斜坡验证极性、门限、迟滞和端点摆幅。
4. 原机门限约 0 至 3.9 V，设置步进约 1 mV，迟滞约 5 mV。仅由步进无法推导 0.75 倍衰减。当前 3.0 V 单电源直连版无法实现 3.9 V 触发。TLV3601 在此电源下的共模范围约为 −0.2 至 3.2 V，不能据此给整个端口定额。禁止直接施加 3.9 V、未经限幅的双极性信号或复用原机耐压指标。需要实板查线后再定输入衰减、偏移和钳位。

### 两种测量与数字控制

| 原机功能 | 使用的路径与设置 | FE3 状态 |
|---|---|---|
| SHOW LEVELS、`meas1:volt?`、`meas2:volt?` | 调整 DAC 门限并观察计数器是否仍有边沿，可用于高阻档 | 有参考和边沿通路，未编写扫描程序 |
| AUTO | 单次扫描后取上下边界中点，无信号则保留原值 | 未实现自动逻辑 |
| 功率、`meas1:level?`、`meas2:level?` | 仅 50 Ω 档使用检波器，原机约 100 kHz 至 1 GHz、−20 至 +20 dBm | 肖特基包络及 ADC 取样为自拟，未进行功率标定 |
| 过载回退 | 原机开机且低于 1 GHz 时，约 +18 dBm 可退出 50 Ω | 未实现，不能依赖其保护电路 |

原机扫描每个门限约停留 20 ms，检测到的边界细化到约 5 mV。适合持续变化且每步至少有一个边沿的信号，不测纯直流或负向下限。零中心正弦通常手动设 0 V。FE3 若实现扫描，应限制在实际可输出和可测的范围，超量程只报告边界。设置跟随 A、B 物理输入。计数器切换信号源不会交换两颗 DAC 的职责。

### 模式与射频核对

| 原机模式 | 物理输入 | 原机标称范围及分频 | 门限与边沿 | FE3 端接及计数源 |
|---|---|---|---|---|
| OFF | A、B | 0.01 Hz 至 50 MHz，直通 | 门限可调，边沿可选 | TERM 可选，U21.6 或 U24.6 |
| ON | A、B | 100 Hz 至 350 MHz，÷8 | 门限可调，固定输入上升沿 | TERM 可选，取 EDGE 下降沿 |
| GHz | 仅 A | 5 MHz 至 7 GHz，12 GHz 机型 ÷400，7 GHz 机型 ÷96 | 两者固定 | A_TERM 和 RF_CE 高，U21.7 |
| 12G | 仅 A，12 GHz 机型 | 6 至 12 GHz，÷800 | 两者固定 | A_TERM 和 RF_CE 高，U21.7 |

- TERM 低选 RF2 开路，高选 RF1。交流端接电容 C22、C30 放在 RF1 后，电容后端各接一颗 49.9 Ω。检波器与 A 路 GHz 取样共用该端接节点，U8 入口另有 C48 隔直。ARW3235 内部无隔直电容。R103 和 R28 默认按原图以 0 Ω 连到 RFC。原图未说明开关可承受的直流偏置。若信号含直流，先核实器件限制，并按手册在 RFC 前将这两个预留位改装隔直电容。该改装只影响端接支路。比较器端仍需独立满足共模范围。
- A 普通端接档即使 RF_CE 为低，信号也会经 C48 耦合至 U8，不能通过关断 U8 隔离。去掉旧版中点取样后，理想取样电压加倍。U8 工作输入功率按引脚处 −10 至 +5 dBm 复核。原机检波量程、过载门限及[安全说明](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.Safeoperation)中的额定值均不能替代 FE3 端口实测。禁止用 +18 dBm 做本板过载试验。
- U8 的 LE、CLK、CE、DATA 暂接 PB12、PB13、PB14、PB15（U13.33 至 36）。参考暂取 TMP10.6 的 10 MHz 经 R107、C162 输入。U8.20 悬空，电荷泵置三态。按 12 GHz 机型暂设整数 N = 200、MUX = 1110，PRE = 0 或 1 对应理论 ÷400 或 ÷800。MAX2880 规格起点为 250 MHz，PRE 分界为 6.2 GHz。原机两档的重叠频段需单独验证，不能假设在 6 GHz 或 7 GHz 直接切档就能正确计数。
- 直通、÷8、极性选择及过载联锁尚未在 CPLD 或固件实现。TLV3601 典型翻转频率 325 MHz，ARW3235 标称 0.1 至 8 GHz。原机的低频端接、350 MHz ÷8 档和高于 8 GHz 的性能均待验证。先用受限小信号测比较器波形、端接回波、检波响应与分频计数比。

原机功能对应 [tinyGTC Specification](https://www.tinydevices.org/wiki/pmwiki.php?n=TinyGTC.Specification)。器件依据见 [TLV3601 电气特性](https://www.ti.com/lit/ds/symlink/tlv3601.pdf)、[TPS7A20 第 5 节](https://www.ti.com/lit/ds/symlink/tps7a20.pdf)、[MCP4728](https://www.microchip.com/en-us/product/MCP4728)、[MAX2880 RF Inputs 及表 5](https://www.analog.com/media/en/technical-documentation/data-sheets/max2880.pdf)、[PESD5V0C1BLS-Q 图 11](https://assets.nexperia.com/documents/data-sheet/PESD5V0C1BLS-Q.pdf) 和 [BAT15-03W](https://www.infineon.com/assets/row/public/documents/30/49/infineon-bat15-03w-datasheet-en.pdf)。ARW3235 采用 Archiwave Pre_v0.2 表 2、表 4，实际射频取样位置待查线。

## 图上可追踪的铜箔

以下 10 个网络共涉及 21 个端点，均待实板通断复核。跨过器件的两侧属于不同网络。

| 页 | 首端 | 同网端点 | 查线提示 |
|---|---|---|---|
| 06 | U13.1 | C19.2 | VBAT 旁，电容另一端未定 |
| 07 | U16.14 | L17.1 | VCC_RF 供电侧 |
| 07 | TMP7.C | L17.2、TMP8.2 | GPS 中心针，偏置与射频在此汇合 |
| 07 | U16.11 | TMP8.1 | RF_IN 接收侧 |
| 08 | TMP10.1 | C61.2 | 5351A 的 VDD 侧 |
| 10 | CN2.10 | U5.RT | 背面右上焊盘。CN2.9 与 R16 之间有过孔，未连 |
| 12 | U2.2 | LED1.RB | STAT2，背面右下 |
| 12 | U2.3 | LED1.RT | STAT1，背面右上 |
| 12 | LED1.LT | R3.2 | 背面左上 |
| 12 | LED1.LB | R54.2 | 背面左下 |

## 接口方位

| 位号 | 起始方向 | 画面中的顺序 |
|---|---|---|
| H1 | 右侧方焊盘起 | VDD、BOOT0、RX、TX、BOOT1、GND |
| P2 | 从左到右 | SWDIO、SWCLK、GND、遮挡、疑似 3V3 |
| P1 | 从上到下 | GND、VREF、TDO、TDI、TMS、TCK、3V3、Vtune |

P1、P2 的顺序只用于照片定位。待查 P1 的 JTAG 链顺序、P2 与 U13 之间是否有串阻，以及 U16 的 TXD0、RXD0、1PPS 终点。

## 临时索引

| 页 | 索引 | 实物定位 |
|---|---|---|
| 02、03 | TMP1、TMP2 | CHANNEL_A、CHANNEL_B 中心针和外壳 |
| 02 | TMP3 | A 路 3235，匹配 ARW3235，位号疑为 U12。B 路对应 U23 |
| 03 | TMP4 | C35、R52 附近的比较器，选用 TLV3601DBVR |
| 04、05 | TMP5、TMP6 | R6、R7 旁的 T7701C，匹配 TMIS7701 系列，分别靠近 U21、U24 |
| 07 | TMP7、TMP8 | GPS 接口和串联电容，电容疑为 C21 |
| 08 | TMP9、TMP10 | C50 旁的 C5J（疑似 U28）和 5351A |
| 09 | TMP11、TMP12 | 10MHZ 和 OUT1 接口 |

## FE3 历史版本的 KiCad 复核

KiCad 10.0.4 共 12 页，251 个器件实例、868 个器件引脚，另有 2 个磁珠后的 PWR_FLAG。前端 88 个器件、227 个引脚，第 2、3 页 ERC 均为零。RE1 的 10 组网络未变。全图 668 项 ERC 错误均在其他页面，其中 589 项未接、34 项输入无驱动、45 项电源输入无驱动。与 FE2 的检查结果一致。全图未达到投板条件。

### PicoCNT 封装与 STEP

102 个位号启用 PCB，468 个引脚与 22 种本地封装的编号焊盘集合一致，STEP 路径可解析。前端 DNP 共 6 个，详见图纸及查线顺序。D7、D8 沿用 KiCad 10 SOD-323 模板。D2、D3 以 SOD-882D 模板按 SOD882BD 回流焊图调整，使用简化外形。[RE1 封装预览](../../docs/hardware/PicoCNT_RE1_Packages.pdf) 仅含早期 21 个位号。

| 位号 | PicoCNT 封装名 | 定位说明 |
|---|---|---|
| J101 | Header_1x02_P2.54 | 标记 1S 供电边界，非原板 CN1 |
| U103、U104 | TPS7A2030PDBVR | 新增 RF 和 DAC 独立 3.0 V 稳压 |
| D2、D3 | PESD5V0C1BLS-Q | 双向静电防护，SOD882BD |
| D7、D8 | BAT15-03W | 肖特基检波，1 脚为阴极 |
| U10、TMP4 | TLV3601DBVR | A、B 路比较器，原件疑似 MS8921S，按指定型号替代 |
| U3、U9、U11、U19、U20、U25 | TPS7A2030PDBVR | 原顶标 41ZL，按指定型号替代，标称 3.0 V |
| TMP3、U23 | ARW3235 | DFN-8，9 为 EP_GND |
| U8 | MAX2880ETP+ | TQFN-20，21 为 EP |
| U21、U24 | XC2C32A-6QFG32C | 仅复用 QFG32 外形，33 为 EP，速度等级待核 |
| TMP5、TMP6 | TMIS7701 | TSSOP-14 |
| U13 | AT32F403ARGT7 | LQFP-64 |
| U16 | ATGM336H-5N-31 | 18 个半孔焊盘 |
| U6 | MCP4728-E_UN | MSOP-10 |
| TMP10 | SJWCH5351A-GT | 按顶标和十脚外形，订货后缀待核 |
| U14 | RS2G126XM | 按 02:29 画面先用 MSOP-8，若实测本体为 4.4 × 3 mm，切换到 RS2G126XQ |
| U2 | CS5181E | EQA16L，17 为 GND 散热焊盘，实测前复核间距 |

### SOT-23-5 替代选型

保留原顶标和视频时间。U10 与 TMP4 依据 A、B 两路对应位置选定。U18 的 S5VH、U30 的 S2VH 不在本次范围。各路 3.0 V 独立。U9、U11、U103 和 U104 已按 FE3 接线，其余稳压器负载仍待查。两款专用封装在库中的旋转方向不同，按焊盘编号复核。

| TI 手册 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| [TPS7A2030PDBVR](https://www.ti.com/lit/ds/symlink/tps7a20.pdf#page=4) | IN | GND | EN | NC | OUT 3.0 V |
| [TLV3601DBVR](https://www.ti.com/lit/ds/symlink/tlv3601.pdf#page=3) | OUT | VEE | IN+ | IN− | VCC |

<details>
<summary>历史资料 · 1.0-D1 台架方案（仅用于原六页图）</summary>

## PicoCNT Rev1.0 引脚分配与台架接线

2026-12-14 · 原理图 1.0-D1 · [六页矢量图](../../docs/hardware/PicoCNT_Rev1.0_D1.pdf)

本表对应 U1 AT32F403ARGT7 的 LQFP64 脚号。网络名以图纸为准，后缀 _N 表示低有效。每次硬件改版须同步更新。本版采用双通道台架接线，CPLD 逻辑和固件复用仍待验证，不能据此直接投板。

## 先看接口

| 接口 | 按针号递增排列 | 使用条件 |
|---|---|---|
| J1 | 1 为 +3V3，2 为 +1V8，3 为 GND | 外部稳压并共地。没有电池、USB 直供或电源保护电路。 |
| J2 | 1 VTref，2 SWDIO，3 GND，4 SWCLK，5 GND，6 SWO，7 键位，8 悬空，9 GND，10 NRST | 2×5，1.27 mm。使用堵孔线缆时去掉第 7 针。 |
| J3 | 1 DBG_TX，2 DBG_RX，3 GND | 3.3 V 逻辑串口，接适配器 RX、TX、GND。 |
| J4 | 1 为 +3V3，2 为 BOOT0，3 为 GND | 默认不插跳帽。1–2 短接后复位用于系统引导。 |
| J5 / J7 | 1 SIG_IN，2 GND，3 GND | A / B 输入只接已整形的 3.3 V 数字边沿，无模拟保护和 50 Ω 终端。 |
| J6 / J8 | 1 VTref，2 GND，3 TCK，4 TMS，5 TDI，6 TDO | A / B 两片 CPLD 独立下载。自定义针序，连接前核对下载器。 |
| J9 | 1 GPS_RF，2 GND | 当前按有源天线设计。U6.14 经 L1 向中心导体供电。 |

## 通道 A 和 B

每格依次列出网络、U1 端口与物理脚号。A 使用 U2、U3 和 SPI1，B 使用 U4、U5 和 SPI2。两张子图中的同名局部网络彼此隔离。

| 作用 | A | B | 对端或启动状态 |
|---|---|---|---|
| 片选 | A_CS_N · PA4 (20) | B_CS_N · PB12 (33) | TDC 11，上拉 |
| SPI 时钟 | A_SCK · PA5 (21) | B_SCK · PB13 (34) | TDC 12 |
| 数据到主控 | A_MISO · PA6 (22) | B_MISO · PB14 (35) | TDC 9 |
| 数据到 TDC | A_MOSI · PA7 (23) | B_MOSI · PB15 (36) | TDC 10 |
| 使能 | A_EN · PC0 (8) | B_EN · PC1 (9) | TDC 1，下拉 |
| 中断 | A_INT_N · PC4 (24) | B_INT_N · PC5 (25) | TDC 8，上拉 |
| 允许捕获 | A_ARM · PB0 (26) | B_ARM · PB1 (27) | CPLD 22，下拉 |
| 计数 | A_COUNT · PA8 (41) | B_COUNT · PC6 (37) | CPLD 30，拟用 TMR1_CH1 和 TMR8_CH1 |
| 捕获 | A_CAP · PB8 (61) | B_CAP · PB9 (62) | CPLD 24，拟用 TMR4_CH3 和 CH4 |

两片 XC2C32A 的 6 脚接本通道输入，7 脚与 TMIS7701 的 5 脚共用通道参考。29、28 脚分别驱动 TDC 的 3 脚 START、4 脚 STOP。TDC 的 2 脚 TRIGG 只到 TP20、TP40。CPLD 的 20 脚接 +1V8，4、12、27 脚接 +3V3，11、21、26 和裸焊盘 33 接地。

## 主控、时钟与授时

| 网络 | U1 端口和脚号 | 连接 |
|---|---|---|
| DBG_TX / DBG_RX | PA9 (42) / PA10 (43) | USART1，J3 |
| SWDIO / SWCLK / SWO | PA13 (46) / PA14 (49) / PB3 (55) | J2 |
| NRST / BOOT0 / BOOT1 | NRST (7) / BOOT0 (60) / PB2 (28) | SW1 复位，R2、R3 分别下拉两根启动线 |
| KEY_N / LED_N | PA0 (14) / PC13 (2) | SW2 按下为低，D1 输出低时亮 |
| GPS_TX / GPS_RX | PA3 (17) / PA2 (16) | 按模块命名。U6.2 → USART2_RX，U6.3 ← USART2_TX |
| GPS_PPS | PA1 (15) | U6.4，拟用 TMR2_CH2 捕获 |
| DAC_SCL / DAC_SDA | PB6 (58) / PB7 (59) | I2C1，U7.2 / U7.3 |
| DAC_LDAC_N / DAC_RDY_N | PC2 (10) / PC3 (11) | U7.4 / U7.5 |
| CLK_SCL / CLK_SDA | PB10 (29) / PB11 (30) | I2C2，U8.4 / U8.5 |
| MCU_HEXT | PD0 (5) | U8 CLK0 经 R80 输入，外部时钟旁路模式。PD1 (6) 悬空。 |

U1 的 1、13、19、32、48、64 脚接 +3V3，12、18、31、47、63 脚接 GND。U6 的 VBAT 与 VCC 共用 +3V3。两条 I²C 总线分开，按 U7 与 U8 的 7 位地址均为 0x60 设计。U7 输出 A、B、C、D 依次接 TP63、TP62、TP61、TP60，暂未接阈值或压控端。

## 台架验证顺序

1. 先核定 C21、C41。两颗 TMIS7701 各自的 13 脚 VCAP 只接本路电容。[V0.4 手册](../../docs/hardware/tinyGTC拆解/chip/TMIS7701.pdf) 第 3 页仅说明外接去耦，未给容值。TBD 不能当成免装标记。
2. 复核 Y1 的负载、U8 配置、两条总线的上拉以及 L1 的自谐振频率和天线电流。串阻 33 Ω、偏置电感 47 nH 和通用阻容值均为设计初值。
3. MCU 先用内部时钟启动，保持 EN、ARM 低，CS_N 高。通过 I2C2 配置 U8，实测 CLK0 和 REF_A、REF_B 后再切换 HEXT。CLK1、CLK2 分别经 R81、R82 接两通道，TDC 参考先按 8 MHz 验证。25 MHz 是合成器输入晶体频率。PPS 只接捕获，尚未闭环驯服。
4. 分别完成 CPLD 引脚约束、综合和时序检查。确认 ARM、COUNT、CAP 的时序，START 和 STOP 脉宽各不小于 10 ns。核对 MCU 定时器复用、计数上限和溢出处理后，再校准 A/B 通道延迟。

</details>
