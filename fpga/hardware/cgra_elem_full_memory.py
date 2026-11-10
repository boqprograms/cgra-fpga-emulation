"""Test FPGA elementwise addition across the full input memory."""

import argparse
import csv
import importlib
import random
from pathlib import Path
import sys
import time

from cgra_fpga_test import (
    C_DIR, D_DIR, MEMORY_SIZE, SENTINEL, ScanPort, check_equal,
    f16, from_f16, pack_word, unpack_word, workload,
)

WORDS = 4
MEM_WORDS = MEMORY_SIZE
BLOCKS = MEM_WORDS // WORDS
PATTERN = "indexed"
SEED = 598
RESULTS_FILE = "elem_results.csv"
MAX_MISMATCH_LINES = 40
PRESET_C = True
POLL_LIMIT = 5
DONE_STATUS2 = 0xEB800000


def rows_to_words(m):
    """B (and the result in C): vertical flip, word w = ROW (3 - w) of the matrix."""
    return [pack_word(m[WORDS - 1 - w]) for w in range(WORDS)]


def cols_to_words(m):
    """A: word w = COLUMN (3 - w) of the matrix, row 0 in [63:48].
    (= the vertical flip of A transposed). SRAM A feeds the PE array from the left,
    so the 4 values of one A word go to the 4 PE ROWS, while a B word goes to the
    4 PE COLUMNS. Storing A by columns makes PE(r, c) see A[r][c] next to B[r][c]."""
    return [pack_word([m[r][WORDS - 1 - w] for r in range(WORDS)]) for w in range(WORDS)]


def make_matrices():
    """Returns (A_list, B_list), BLOCKS matrices each, as Python floats (fp16-exact)."""
    A, B = [], []
    if PATTERN == "indexed":
        for k in range(BLOCKS):
            n = [[16 * k + 4 * r + c + 1 for c in range(4)] for r in range(4)]
            A.append([[float(x) for x in row] for row in n])
            B.append([[-x / 2 for x in row] for row in n])
    elif PATTERN == "random":
        rng = random.Random(SEED)

        def rnd():        # normal fp16 values, |x| in [2^-4, 2^8): sums never go subnormal
            mag = rng.uniform(1 / 16, 255.9) * (1 if rng.random() < 0.5 else -1)
            return from_f16(f16(mag))
        for k in range(BLOCKS):
            A.append([[rnd() for _ in range(4)] for _ in range(4)])
            B.append([[rnd() for _ in range(4)] for _ in range(4)])
    else:
        raise ValueError(f"unknown PATTERN {PATTERN!r}")
    return A, B


def add_f16(x, y):
    """fp16 a + b rounded to nearest-even (the sum of two fp16 is exact in a double)."""
    return from_f16(f16(x + y))


def describe(value):
    """For the indexed pattern, turn a C value back into the (block, row, col) it belongs to."""
    if PATTERN != "indexed" or value != value or value <= 0:
        return "?"
    n = value * 2
    if n != int(n) or not 1 <= n <= 16 * BLOCKS:
        return "?"
    n = int(n) - 1
    return f"k{n // 16} r{(n % 16) // 4} c{n % 4}"


def load_matrices(port, A, B):
    print(f"  SRAM A / B: {BLOCKS} blocks x 4 words "
          f"(A word 4k+w = column 3-w of A_k, B word 4k+w = row 3-w of B_k)")
    for k in range(BLOCKS):
        for w, (va, vb) in enumerate(zip(cols_to_words(A[k]), rows_to_words(B[k]))):
            port.write64(0, 4 * k + w, va)
            port.write64(1, 4 * k + w, vb)
        if k % 10 == 0 or k == BLOCKS - 1:
            print(f"    block {k:2d}: A[{4 * k}..{4 * k + 3}], B[{4 * k}..{4 * k + 3}] written"
                  f"   (A_k[0] = {A[k][0]}, B_k[0] = {B[k][0]})")
    if PRESET_C:
        print(f"  SRAM C words 0..{MEM_WORDS - 1} <- sentinel 0x{SENTINEL:016X}")
        for w in range(MEM_WORDS):
            port.write64(2, w, SENTINEL)


def read_results(port, A, B, results_file):
    """Read all of C, compare every element with A_k + B_k, report per block."""
    rows_out, bad_blocks, bad_elems, printed = [], [], 0, 0
    unwritten = 0
    for k in range(BLOCKS):
        expected = [[add_f16(A[k][r][c], B[k][r][c]) for c in range(4)] for r in range(4)]
        exp_words = rows_to_words(expected)
        block_bad = 0
        for w in range(WORDS):
            word = 4 * k + w
            row = WORDS - 1 - w
            got_word = port.read64(2, word)
            unwritten += PRESET_C and got_word == SENTINEL
            got_vals = unpack_word(got_word)
            for c in range(4):
                shift = 48 - 16 * c
                g, e = (got_word >> shift) & 0xFFFF, (exp_words[w] >> shift) & 0xFFFF
                ok = g == e
                rows_out.append([k, row, c, word, A[k][row][c], B[k][row][c],
                                 from_f16(e), f"0x{e:04X}", got_vals[c], f"0x{g:04X}",
                                 "ok" if ok else "MISMATCH", describe(got_vals[c])])
                if not ok:
                    block_bad += 1
                    if printed < MAX_MISMATCH_LINES:
                        printed += 1
                        print(f"      block {k:2d} row {row} col {c} (C word {word:3d}): "
                              f"expected {from_f16(e)} (0x{e:04X}), got {got_vals[c]} "
                              f"(0x{g:04X}), diff bits 0x{g ^ e:04X}, "
                              f"value belongs to: {describe(got_vals[c])}")
        bad_elems += block_bad
        if block_bad:
            bad_blocks.append(k)
        print(f"    block {k:2d} (C words {4 * k:3d}..{4 * k + 3:3d}): "
              f"{'PASS' if not block_bad else f'FAIL ({block_bad}/16 wrong)'}")
    if printed < bad_elems:
        print(f"    ... {bad_elems - printed} additional mismatches")
    if PRESET_C and unwritten:
        print(f"    {unwritten} C words still hold the sentinel: never written by the chip")
    if results_file:
        with open(results_file, "w", newline="") as fh:
            wr = csv.writer(fh)
            wr.writerow(["block", "row", "col", "c_word", "a", "b", "expected",
                         "expected_hex", "got", "got_hex", "status", "got_belongs_to"])
            wr.writerows(rows_out)
        print(f"  all {len(rows_out)} result values written to {results_file}")
    return bad_blocks, bad_elems


def run_test(port, A, B, results_file):
    port.reset()
    time.sleep(0.1)
    port.drive(rst_n=1)
    time.sleep(0.1)
    for address in (0x2C00, 0x2800, 0x2400, 0x2000):
        port.write32(address, 0)
        check_equal(port.read32(address), 0, f"Default register 0x{address:04X}")

    load_matrices(port, A, B)
    config = workload("add")
    # The full sweep starts at word zero in both input and output memory.
    controller = config["controller"] & ~((0x1FF << 54) | (0x1FF << 44))
    port.load_packet(controller)
    for _ in range(16):
        port.load_packet(config["pe"])
    for i in range(3):
        check_equal(port.read32(0x3000 | (i << 10)),
                    (controller >> (32 * i)) & 0xFFFFFFFF, f"Status{i}")

    port.write32(0x2C00, 1)
    try:
        time.sleep(0.05)
        for _ in range(POLL_LIMIT):
            status = port.read32(0x3800)
            if status & (1 << 29):
                break
        else:
            raise RuntimeError("Controller did not report done")
        check_equal(status, DONE_STATUS2, "Final status2")
        expected_addresses = ((BLOCKS * WORDS) << 22) | ((BLOCKS * WORDS) << 12)
        check_equal(port.read32(0x3400), expected_addresses, "Final status1")
    finally:
        port.write32(0x2C00, 0)

    bad_blocks, bad_elems = read_results(port, A, B, results_file)
    if bad_elems:
        raise RuntimeError(f"{bad_elems} results mismatched across {len(bad_blocks)} blocks")
    print(f"PASS: {BLOCKS} blocks, {16 * BLOCKS} FP16 results")


def main():
    global PATTERN, SEED
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pattern", choices=("indexed", "random"), default=PATTERN)
    parser.add_argument("--seed", type=int, default=SEED)
    parser.add_argument("--results-file", type=Path, default=Path(RESULTS_FILE))
    parser.add_argument("--kit-dir", type=Path, help="Directory containing ft232h_mpsse.py")
    parser.add_argument("--serial", help="FT232H serial number")
    parser.add_argument("--step-ms", type=float, default=1.0)
    parser.add_argument("--dry-run", action="store_true", help="Generate inputs without opening hardware")
    args = parser.parse_args()
    if not 0.1 <= args.step_ms < float("inf"):
        parser.error("--step-ms must be finite and at least 0.1")
    PATTERN, SEED = args.pattern, args.seed
    A, B = make_matrices()
    print(f"{PATTERN} pattern: {BLOCKS} blocks, {16 * BLOCKS} expected FP16 results")
    if args.dry_run:
        print("A[0] =", A[0])
        print("B[0] =", B[0])
        print("Expected C[0] =", [[add_f16(a, b) for a, b in zip(ar, br)] for ar, br in zip(A[0], B[0])])
        return 0
    if args.kit_dir:
        if not (args.kit_dir / "ft232h_mpsse.py").is_file():
            parser.error("--kit-dir must contain ft232h_mpsse.py")
        sys.path.insert(0, str(args.kit_dir.resolve()))
    driver = importlib.import_module("ft232h_mpsse")
    with driver.FT232H_MPSSE(serial=args.serial, initial_high=(0, C_DIR),
                           initial_low=(0, D_DIR)) as ft:
        port = ScanPort(ft, step=args.step_ms / 1000)
        try:
            run_test(port, A, B, args.results_file)
        finally:
            port.reset()
            time.sleep(0.02)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ImportError, RuntimeError, OSError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
