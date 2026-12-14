# PicoCNT Rev1.0 原理图备料与核对清单

2026-12-14 · KiCad 10.0.4 · 在符号选择器中输入 `PicoCNT:` 再搜索下表型号。本清单区分拆机线索、备选器件与通用件。数量按库条目统计，实际装配数量由电路决定。

## 第一张图先定时基和总线

| 目标 | 建议连接 | 画图注意事项 |
|---|---|---|
| 先跑通时钟合成 | `XTAL_3225_4P` 配 `SJWCH5351A-GT` | 胜金微 V03 第 3 至 5 页给出 XA、XB 和 25 或 27 MHz 晶体。选定实际晶体负载电容，再配置内部电容。没有确认这个型号能以 10 MHz 有源时钟直接驱动 XA。 |
| 由 10 MHz 时基合成测量时钟 | `AST3TQ53-V-10.000MHZ-5-C-T5` 的 OUT 接 `Si5351C-B-GM` 的 CLKIN（6 脚） | 这是自研候选方案。Si5351C 的 CLKIN 输入范围 10 至 100 MHz。按所选输入配置 PLL，21 号裸焊盘接地。两种合成方案的引脚和封装不同。 |
| GNSS 驯服 | `ATGM336H-5N-31` 的 4 脚 1PPS 接硬件捕获，TXD0 接 MCU RX | 11 脚 RF_IN 接天线网络。7、13、15、18 脚保留悬空。14 脚 VCC_RF 是供电输出。按天线类型选择偏置电路。 |
| DAC 与时钟配置 | MCP4728 接一组 I²C，时钟合成器接另一组 | MCP4728 出厂地址位通常为 000，7 位地址 0x60。SJWCH5351A-GT 默认同为 0x60。若要改写 DAC 地址，先保证能单独访问，预留 LDAC 控制与总线隔离位置。每条总线分别核算上拉。 |
| 压控调频 | DAC 输出经缩放、滤波后接 VCTCXO 的 1 脚 VC | 此款 Abracon 器件标称 3.3 V 供电，控制范围 0.5 至 2.5 V，中心 1.5 V。检查上电默认码及满量程，输出端预留测试点。 |
| 时钟分配 | 选 `LMK1C1102PWR` 或 `LMK1C1104PWR` | 一分二或一分四。2 脚 1G 高有效。为各路输出预留串阻，核对 MCU 和两路 TDC 的输入电平、启动和时钟切换条件。 |

## 其余分图

| 分图 | 可直接搜索的库名 | 使用边界 |
|---|---|---|
| MCU 与调试 | AT32F403ARGT7、ARM_SWD_10、B3U-1000P、LED_0603 | 检查 BOOT0、复位、各组电源和去耦。SWD 为 2×5、1.27 mm 直排针。7 脚为键位，使用堵孔线缆时去掉对应针脚。 |
| CPLD 与时间测量 | XC2C32A-6QFG32C、TMIS7701、Header_1x06_P2.54 | 两通道可复用同一符号各放两次。XC2C32A 的 20 脚为 1.8 V 内核，4 脚 JTAG 辅助电源与 12、27 脚 I/O 电源分别处理。通用六针排针建议标注 VTREF、GND、TCK、TMS、TDI、TDO，并按下载器复核顺序。TDC 的 6 脚 NC，13 脚 VCAP 用于内部 LDO 去耦。 |
| 输入与触发 | SMA_132289、TLV3601DBVR、SN74LVC2G126DCUR、MCP4728-E_UN | 比较器和三态缓冲器为备选。画出输入保护、终端、偏置与阈值网络后再评估带宽和抖动。未选定 GHz 预分频器。SMA 板边安装需核对板厚。 |
| 电源 | TLV75518PDBVR、TLV75533PDBVR、FB_0603 | 1.8 V、3.3 V LDO 候选。按负载核算压差、耗散和温升，输入输出各预留至少 1 µF 并校核直流偏压降容。电池充电、保护及升降压方案待定。 |
| USB 与记录 | USB4105-GF-A、USBLC6-2SC6、DM3AT-SF-PEJM5 | USB-C 按 USB 2.0 设备角色设计，CC1、CC2 分别处理。A1/B12、A12/B1 接 GND，A4/B9、A9/B4 接 VBUS，正反面同名 D+、D− 分别合并。SD 座有 9、10 两个检测端。 |
| 天线与扩展 | U.FL-R-SMT-1、Header_1x03_P2.54、Header_1x04_P2.54、TP_1mm | 天线按 50 Ω 走线。排针可作串口、调试或外部参考。测试点只有裸焊盘，无实体模型。 |
| 辅料 | R_0402、R_0603、C_0402、C_0603、C_0805、L_0603 | 英制封装。放置后填写实际值、容差、额定值和料号。FB_0603 与 L_0603 共用相同的通用几何。 |

## 投板前复核

- 新增 30 个符号、26 个本地封装、25 个 STEP。GNSS、Abracon 及 Si5351C 为按图建立的简化机械模型。其余实体使用 KiCad 标准 STEP。模型用于检查方向与占位，不能代替实物和公差校核。
- GNSS 按中科微手册第 7 页绘制。两列中心距 9.0 mm，脚距 0.8 mm，焊盘 1.5 × 0.6 mm。Abracon 按 2021 年 2 月版本第 6 页新版外形，1 脚在左下，两个工厂测试焊盘留空且不接网络，订货时核对批次。
- Si5351C 按 Skyworks 表 22 取焊盘 0.80 × 0.30 mm、对边中心距 4.00 mm 和 2.70 mm 中心焊盘。SN74LVC2G126DCUR 按 TI DCU0008A 取 0.85 × 0.30 mm、对边中心距 3.10 mm。SJWCH5351A-GT 采用 MSOP-10 通用焊盘，宽度由 0.35 调为 0.30 mm，保留 0.20 mm 铜间距。
- USB4105-GF-A 原版接地焊盘与非金属化定位孔约相距 0.194 mm，项目要求 0.25 mm。项目版仅将 A1/B12、A12/B1 两处重叠地焊盘的靠孔端缩短 0.07 mm，长度为 1.08 mm，保留外端及孔位。该处与厂家推荐图有差异，首板前请对照端子与钢网复核。
- [初稿 1.0-D1](PicoCNT_Rev1.0_D1.pdf) 已将 MCU、XC2C32A 和 MCP4728 的未指定引脚类型更新为电源、输入、输出、双向等实际类别，并修正 XC2C32A 的 9 脚显示为 I/O。MCU 封装仍来自全局 Package_QFP 库。详见[引脚表及待验证项](../../hardware/pinout/pinout.md)。
- 备库时使用独立测试板和项目规则。26 个封装逐一载入，USB-C 共用电源端按同网连接，KiCad DRC 未报告违规或封装不一致。独立测试板未覆盖实际电路。1.0-D1 六页原理图另行通过工程 ERC，信号完整性、机械装配及实机性能待验证。显示屏、电池、充电方式和 GHz 射频链路均需先确定规格。

## 核对资料

[中科微 ATGM336H-5N 第 7 至 8 页](https://atta.szlcsc.com/upload/public/pdf/source/20240923/2348A56A6CF2F6A84A54CDC8F94B4056.pdf#page=7) · [胜金微 SJWCH5351A-GT V03](https://shop.sh-mems.com/datasheets-en/5351A-GT_Datasheet.pdf) · [Skyworks Si5351 Rev 1.3](https://www.skyworksinc.com/-/media/SkyWorks/SL/documents/public/data-sheets/Si5351-B.pdf) · [Abracon AST3TQ53 第 6 页](https://abracon.com/Oscillators/AST3TQ53.pdf#page=6)

[Microchip MCP4728](https://www.microchip.com/en-us/product/MCP4728) · [AMD DS310](https://docs.amd.com/api/khub/documents/Jk6jWOFmqdQSpKxDkJy6Ww/content) · [TMIS7701 V0.4](tinyGTC拆解/chip/TMIS7701.pdf) · [TI LMK1C110x](https://www.ti.com/lit/ds/symlink/lmk1c1102.pdf) · [TI TLV3601](https://www.ti.com/lit/ds/symlink/tlv3601.pdf) · [TI TLV755P](https://www.ti.com/lit/ds/symlink/tlv755p.pdf) · [TI SN74LVC2G126](https://www.ti.com/lit/ds/symlink/sn74lvc2g126.pdf) · [GCT USB4105](https://gct.co/files/drawings/usb4105.pdf)

## 标准库来源

下表列出本次复用的 KiCad 10 符号、封装及同名 STEP 的来源。版权归 KiCad 库贡献者，遵循 [CC BY-SA 4.0 及 KiCad 库例外条款](https://www.kicad.org/libraries/license/)。项目版修改了名称、属性、模型相对路径及上文标明的焊盘。衍生库条目沿用原许可，STEP 文件保留原始声明。Si5351C 仅复用标准符号和封装，模型另建。稳压器及 USB 保护器件沿用标准库中对应的父符号图形和引脚。

| 项目条目 | KiCad 源条目 |
|---|---|
| `SJWCH5351A-GT` | `Package_SO.pretty/MSOP-10_3x3mm_P0.5mm` |
| `Si5351C-B-GM` | `Package_DFN_QFN.pretty/QFN-20-1EP_4x4mm_P0.5mm_EP2.7x2.7mm` |
| `Si5351C-B-GM` | `Oscillator:Si5351C-B-GM` |
| `TSSOP-8_4.4x3mm_P0.65mm` | `Package_SO.pretty/TSSOP-8_4.4x3mm_P0.65mm` |
| `VSSOP-8_2.3x2mm_P0.5mm` | `Package_SO.pretty/VSSOP-8_2.3x2mm_P0.5mm` |
| `SOT-23-5` | `Package_TO_SOT_SMD.pretty/SOT-23-5` |
| `TLV75518PDBVR` | `Regulator_Linear:TLV70012_SOT23-5` |
| `TLV75533PDBVR` | `Regulator_Linear:TLV70012_SOT23-5` |
| `SOT-23-6` | `Package_TO_SOT_SMD.pretty/SOT-23-6` |
| `USBLC6-2SC6` | `Power_Protection:USBLC6-2P6` |
| `USB4105-GF-A` | `Connector_USB.pretty/USB_C_Receptacle_GCT_USB4105-xx-A_16P_TopMnt_Horizontal` |
| `USB4105-GF-A` | `Connector:USB_C_Receptacle_USB2.0_16P` |
| `SMA_132289` | `Connector_Coaxial.pretty/SMA_Amphenol_132289_EdgeMount` |
| `SMA_132289` | `Connector:Conn_Coaxial` |
| `U.FL-R-SMT-1` | `Connector_Coaxial.pretty/U.FL_Hirose_U.FL-R-SMT-1_Vertical` |
| `U.FL-R-SMT-1` | `Connector:Conn_Coaxial` |
| `DM3AT-SF-PEJM5` | `Connector_Card.pretty/microSD_HC_Hirose_DM3AT-SF-PEJM5` |
| `DM3AT-SF-PEJM5` | `Connector:Micro_SD_Card_Det2` |
| `ARM_SWD_10` | `Connector_PinHeader_1.27mm.pretty/PinHeader_2x05_P1.27mm_Vertical` |
| `ARM_SWD_10` | `Connector:Conn_ARM_JTAG_SWD_10` |
| `Header_1x03_P2.54` | `Connector_PinHeader_2.54mm.pretty/PinHeader_1x03_P2.54mm_Vertical` |
| `Header_1x03_P2.54` | `Connector:Conn_01x03_Pin` |
| `Header_1x04_P2.54` | `Connector_PinHeader_2.54mm.pretty/PinHeader_1x04_P2.54mm_Vertical` |
| `Header_1x04_P2.54` | `Connector:Conn_01x04_Pin` |
| `Header_1x06_P2.54` | `Connector_PinHeader_2.54mm.pretty/PinHeader_1x06_P2.54mm_Vertical` |
| `Header_1x06_P2.54` | `Connector:Conn_01x06_Pin` |
| `TP_1mm` | `TestPoint.pretty/TestPoint_Pad_D1.0mm` |
| `TP_1mm` | `Connector:TestPoint` |
| `SW_SPST_B3U-1000P` | `Button_Switch_SMD.pretty/SW_SPST_B3U-1000P` |
| `B3U-1000P` | `Switch:SW_Push` |
| `Crystal_SMD_3225-4Pin_3.2x2.5mm` | `Crystal.pretty/Crystal_SMD_3225-4Pin_3.2x2.5mm` |
| `XTAL_3225_4P` | `Device:Crystal_GND24` |
| `C_0402_1005Metric` | `Capacitor_SMD.pretty/C_0402_1005Metric` |
| `C_0402` | `Device:C` |
| `C_0603_1608Metric` | `Capacitor_SMD.pretty/C_0603_1608Metric` |
| `C_0603` | `Device:C` |
| `C_0805_2012Metric` | `Capacitor_SMD.pretty/C_0805_2012Metric` |
| `C_0805` | `Device:C` |
| `R_0402_1005Metric` | `Resistor_SMD.pretty/R_0402_1005Metric` |
| `R_0402` | `Device:R` |
| `R_0603_1608Metric` | `Resistor_SMD.pretty/R_0603_1608Metric` |
| `R_0603` | `Device:R` |
| `L_0603_1608Metric` | `Inductor_SMD.pretty/L_0603_1608Metric` |
| `L_0603` | `Device:L` |
| `FB_0603` | `Device:FerriteBead` |
| `LED_0603_1608Metric` | `LED_SMD.pretty/LED_0603_1608Metric` |
| `LED_0603` | `Device:LED` |
