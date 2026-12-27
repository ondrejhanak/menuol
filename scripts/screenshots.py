#!/usr/bin/env python3
"""Retake the README screenshots from live data on the newest iPhone Pro simulator.

Nothing is overwritten unless both screenshots succeed. Run it on a working day, when menus are published.
"""
import argparse
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from simulator import newest_iphone_pro

BUNDLE_ID = "cz.ondrejhanak.menuol"
NAMES = ["screenshot1", "screenshot2"]
WIDTH = "350"

root = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--output", type=Path, default=root, help="folder for the screenshots")
args = parser.parse_args()


def simctl(*command, check=True):
    return subprocess.run(["xcrun", "simctl", *command], check=check, capture_output=True, text=True)


def take(udid, folder):
    result = folder / "result.xcresult"
    run = subprocess.run([
        "xcodebuild", "test", "-scheme", "menuol", "-testPlan", "screenshots",
        "-destination", f"platform=iOS Simulator,id={udid}",
        "-parallel-testing-enabled", "NO", "-collect-test-diagnostics", "never",
        "-resultBundlePath", str(result),
    ], cwd=root, capture_output=True, text=True)
    if run.returncode != 0:
        errors = re.findall(r"error: (?:-\[.+?\] : )?(?:XCTAssert\w* failed - )?(.+)", run.stdout + run.stderr)
        sys.exit("Screenshots not changed. " + (errors[0] if errors else run.stdout[-2000:]))
    exported = folder / "attachments"
    subprocess.run(["xcrun", "xcresulttool", "export", "attachments", "--path", str(result),
                    "--output-path", str(exported)], check=True, capture_output=True)
    files = {}
    for test in json.loads((exported / "manifest.json").read_text()):
        for attachment in test["attachments"]:
            for name in NAMES:
                if attachment["suggestedHumanReadableName"].startswith(name):
                    files[name] = exported / attachment["exportedFileName"]
    if len(files) != len(NAMES):
        sys.exit("Screenshots not changed. The test result does not contain both of them.")
    args.output.mkdir(parents=True, exist_ok=True)
    for name, file in files.items():
        subprocess.run(["sips", "--resampleWidth", WIDTH, str(file), "--out", str(args.output / f"{name}.png")],
                       check=True, capture_output=True)
        print(args.output / f"{name}.png")


udid, description = newest_iphone_pro()
print(f"Taking screenshots on {description}", flush=True)
booted_here = simctl("boot", udid, check=False).returncode == 0
try:
    simctl("bootstatus", udid)
    simctl("status_bar", udid, "override", "--time", "9:41", "--batteryState", "discharging", "--batteryLevel", "100",
           "--wifiBars", "3", "--cellularMode", "active", "--cellularBars", "4")
    # Removes favorites left from earlier runs.
    simctl("uninstall", udid, BUNDLE_ID, check=False)
    with tempfile.TemporaryDirectory() as temporary:
        take(udid, Path(temporary))
finally:
    simctl("status_bar", udid, "clear", check=False)
    if booted_here:
        simctl("shutdown", udid, check=False)
