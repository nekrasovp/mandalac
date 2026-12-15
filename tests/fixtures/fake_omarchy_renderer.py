#!/usr/bin/env python3
"""Deterministic renderer fixture for Omarchy bridge timeout tests."""

from __future__ import annotations

import os
import sys
import time
from pathlib import Path


Path(os.environ["MANDALAC_TEST_PID_FILE"]).write_text(str(os.getpid()), encoding="utf-8")
if args_file := os.environ.get("MANDALAC_TEST_ARGS_FILE"):
    Path(args_file).write_text("\n".join(sys.argv[1:]), encoding="utf-8")

mode = os.environ["MANDALAC_TEST_RENDERER_MODE"]
if mode == "startup-stall":
    sys.stdout.write("partial frame")
elif mode == "frame-stall":
    for row in range(1, 9):
        sys.stdout.write(f"\x1b[{row};1H" + "X" * 16)
else:
    raise SystemExit(f"unsupported MANDALAC_TEST_RENDERER_MODE: {mode}")

sys.stdout.flush()
time.sleep(30)
