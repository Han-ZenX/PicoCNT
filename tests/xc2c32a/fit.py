"""Run independent ISE 14.7 area probes. Set XILINX to the ISE directory."""
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
TARGET = "xc2c32a-6-qfg32"
CONTROL = "xc2c64a-7-qfg48"
BASE = {"sig": 6, "arm": 22, "cfg_n": 3, "sck": 5, "sdo": 30}
TIMING = {"refclk": 8, "start": 29, "stop": 28, "cap": 24}
SELECT = {"rf_ref": 1, "out_src": 2, "mosi": 9, "gps_pps": 10,
          "ext_mon": 13, "term": 17, "en": 19, "trigg": 23, "fwd": 31, "peer": 32}
RF = {"rf_div": 7, "rf_ce": 18}


def check_frontend(directory, channel):
    bench = (HERE / "frontend_tb.v").read_text(encoding="ascii")
    if channel == "A":
        bench = "`define CHANNEL_A\n" + bench
    (directory / "tb.v").write_text(bench)
    (directory / "sim.prj").write_text('verilog work "probe.v"\nverilog work "tb.v"\n')
    for name, command in [
        ("timing", ["taengine", "-f", "probe", "-l", "summary.tim"]),
        ("fuse", ["fuse", "-prj", "sim.prj", "-o", "check.exe", "work.frontend_tb"]),
    ]:
        with (directory / f"{name}.log").open("wb") as log:
            subprocess.run(command, cwd=directory, stdout=log, stderr=subprocess.STDOUT, check=True)
    simulation = subprocess.run([str(directory / "check.exe")], cwd=directory,
                                input=b"run 10 us\nquit\n", stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, timeout=30)
    (directory / "simulation.log").write_bytes(simulation.stdout)
    if simulation.returncode or b"PASS frontend" not in simulation.stdout:
        raise RuntimeError(f"See {directory / 'simulation.log'}")


def fit(case):
    profile, width, part = case
    variant = "frontend" if width is None else str(width)
    directory = output / f"{profile}_{variant}_{part}"
    directory.mkdir()
    pins = BASE.copy()
    defines = []
    if width is None:
        top = "frontend"
        pins["count_out"] = pins.pop("sdo")
    else:
        top = "probe"
        defines.append(f"`define COUNT_WIDTH {width}")
        if profile != "base":
            defines.append("`define TIMING_PATH")
        if profile in ("A", "B"):
            defines.append("`define SELECT_PATH")
    if profile != "base":
        pins.update(TIMING)
    if profile in ("A", "B"):
        pins.update(SELECT)
    if profile == "A":
        defines.append("`define CHANNEL_A")
        pins.update(RF)
    rtl = (HERE / f"{top}.v").read_text(encoding="ascii")
    (directory / "probe.v").write_text("\n".join(defines) + "\n" + rtl)
    # NGDBuild automatically loads a same-name UCF even without -uc.
    if part == TARGET:
        (directory / "probe.ucf").write_text("".join(
            f'NET "{net}" LOC = "P{pin}";\n' for net, pin in pins.items()))
    (directory / "probe.prj").write_text('verilog work "probe.v"\n')
    (directory / "probe.xst").write_text(
        f"run -ifn probe.prj -ifmt mixed -ofn probe.ngc -ofmt NGC -p {part} "
        f"-top {top} -opt_mode Area -opt_level 2\n")
    # The larger part is a capacity control only, with automatic pinout.
    constraints = ["-uc", "probe.ucf"] if part == TARGET else []
    commands = [
        ["xst", "-ifn", "probe.xst", "-ofn", "probe.syr"],
        ["ngdbuild", "-p", part, *constraints, "probe.ngc", "probe.ngd"],
        ["cpldfit", "-p", part, "-optimize", "density", "-loc", "on",
         "-iostd", "LVCMOS33", "probe.ngd"],
    ]
    for command in commands:
        with (directory / (command[0] + ".log")).open("wb") as log:
            result = subprocess.run(command, cwd=directory, stdout=log, stderr=subprocess.STDOUT)
        if result.returncode and command[0] != "cpldfit":
            raise RuntimeError(f"See {log.name}")
    synthesis = (directory / "probe.syr").read_text(errors="replace")
    registers = re.findall(r"FlipFlops/Latches\s*:\s*(\d+)", synthesis)
    messages = (directory / "cpldfit.log").read_text(errors="replace")
    required = re.findall(r"requires at least (\d+) macrocells", messages)
    if result.returncode and (not required or top == "frontend"):
        raise RuntimeError(f"See {directory / 'cpldfit.log'}")
    status = f"needs {min(map(int, required))} macrocells" if required else ""
    report = directory / "probe.rpt"
    if not result.returncode:
        lines = report.read_text(errors="replace").splitlines()
        status = " ".join(line.strip() for line in lines
                          if line.startswith("Fitting Status") or re.match(r"^\s*\d+\s*/(32|64) ", line))
        if top == "frontend":
            check_frontend(directory, profile)
            status += " ISim PASS"
    return f"{directory.name}: XST FF {registers[-1]}, {status}"


if __name__ == "__main__":
    ise = Path(os.environ["XILINX"])
    os.environ["PATH"] = os.pathsep.join(
        [str(ise / "bin/nt64"), str(ise / "lib/nt64"), os.environ["PATH"]])
    output = Path(tempfile.mkdtemp(prefix="picocnt_fit_"))
    print(output, flush=True)
    cases = [("base", 13, TARGET)]
    cases.extend(("timing", width, TARGET) for width in (11, 12, 13))
    for channel in ("A", "B"):
        cases.extend([(channel, 8, TARGET), (channel, 13, TARGET), (channel, 13, CONTROL)])
    if sys.argv[1:] == ["--frontend"]:
        cases = [(channel, None, TARGET) for channel in ("A", "B")]
    with ThreadPoolExecutor(max_workers=3) as pool:
        for summary in pool.map(fit, cases):
            print(summary, flush=True)
