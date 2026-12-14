# PicoCNT Rev1.0 引脚分配与台架接线

2026-12-14 · 原理图 1.0-D1 · [KiCad 总图](../schematic/v1.0/PicoCNT_Rev1.0/PicoCNT_Rev1.0.kicad_sch) · [六页矢量图](../../docs/hardware/PicoCNT_Rev1.0_D1.pdf)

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
