#!/usr/bin/env python3
"""Run the unit tests on the newest installed iPhone Pro simulator with the newest iOS.

Usage: scripts/test.py [xcodebuild arguments, e.g. -only-testing:tests/HTMLParserTests]
"""
import subprocess
import sys

from simulator import newest_iphone_pro

udid, description = newest_iphone_pro()
print(f"Testing on {description}", flush=True)
sys.exit(subprocess.call([
    "xcodebuild", "test",
    "-scheme", "menuol",
    "-testPlan", "menuol",
    "-destination", f"platform=iOS Simulator,id={udid}",
    "-enableThreadSanitizer", "YES",
    *sys.argv[1:],
]))
