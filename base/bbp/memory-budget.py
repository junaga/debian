#!/usr/bin/python3
"""Lend unused RAM to the BBP slice while reserving headroom for the desktop."""
import argparse
import os
from pathlib import Path
import subprocess
import time

MIB = 1024**2
STEP = 128 * MIB


def target(total, available, worker_anon):
    # MemAvailable already includes reclaimable cache, including worker file pages.
    reserve = max(2048 * MIB, total // 8)
    usable = available - reserve + worker_anon
    return max(384 * MIB, min(usable, total * 3 // 4)) // STEP * STEP


def read_fields(path):
    return {name.rstrip(":"): int(value) for name, value, *_ in
            (line.split() for line in path.read_text().splitlines())}


def write_high(path, value):
    # Lowering a limit must not hold the controller while a worker reclaims pages.
    fd = os.open(path, os.O_WRONLY | os.O_NONBLOCK)
    try:
        os.write(fd, str(value).encode())
    finally:
        os.close(fd)


def run(reset):
    relative = subprocess.check_output(
        ["systemctl", "--user", "show", "codexworkers.slice", "-p", "ControlGroup", "--value"],
        text=True).strip()
    if not relative.startswith("/") or not relative.endswith("/codexworkers.slice"):
        raise RuntimeError("worker slice is unavailable")
    group = Path("/sys/fs/cgroup") / relative.lstrip("/")
    high = group / "memory.high"
    if reset:
        total = read_fields(Path("/proc/meminfo"))["MemTotal"] * 1024
        write_high(high, total // 2)
        return
    while True:
        mem = read_fields(Path("/proc/meminfo"))
        anon = read_fields(group / "memory.stat")["anon"]
        desired = target(mem["MemTotal"] * 1024, mem["MemAvailable"] * 1024, anon)
        previous = high.read_text().strip()
        # Reclaim promptly; require a larger change to increase the allowance.
        if previous == "max" or desired < int(previous) or desired >= int(previous) + 2 * STEP:
            write_high(high, desired)
        time.sleep(2)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--reset", action="store_true")
    run(parser.parse_args().reset)
