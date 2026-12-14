# H-920B / H-9220 project context

## Persistent project memory

The user requested a detailed codebase understanding and persistent project memory on 2026-10-21 and renewed that request on 2026-11-09.

Before substantial work, read `docs/项目架构与持久记忆_2026-11-09.pdf` first. It supersedes conflicting implementation and validation claims in the older notes. Use `docs/项目记忆.md` and `docs/项目代码全景与维护手册.md` as historical context, `docs/项目源码索引.md` to locate code, and `docs/项目配置与数据库字典.md` for historical defaults and schemas. Verify current source before relying on them. Save new documentation as PDF under docs. Keep memory current when changing architecture, interfaces, units, storage or validation status.

Follow the existing `CLAUDE.md`: communicate in Simplified Chinese, write new code comments in English, and keep changes focused.

## Stable orientation

- `H710/H-710R/H-710R` builds H-920B; `H710/H-710R/H-7100R` builds H-9220.
- Windows x86, Qt 5, C++11, qmake/MSVC; the top-level `H-7100R.pro` builds 20 ordered subprojects.
- HFunction dispatches UI actions; HMeasure is the shared measurement kernel; DataObj stores per-channel `.hoc` settings/results. HDataccess/HModel and RunTestThread serve `.hor` batch projects.
- `.hoc` and `.hor` are SQLite files. Runtime config is the application's `H-920B.ini`; new projects require the Template databases.
- Include/commbase.cpp and visalibrary.cpp are compiled separately into multiple instrument DLLs. A shared communication change requires rebuilding affected modules.
- KS6000X uses a TCPIP VISA resource through CommGpib; LeCroy uses ActiveDSO; ChamberBase has a separate serial implementation.
- Logical A–J channels, station indices and physical oscilloscope C1/C3 inputs are distinct.
- HPrinterSet is currently an executable; HPrinterChildSet is a DLL.

## Current validation and implementation boundaries

- Voltage-parameter extension (2026-11-09) is documented in `docs/H920B_新增VO_VSE_VHLD参数说明_修订版.pdf`. VO=(VH+VL)/2, VSE=VH-VL, VHLD=2*(VH-VL), using the existing probe-scaled levels. Legacy Vo codes and JSON result keys are normalized to VO on hoc load. These are registered OSC parameters, default V/four decimals, with standalone selection and consistent demo values. HMeasure debug build and 57 regression checks passed; hardware acceptance remains pending. Tests are in `tests/voltage_parameters`, isolated output in `tmp/voltage-parameters/bin`; runtime H710/bin was not replaced.
- Current baseline is commit `3629121f79295435f98dcdb68c38e71e9830ce0d`, software 1.0.5, verified on 2026-11-09. The initial working tree was clean. Of 368 historical manifest entries, 353 match, 14 changed and waveformdata.h is absent.
- Current KS6000X uses a fixed 1000-point ASCII request and fixed header trimming. VISA uses one 32768-byte read. The historical bounded reads, strict parsing, preamble timing and paired acquisition implementation are absent from current source, as is tests/ks6000x. Historical two-module build and 106-check results do not validate this baseline. This review performed static inspection only.
- START T1 currently estimates time from ten divisions and sample count, and C3 storage overwrites wave_data1. MEASURE/Low_Freq_Per defaults to 0.6 and affects START T/START F formatting and limits for reference frequency <= 500000 Hz; it overwrites the converted value with scaled raw data, requiring unit-path verification.
- Known gaps include placeholder ReadI/ReadDmmVcc and non-actuating SetStation, incomplete failure propagation and SQL connection/thread ownership issues. Consult the detailed notes; do not describe registered interfaces or commented branches as completed hardware support.
- Source analysis, build success, simulated tests and hardware acceptance are separate evidence levels.
- The documentation task did not authorize automatically fixing every recorded issue. Preserve any user changes found in future sessions; the old claim of existing uncommitted KS6000X work does not describe the 2026-11-09 initial working tree.
