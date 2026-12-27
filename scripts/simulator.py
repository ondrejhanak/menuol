"""Choice of the simulator the scripts run on."""
import json
import re
import subprocess
import sys


def newest_iphone_pro():
    output = subprocess.check_output(["xcrun", "simctl", "list", "-j", "devices", "available"])
    candidates = []
    for runtime, devices in json.loads(output)["devices"].items():
        # Anchored: some runtimes are limited to one device and carry a suffix after the version.
        version = re.fullmatch(r".*\.iOS-(\d+(?:-\d+)*)", runtime)
        if not version:
            continue
        ios = tuple(int(part) for part in version[1].split("-"))
        for device in devices:
            model = re.fullmatch(r"iPhone (\d+) Pro", device["name"])
            if model:
                candidates.append((ios, int(model[1]), device["udid"], device["name"]))
    if not candidates:
        sys.exit("No available iPhone Pro simulator. Add one in Xcode > Settings > Components.")
    ios, _, udid, name = max(candidates)
    return udid, f"{name}, iOS {'.'.join(map(str, ios))}"
