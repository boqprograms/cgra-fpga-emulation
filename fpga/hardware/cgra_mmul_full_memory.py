"""Test FPGA matrix multiplication across the full input memory."""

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
IN_WORDS = 2 * WORDS - 1
OUT_WORDS = WORDS
BLOCKS = MEM_WORDS // IN_WORDS
PATTERN = "indexed"
SEED = 598
RESULTS_FILE = "mmul_results.csv"
MAX_MISMATCH_LINES = 40
PRESET_C = True
POLL_LIMIT = 5
DONE_STATUS2 = 0xE7800000


def rows_to_words(m):
    """B (and the result in C): vertical flip, word w = ROW (3 - w) of the matrix."""
    return [pack_word(m[WORDS - 1 - w]) for w in range(WORDS)]


def make_matrices():
    """Returns (A_list, B_list), BLOCKS 4x4 matrices each, as Python floats (fp16-exact)."""
    A, B = [], []
    if PATTERN == "indexed":
        for k in range(BLOCKS):
            A.append([[float(k + 4 * r + c - 7) for c in range(4)] for r in range(4)])
            B.append([[float((5 * r + 3 * c + 2 * k) % 11 - 5 + (k // 11) * (r == c))
                       for c in range(4)] for r in range(4)])
    elif PATTERN == "random":
        rng = random.Random(SEED)

        def rnd():        # modest normal fp16 values so 4-term sums stay well in range
            mag = rng.uniform(1 / 8, 31.9) * (1 if rng.random() < 0.5 else -1)
            return from_f16(f16(mag))
        for k in range(BLOCKS):
            A.append([[rnd() for _ in range(4)] for _ in range(4)])
            B.append([[rnd() for _ in range(4)] for _ in range(4)])
    else:
        raise ValueError(f"unknown PATTERN {PATTERN!r}")
    return A, B


def mmul_f16(a, b):
    """C = a x b the way each PE does it: acc = fp16(a[r][t] * b[t][c] + acc), t = 0..3
    (one rounding per step; the product of two fp16 and the sum are exact in a double)."""
    out = [[0.0] * 4 for _ in range(4)]
    for r in range(4):
        for c in range(4):
            acc = 0.0
            for t in range(4):
                acc = from_f16(f16(a[r][t] * b[t][c] + acc))
            out[r][c] = acc
    return out


def a_words(m):
    """7 skewed words: word j, slot r = m[r][j-r] (goldenbrick mmul_pad_matrix_A)."""
    return [pack_word([m[r][j - r] if 0 <= j - r < 4 else 0.0 for r in range(4)])
            for j in range(IN_WORDS)]


def b_words(m):
    """7 skewed words: word j, slot c = m[j-c][c] (goldenbrick mmul_pad_matrix_B)."""
    return [pack_word([m[j - c][c] if 0 <= j - c < 4 else 0.0 for c in range(4)])
            for j in range(IN_WORDS)]


EXPECTED_INDEX = {}       # fp16 bits -> where that value is expected (for debugging)


def describe(bits):
    """Which expected result element(s) a value read back matches, if any."""
    where = EXPECTED_INDEX.get(bits, [])
    if not where:
        return "none"
    s = ", ".join(f"k{k} r{r} c{c}" for k, r, c in where[:3])
    return s + (f" (+{len(where) - 3} more)" if len(where) > 3 else "")


def load_matrices(port, A, B):
    print(f"  SRAM A / B: {BLOCKS} blocks x {IN_WORDS} skewed words (block k = words "
          f"{IN_WORDS}k .. {IN_WORDS}k+{IN_WORDS - 1})")
    for k in range(BLOCKS):
        for j, (va, vb) in enumerate(zip(a_words(A[k]), b_words(B[k]))):
            port.write64(0, IN_WORDS * k + j, va)
            port.write64(1, IN_WORDS * k + j, vb)
        if k % 10 == 0 or k == BLOCKS - 1:
            print(f"    block {k:2d}: A/B words {IN_WORDS * k}..{IN_WORDS * k + IN_WORDS - 1} written"
                  f"   (A_k[0] = {A[k][0]}, B_k[0] = {B[k][0]})")
    for w in range(IN_WORDS * BLOCKS, MEM_WORDS):          # leftover word(s): 0
        port.write64(0, w, 0)
        port.write64(1, w, 0)
    if PRESET_C:
        print(f"  SRAM C words 0..{MEM_WORDS - 1} <- sentinel 0x{SENTINEL:016X}")
        for w in range(MEM_WORDS):
            port.write64(2, w, SENTINEL)


def read_results(port, A, B, results_file):
    """Read C words 0..195, compare every element with A_k x B_k, report per block."""
    rows_out, bad_blocks, bad_elems, printed = [], [], 0, 0
    unwritten = 0
    for k in range(BLOCKS):
        expected = mmul_f16(A[k], B[k])
        exp_words = rows_to_words(expected)
        block_bad = 0
        for w in range(OUT_WORDS):
            word = OUT_WORDS * k + w
            row = WORDS - 1 - w
            got_word = port.read64(2, word)
            unwritten += PRESET_C and got_word == SENTINEL
            got_vals = unpack_word(got_word)
            for c in range(4):
                shift = 48 - 16 * c
                g, e = (got_word >> shift) & 0xFFFF, (exp_words[w] >> shift) & 0xFFFF
                ok = g == e
                rows_out.append([k, row, c, word, str(A[k][row]), str([B[k][t][c] for t in range(4)]),
                                 from_f16(e), f"0x{e:04X}", got_vals[c], f"0x{g:04X}",
                                 "ok" if ok else "MISMATCH", describe(g)])
                if not ok:
                    block_bad += 1
                    if printed < MAX_MISMATCH_LINES:
                        printed += 1
                        print(f"      block {k:2d} row {row} col {c} (C word {word:3d}): "
                              f"expected {from_f16(e)} (0x{e:04X}), got {got_vals[c]} "
                              f"(0x{g:04X}), diff bits 0x{g ^ e:04X}, "
                              f"value matches expected: {describe(g)}")
        bad_elems += block_bad
        if block_bad:
            bad_blocks.append(k)
        print(f"    block {k:2d} (C words {OUT_WORDS * k:3d}..{OUT_WORDS * k + 3:3d}): "
              f"{'PASS' if not block_bad else f'FAIL ({block_bad}/16 wrong)'}")
    if printed < bad_elems:
        print(f"    ... {bad_elems - printed} additional mismatches")
    if PRESET_C and unwritten:
        print(f"    {unwritten} C words still hold the sentinel: never written by the chip")
    if results_file:
        with open(results_file, "w", newline="") as fh:
            wr = csv.writer(fh)
            wr.writerow(["block", "row", "col", "c_word", "a_row", "b_col", "expected",
                         "expected_hex", "got", "got_hex", "status", "got_matches"])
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
    config = workload("mmul")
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
        expected_addresses = ((BLOCKS * WORDS) << 22) | ((BLOCKS * IN_WORDS) << 12)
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
    EXPECTED_INDEX.clear()
    for block, (a, b) in enumerate(zip(A, B)):
        for row, values in enumerate(mmul_f16(a, b)):
            for col, value in enumerate(values):
                EXPECTED_INDEX.setdefault(f16(value), []).append((block, row, col))
    print(f"{PATTERN} pattern: {BLOCKS} blocks, {16 * BLOCKS} expected FP16 results")
    if args.dry_run:
        print("A[0] =", A[0])
        print("B[0] =", B[0])
        print("Expected C[0] =", mmul_f16(A[0], B[0]))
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
