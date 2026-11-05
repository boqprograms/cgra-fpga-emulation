"""Run CGRA FPGA scan workloads through the course FT232H driver."""

import argparse
import importlib
from pathlib import Path
import struct
import sys
import time

C_DIR = 0xDF
D_DIR = 0x40
PINS = {"load_chain": 0, "load_chip": 1, "phi": 2, "phi_bar": 3,
        "data_in": 4, "rst_n": 6, "scan_id": 7}
MEMORY_SIZE = 344
MATRIX_A = [[1, 2, 3, 4], [5, 6, 7, 8], [9, 10, 11, 12], [13, 14, 15, 16]]
MATRIX_B = [[0.5, 10, 20, 30], [40, 50, 60, 70], [-1, -2, -3, -4],
            [0.25, 0.75, 100, 200]]
SENTINEL = 0xBAD0BAD0BAD0BAD0


def f16(value):
    return int.from_bytes(struct.pack(">e", value), "big")


def from_f16(bits):
    return struct.unpack(">e", bits.to_bytes(2, "big"))[0]


def half(value):
    return from_f16(f16(value))


def pack_word(values):
    word = 0
    for value in values:
        word = (word << 16) | f16(value)
    return word


def unpack_word(word):
    return [from_f16((word >> shift) & 0xFFFF) for shift in (48, 32, 16, 0)]


def workload(case):
    if case == "checkerboard":
        a = [[1 + (r + c) % 2 for c in range(4)] for r in range(4)]
        b = [[3 + (r + c) % 2 for c in range(4)] for r in range(4)]
    elif case == "binary-rows":
        a = [[1 if r % 2 == 0 else 0 for _ in range(4)] for r in range(4)]
        b = [row[:] for row in a]
    else:
        a, b = MATRIX_A, MATRIX_B
    if case == "add":
        aw = [pack_word([a[r][3-w] for r in range(4)]) for w in range(4)]
        bw = [pack_word(b[3-w]) for w in range(4)]
        c = [[half(half(a[r][col]) + half(b[r][col])) for col in range(4)]
             for r in range(4)]
        input_base, output_base, func, op = 0, 0, 2, 1
    else:
        aw = [pack_word([a[r][t-r] if 0 <= t-r < 4 else 0 for r in range(4)])
              for t in range(7)]
        bw = [pack_word([b[t-col][col] if 0 <= t-col < 4 else 0 for col in range(4)])
              for t in range(7)]
        c = []
        for r in range(4):
            row = []
            for col in range(4):
                acc = 0.0
                for k in range(4):
                    acc = half(half(a[r][k]) * half(b[k][col]) + acc)
                row.append(acc)
            c.append(row)
        input_base, output_base, func, op = MEMORY_SIZE-7, MEMORY_SIZE-4, 1, 4
    controller = (1 << 95) | (func << 90) | (output_base << 54) | (input_base << 44)
    pe = (1 << 94) | (op << 86) | (1 << 81) | (f16(10) << 64)
    return dict(a=a, b=b, c=c, aw=aw, bw=bw, expected=[pack_word(row) for row in c[::-1]],
                input_base=input_base, output_base=output_base, controller=controller, pe=pe)


# Scan transport.
class ScanPort:
    def __init__(self, ft, step=0.001, settle=0.01):
        self.ft, self.step, self.settle = ft, step, settle
        self.c = 0
        self.scan_id = 0

    def drive(self, **pins):
        for name, value in pins.items():
            mask = 1 << PINS[name]
            self.c = (self.c | mask) if value else (self.c & ~mask)
        self.ft.set_pins_high(self.c, C_DIR)

    def shift(self, frame, capture=False):
        response = 0
        for bit in range(87):
            self.drive(data_in=(frame >> bit) & 1)
            time.sleep(self.step)
            if capture:
                response |= ((self.ft.read_pins_high() >> 5) & 1) << bit
            self.drive(phi=1); time.sleep(self.step)
            self.drive(phi=0); time.sleep(self.step)
            self.drive(phi_bar=1); time.sleep(self.step)
            self.drive(phi_bar=0); time.sleep(self.step)
        self.drive(data_in=0)
        return response

    def transaction(self, write, address, data=0):
        frame = int(write) | (int(not write) << 1) | (address << 2) | (data << 22)
        self.shift(frame)
        time.sleep(self.settle)
        self.drive(load_chip=1); time.sleep(self.settle)
        self.drive(load_chip=0); time.sleep(self.settle)
        self.scan_id ^= 1
        self.drive(scan_id=self.scan_id); time.sleep(self.settle)
        if write:
            return None
        self.drive(load_chain=1); time.sleep(self.step)
        self.drive(phi=1); time.sleep(self.step)
        self.drive(phi=0); time.sleep(self.step)
        self.drive(load_chain=0); time.sleep(self.step)
        self.drive(phi_bar=1); time.sleep(self.step)
        self.drive(phi_bar=0); time.sleep(self.step)
        response = self.shift(0, capture=True)
        if response & ((1 << 54)-1) != frame:
            raise RuntimeError(f"Scan request echo mismatch at 0x{address:05X}")
        if not (response >> 86) & 1:
            raise RuntimeError(f"No read acknowledgement at 0x{address:05X}")
        return (response >> 54) & 0xFFFFFFFF

    def write32(self, address, data):
        self.transaction(True, address, data)

    def read32(self, address):
        return self.transaction(False, address)

    def write64(self, bank, index, value):
        address = (bank << 11) | (index << 2)
        self.write32(address | 1, value >> 32)
        self.write32(address, value & 0xFFFFFFFF)

    def read64(self, bank, index):
        address = (bank << 11) | (index << 2)
        high = self.read32(address | 1)
        low = self.read32(address)
        return (high << 32) | low

    def load_packet(self, packet):
        for address, shift in ((0x2800, 64), (0x2400, 32), (0x2000, 0)):
            self.write32(address, (packet >> shift) & 0xFFFFFFFF)
        self.ft.set_pins_low(1 << 6, D_DIR); time.sleep(self.settle)
        self.ft.set_pins_low(0, D_DIR); time.sleep(self.settle)

    def reset(self):
        self.ft.set_pins_low(0, D_DIR)
        self.c, self.scan_id = 0, 0
        self.drive(load_chain=0, load_chip=0, phi=0, phi_bar=0, data_in=0,
                   rst_n=0, scan_id=0)


def check_equal(got, expected, label):
    if got != expected:
        raise RuntimeError(f"{label}: got 0x{got:X}, expected 0x{expected:X}")


def check_configuration(port, test, pause_for_ila=False):
    port.reset(); time.sleep(0.1)
    port.drive(rst_n=1); time.sleep(0.1)
    if pause_for_ila:
        input("Reset released and core clock running. Refresh Vivado, arm the ILA, then press Enter here: ")
    port.write32(0x2C00, 0)
    before = port.read32(0x3800)
    print(f"Controller before configuration: 0x{before:08X}", flush=True)
    for address, shift in ((0x2800, 64), (0x2400, 32), (0x2000, 0)):
        expected = (test["controller"] >> shift) & 0xFFFFFFFF
        port.write32(address, expected)
        got = port.read32(address)
        print(f"Config buffer 0x{address:04X}: got 0x{got:08X}, expected 0x{expected:08X}", flush=True)
        check_equal(got, expected, "Configuration buffer")
    port.ft.set_pins_low(1 << 6, D_DIR); time.sleep(0.1)
    high = (port.ft.read_pins_low() >> 6) & 1
    port.ft.set_pins_low(0, D_DIR); time.sleep(0.1)
    low = (port.ft.read_pins_low() >> 6) & 1
    print(f"FT232H D6 sampled high={high}, low={low} (expected 1, 0)", flush=True)
    check_equal(high, 1, "D6 high")
    check_equal(low, 0, "D6 low")
    print("Controller packet entered PE 0; shifting through the 16-PE chain next", flush=True)
    for address, shift in ((0x2800, 64), (0x2400, 32), (0x2000, 0)):
        expected = (test["pe"] >> shift) & 0xFFFFFFFF
        port.write32(address, expected)
        got = port.read32(address)
        print(f"PE buffer 0x{address:04X}: got 0x{got:08X}, expected 0x{expected:08X}", flush=True)
        check_equal(got, expected, "PE configuration buffer")
    for i in range(16):
        port.ft.set_pins_low(1 << 6, D_DIR); time.sleep(0.1)
        check_equal((port.ft.read_pins_low() >> 6) & 1, 1, "D6 high")
        port.ft.set_pins_low(0, D_DIR); time.sleep(0.1)
        check_equal((port.ft.read_pins_low() >> 6) & 1, 0, "D6 low")
        print(f"Configuration shift {i+2}/17 sent", flush=True)
    for i in range(3):
        got = port.read32(0x3000 | (i << 10))
        expected = (test["controller"] >> (32*i)) & 0xFFFFFFFF
        print(f"Controller status{i}: got 0x{got:08X}, expected 0x{expected:08X}", flush=True)
        check_equal(got, expected, f"Controller status{i}")
    print("PASS: controller configuration accepted; computation was not started", flush=True)


# FPGA workload.
def run_test(port, test):
    port.reset(); time.sleep(0.1)
    port.drive(rst_n=1); time.sleep(0.1)
    print("Reset released; FPGA Clocking Wizard supplies the core clock.", flush=True)
    for address in (0x2C00, 0x2800, 0x2400, 0x2000):
        port.write32(address, 0)
        check_equal(port.read32(address), 0, f"Default register 0x{address:04X}")
    for i, (a, b) in enumerate(zip(test["aw"], test["bw"])):
        index = test["input_base"] + i
        port.write64(0, index, a); port.write64(1, index, b)
        check_equal(port.read64(0, index), a, f"A[{index}]")
        check_equal(port.read64(1, index), b, f"B[{index}]")
        print(f"A/B[{index}] loaded and read back PASS", flush=True)
    for i in range(4):
        port.write64(2, test["output_base"] + i, SENTINEL)
    port.load_packet(test["controller"])
    for i in range(16):
        port.load_packet(test["pe"])
        print(f"Configured PE packet {i+1}/16", flush=True)
    for i in range(3):
        check_equal(port.read32(0x3000 | (i << 10)),
                    (test["controller"] >> (32*i)) & 0xFFFFFFFF, f"Status{i}")
    port.write32(0x2C00, 1)
    time.sleep(0.05)
    for poll in range(5):
        status = port.read32(0x3800)
        print(f"Poll {poll+1}: status2=0x{status:08X} done={(status >> 29) & 1}", flush=True)
        if (status >> 29) & 1:
            break
    else:
        raise RuntimeError("Controller did not report done")
    port.write32(0x2C00, 0)
    results = [None] * 4
    for i, expected in enumerate(test["expected"]):
        index = test["output_base"] + i
        got = port.read64(2, index)
        check_equal(got, expected, f"C[{index}]")
        results[3-i] = unpack_word(got)
        print(f"C[{index}]=0x{got:016X} expected=0x{expected:016X} PASS", flush=True)
    print("Matrix read from FPGA (logical row order):", flush=True)
    for row in results:
        print(row, flush=True)
    print("PASS: FPGA scan load, configuration, completion, and all 16 results", flush=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--case", choices=("add", "mmul", "checkerboard", "binary-rows"), default="add")
    ap.add_argument("--kit-dir", type=Path, help="Folder containing the course ft232h_mpsse.py")
    ap.add_argument("--serial", help="FT232H serial number when multiple adapters are attached")
    ap.add_argument("--step-ms", type=float, default=1.0)
    ap.add_argument("--dry-run", action="store_true", help="Print stimulus without opening hardware")
    ap.add_argument("--config-check", action="store_true", help="Check configuration buffers, D6, and controller without loading matrices")
    ap.add_argument("--ila", action="store_true", help="Pause configuration diagnostic before capture and before asserting reset")
    args = ap.parse_args()
    if args.ila and not args.config_check:
        ap.error("Use --ila with --config-check")
    if args.step_ms < 0.1:
        ap.error("Use --step-ms >= 0.1 for this host-driven scan test")
    test = workload(args.case)
    print(f"FPGA workload: {args.case}")
    for key in ("a", "b", "c"):
        print(f"{'Expected C' if key == 'c' else key.upper()}:")
        for row in test[key]: print(row)
    print(f"Input base={test['input_base']}, output base={test['output_base']}")
    if args.dry_run:
        for name in ("aw", "bw", "expected"):
            print(name + ": " + " ".join(f"{word:016X}" for word in test[name]))
        return 0
    if args.kit_dir:
        if not (args.kit_dir / "ft232h_mpsse.py").is_file():
            ap.error("--kit-dir must contain ft232h_mpsse.py")
        sys.path.insert(0, str(args.kit_dir.resolve()))
    try:
        driver = importlib.import_module("ft232h_mpsse")
    except ImportError as exc:
        ap.error(f"{exc}. Supply --kit-dir and install ftd2xx with this Python interpreter.")
    with driver.FT232H_MPSSE(serial=args.serial, initial_high=(0, C_DIR),
                           initial_low=(0, D_DIR)) as ft:
        port = ScanPort(ft, step=args.step_ms / 1000)
        try:
            if args.config_check:
                check_configuration(port, test, pause_for_ila=args.ila)
            else:
                run_test(port, test)
        finally:
            if args.ila:
                while input("Core clock remains running. Read/save the ILA capture, then type close and press Enter to reset: ").strip().lower() != "close":
                    print("Keeping the FPGA clock running for ILA capture.", flush=True)
            port.reset()
            time.sleep(0.02)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (RuntimeError, OSError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)


