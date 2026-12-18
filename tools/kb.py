#!/usr/bin/env python3
"""Personal Dev Library CLI entry.  Usage: python3 -I tools/kb.py <command> [...]
Run `python3 -I tools/kb.py -h` for commands."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))  # works under python -I
from devlib.cli import main
if __name__ == "__main__":
    sys.exit(main())
